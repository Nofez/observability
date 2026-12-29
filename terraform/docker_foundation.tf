# =============================================================================
# docker_foundation.tf — базовый слой Docker на VM: внешние сети и тома.
# Compose подключается к ним как external: true (имена: <stack_prefix>_<ключ>),
# поэтому `docker compose down -v` НЕ удаляет данные — тома живут, пока их
# не удалит `terraform destroy`. Контейнеры Terraform не создаёт.
# =============================================================================
resource "docker_network" "this" {
  for_each = var.docker_networks

  name     = "${var.stack_prefix}_${each.key}"
  driver   = "bridge"
  internal = each.value.internal

  ipam_config {
    subnet  = each.value.subnet
    gateway = each.value.gateway
  }

  labels {
    label = "com.obs-lab.managed-by"
    value = "terraform"
  }

  labels {
    label = "com.obs-lab.network"
    value = each.key
  }

  depends_on = [terraform_data.host_ready]
}

resource "docker_volume" "this" {
  for_each = toset(var.docker_volumes)

  name   = "${var.stack_prefix}_${each.key}"
  driver = "local"

  labels {
    label = "com.obs-lab.managed-by"
    value = "terraform"
  }

  labels {
    label = "com.obs-lab.volume"
    value = each.key
  }

  depends_on = [terraform_data.host_ready]
}
