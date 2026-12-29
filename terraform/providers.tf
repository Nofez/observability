# =============================================================================
# providers.tf — Docker-провайдер подключается к Docker Engine на VM по SSH
# (docker system dial-stdio). Требования: OpenSSH-клиент на хосте, доступ по
# ключу без пароля, пользователь VM состоит в группе docker.
# tls / random / local работают локально на хост-машине и настройки не требуют.
# =============================================================================
provider "docker" {
  host     = "ssh://${var.vm_user}@${var.vm_host}:${var.vm_ssh_port}"
  ssh_opts = local.docker_ssh_opts
}
