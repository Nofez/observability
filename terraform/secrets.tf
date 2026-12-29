# =============================================================================
# secrets.tf — генерация паролей и рендер конфигурации окружения.
# Все секреты — отдельные файлы (Docker secrets в Compose), в .env их НЕТ.
# random_password хранится в state и стабилен между apply.
# =============================================================================
resource "random_password" "grafana_admin" {
  length  = 24
  special = false
}

resource "random_password" "grafana_secret_key" {
  length  = 40
  special = false
}

resource "random_password" "postgres_superuser" {
  length  = 32
  special = false
}

resource "random_password" "app_db" {
  length  = 32
  special = false
}

resource "random_password" "pg_exporter" {
  length  = 32
  special = false
}

resource "random_password" "minio_root" {
  length  = 32
  special = false
}

resource "random_password" "basic_auth" {
  length  = 24
  special = false
}

locals {
  # Статический набор имён (for_each не может итерироваться по чувствительной map).
  secret_names = toset([
    "grafana_admin_password",
    "grafana_secret_key",
    "postgres_superuser_password",
    "app_db_password",
    "pg_exporter_password",
    "minio_root_password",
    "telegram_bot_token",
    "telegram_chat_id",
    "deadman_url",
  ])

  secret_values = {
    grafana_admin_password      = random_password.grafana_admin.result
    grafana_secret_key          = random_password.grafana_secret_key.result
    postgres_superuser_password = random_password.postgres_superuser.result
    app_db_password             = random_password.app_db.result
    pg_exporter_password        = random_password.pg_exporter.result
    minio_root_password         = random_password.minio_root.result
    telegram_bot_token          = var.telegram_bot_token
    telegram_chat_id            = var.telegram_chat_id
    deadman_url                 = var.deadman_url
  }
}

# .generated/vm/secrets/<имя> -> VM: /opt/observability/.generated/secrets/<имя>
resource "local_sensitive_file" "secret" {
  for_each             = local.secret_names
  content              = local.secret_values[each.key]
  filename             = "${local.vm_bundle_dir}/secrets/${each.key}"
  file_permission      = "0600"
  directory_permission = "0700"
}

# htpasswd для Basic Auth nginx (bcrypt-хеш стабилен: хранится в state random_password).
resource "local_sensitive_file" "htpasswd" {
  content              = "${var.basic_auth_user}:${random_password.basic_auth.bcrypt_hash}\n"
  filename             = "${local.vm_bundle_dir}/nginx/htpasswd"
  file_permission      = "0600"
  directory_permission = "0700"
}

# IP allowlist (geo-блок nginx): allowed_cidrs + подсети Docker-сетей стенда.
resource "local_file" "allowlist" {
  content = templatefile("${path.module}/templates/allowlist.conf.tftpl", {
    allowed_cidrs  = var.allowed_cidrs
    docker_subnets = local.docker_subnets
  })
  filename             = "${local.vm_bundle_dir}/nginx/allowlist.conf"
  file_permission      = "0644"
  directory_permission = "0700"
}

# .env для Docker Compose (набор ключей = .env.example).
resource "local_sensitive_file" "stack_env" {
  content = templatefile("${path.module}/templates/stack.env.tftpl", {
    stack_prefix                    = var.stack_prefix
    compose_file                    = join(":", local.compose_files)
    compose_profiles                = join(",", local.compose_profile)
    timezone                        = var.timezone
    lab_domain                      = var.lab_domain
    vm_ip                           = var.vm_host
    edge_bind_ip                    = local.edge_bind_ip
    docker_host_gateway_ip          = var.docker_host_gateway_ip
    vm_retention                    = var.vm_retention
    vl_retention                    = var.vl_retention
    vl_max_disk_usage               = var.vl_max_disk_usage
    vmagent_max_disk_usage          = var.vmagent_max_disk_usage
    vt_retention                    = var.vt_retention
    vt_max_disk_usage               = var.vt_max_disk_usage
    vmagent_max_hourly_series       = var.vmagent_max_hourly_series
    vmagent_max_daily_series        = var.vmagent_max_daily_series
    vmagent_series_limit_per_target = var.vmagent_series_limit_per_target
    otel_traces_sample_ratio        = var.otel_traces_sample_ratio
    alertmanager_config             = var.alerting_mode == "offline" ? "alertmanager.offline.yml" : "alertmanager.yml"
    alert_env                       = var.alert_env
    grafana_admin_user              = var.grafana_admin_user
    nginx_rate_limit_rps            = var.nginx_rate_limit_rps
    traffic_rps                     = var.traffic_rps
    demo_app_version                = var.demo_app_version
    backup_root                     = var.backup_root
    backup_retention_days           = var.backup_retention_days
    minio_root_user                 = var.minio_root_user
    minio_bucket                    = var.minio_bucket
  })
  filename             = "${local.out_dir}/stack.env"
  file_permission      = "0600"
  directory_permission = "0700"
}
