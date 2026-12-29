# =============================================================================
# outputs.tf — то, что нужно человеку после `terraform apply`.
# Пароли: terraform output -raw grafana_admin_password / basic_auth_password
# =============================================================================
output "urls" {
  description = "Адреса UI стенда."
  value       = { for h in local.service_hosts : h => "https://${h}.${var.lab_domain}/" }
}

output "etc_hosts_line" {
  description = "Строка для /etc/hosts хост-машины."
  value       = "${var.vm_host} ${join(" ", local.service_fqdns)}"
}

output "ca_certificate_path" {
  description = "Root CA для импорта в доверенные хоста."
  value       = local_file.ca_crt.filename
}

output "server_certificate_not_after" {
  description = "Дата окончания действия серверного сертификата."
  value       = tls_locally_signed_cert.server.validity_end_time
}

output "grafana_admin_user" {
  value = var.grafana_admin_user
}

output "grafana_admin_password" {
  value     = random_password.grafana_admin.result
  sensitive = true
}

output "basic_auth_user" {
  value = var.basic_auth_user
}

output "basic_auth_password" {
  value     = random_password.basic_auth.result
  sensitive = true
}

output "docker_networks" {
  description = "Созданные Docker-сети."
  value       = { for k, n in docker_network.this : k => n.name }
}

output "docker_volumes" {
  description = "Созданные Docker-тома."
  value       = { for k, v in docker_volume.this : k => v.name }
}

output "compose_files" {
  value = join(":", local.compose_files)
}

output "compose_profiles" {
  value = join(",", local.compose_profile)
}

output "next_steps" {
  value = <<-EOT
    1) [HOST] sudo sh -c 'echo "${var.vm_host} ${join(" ", local.service_fqdns)}" >> /etc/hosts'
    2) [HOST] доверьте CA: ${local_file.ca_crt.filename} (см. README, раздел "Доверие к локальному CA")
    3) [HOST] make sync && make up && make verify
    4) Откройте https://grafana.${var.lab_domain}/ (логин ${var.grafana_admin_user}, пароль: make passwords)
  EOT
}
