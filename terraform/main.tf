# =============================================================================
# main.tf — общие locals, проверка готовности VM и передача сгенерированных
# артефактов (.env, TLS, секреты, htpasswd, allowlist) на VM по SSH.
# Контейнеры стека здесь НЕ создаются — их запускает Docker Compose.
# =============================================================================
locals {
  repo_root     = abspath("${path.module}/..")
  out_dir       = "${local.repo_root}/.generated"
  ca_dir        = "${local.out_dir}/ca"
  vm_bundle_dir = "${local.out_dir}/vm"

  remote_generated_dir = "${var.remote_dir}/.generated"

  # Имена сервисов фиксированы: они же используются в configs/nginx/templates.
  service_hosts = ["grafana", "app", "alerts", "vm", "logs"]
  service_fqdns = [for h in local.service_hosts : "${h}.${var.lab_domain}"]
  tls_dns_names = distinct(concat(local.service_fqdns, var.extra_san_dns_names))

  edge_bind_ip    = var.edge_bind_ip != "" ? var.edge_bind_ip : var.vm_host
  tls_ip_sans     = distinct(compact([var.vm_host, local.edge_bind_ip == "0.0.0.0" ? "" : local.edge_bind_ip]))
  docker_subnets  = [for name in sort(keys(var.docker_networks)) : var.docker_networks[name].subnet]
  compose_files   = concat(["docker-compose.yml"], var.enable_minio ? ["docker-compose.minio.yml"] : [], var.enable_debug_ports ? ["docker-compose.debug.yml"] : [])
  compose_profile = compact([var.alerting_mode == "offline" ? "offline" : "", var.enable_minio ? "backup-s3" : ""])

  ssh_private_key = var.ssh_private_key_path != "" ? file(pathexpand(var.ssh_private_key_path)) : null
  docker_ssh_opts = concat(
    ["-o", "StrictHostKeyChecking=accept-new", "-o", "ConnectTimeout=10", "-o", "ServerAliveInterval=30"],
    var.ssh_private_key_path != "" ? ["-i", pathexpand(var.ssh_private_key_path)] : []
  )

  generated_files_fingerprint = sha256(join(",", concat(
    [
      local_sensitive_file.stack_env.id,
      local_file.allowlist.id,
      local_sensitive_file.htpasswd.id,
      local_file.vm_ca_crt.id,
      local_file.server_crt.id,
      local_sensitive_file.server_key.id,
    ],
    [for name in sort(tolist(local.secret_names)) : local_sensitive_file.secret[name].id]
  )))
}

# -----------------------------------------------------------------------------
# 1. Проверка готовности VM: Docker, Compose, права, ресурсы, время.
#    Повторный прогон: terraform apply -replace=terraform_data.host_ready
# -----------------------------------------------------------------------------
resource "terraform_data" "host_ready" {
  triggers_replace = [var.vm_host, var.vm_ssh_port, var.vm_user, var.remote_dir]

  connection {
    type        = "ssh"
    host        = var.vm_host
    port        = var.vm_ssh_port
    user        = var.vm_user
    private_key = local.ssh_private_key
    agent       = var.ssh_use_agent
    timeout     = "2m"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "echo '== obs-lab: проверка готовности VM =='",
      "command -v docker >/dev/null 2>&1 || { echo 'FAIL: docker не установлен - выполните make bootstrap'; exit 1; }",
      "docker info >/dev/null 2>&1 || { echo 'FAIL: ${var.vm_user} не имеет доступа к Docker (группа docker, перелогиньтесь)'; exit 1; }",
      "docker compose version",
      "test -d '${var.remote_dir}' && test -w '${var.remote_dir}' || { echo 'FAIL: нет каталога ${var.remote_dir} с правом записи'; exit 1; }",
      "cpus=$(nproc); test \"$cpus\" -ge ${var.host_min_cpus} || { echo \"FAIL: vCPU=$cpus < ${var.host_min_cpus}\"; exit 1; }",
      "mem=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo); test \"$mem\" -ge ${var.host_min_memory_mb} || { echo \"FAIL: RAM=$${mem}MiB < ${var.host_min_memory_mb}MiB\"; exit 1; }",
      "disk=$(df -BG --output=avail /var/lib | tail -n1 | tr -dc '0-9'); test \"$disk\" -ge ${var.host_min_free_disk_gb} || { echo \"FAIL: свободно $${disk}G < ${var.host_min_free_disk_gb}G\"; exit 1; }",
      "echo \"NTP synchronized: $(timedatectl show -p NTPSynchronized --value 2>/dev/null || echo unknown)\"",
      "echo \"OK: vCPU=$cpus RAM=$${mem}MiB free=$${disk}G\"",
    ]
  }
}

# -----------------------------------------------------------------------------
# 2. Передача сгенерированных файлов на VM.
#    Пересоздаётся автоматически при любом изменении содержимого.
#    На VM: каталог .generated = 0700 (владелец ops), файлы внутри 0444 —
#    так они читаются из контейнеров с любым UID, но недоступны другим
#    пользователям VM. Приватный ключ CA на VM НЕ передаётся.
# -----------------------------------------------------------------------------
resource "terraform_data" "push_generated" {
  triggers_replace = [local.generated_files_fingerprint, var.remote_dir]

  depends_on = [terraform_data.host_ready]

  connection {
    type        = "ssh"
    host        = var.vm_host
    port        = var.vm_ssh_port
    user        = var.vm_user
    private_key = local.ssh_private_key
    agent       = var.ssh_use_agent
    timeout     = "2m"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "install -d -m 0700 '${local.remote_generated_dir}'",
      "rm -rf '${local.remote_generated_dir}/tls' '${local.remote_generated_dir}/secrets' '${local.remote_generated_dir}/nginx'",
    ]
  }

  provisioner "file" {
    source      = "${local.vm_bundle_dir}/"
    destination = local.remote_generated_dir
  }

  provisioner "file" {
    source      = local_sensitive_file.stack_env.filename
    destination = "${var.remote_dir}/.env"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "chmod 0700 '${local.remote_generated_dir}'",
      "chmod 0755 '${local.remote_generated_dir}/tls' '${local.remote_generated_dir}/secrets' '${local.remote_generated_dir}/nginx'",
      "chmod 0444 '${local.remote_generated_dir}'/tls/* '${local.remote_generated_dir}'/secrets/* '${local.remote_generated_dir}'/nginx/*",
      "chmod 0600 '${var.remote_dir}/.env'",
      "echo \"OK: артефакты переданы в ${var.remote_dir}\"",
    ]
  }
}
