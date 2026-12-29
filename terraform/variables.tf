# =============================================================================
# variables.tf — все входные параметры. Значения задаются в terraform.tfvars
# (шаблон: terraform.tfvars.example). Секреты Telegram можно передать через
# переменные окружения TF_VAR_telegram_bot_token / TF_VAR_telegram_chat_id.
# =============================================================================

# ----------------------------- доступ к VM -----------------------------------
variable "vm_host" {
  description = "Статический IP VM (Host-Only/Bridged). Должен совпадать с cloud-init/network-config и make.env (VM_IP)."
  type        = string
  default     = "192.168.56.10"
  validation {
    condition     = can(cidrhost("${var.vm_host}/32", 0))
    error_message = "vm_host должен быть IPv4-адресом, например 192.168.56.10."
  }
}

variable "vm_ssh_port" {
  description = "SSH-порт VM."
  type        = number
  default     = 22
}

variable "vm_user" {
  description = "Пользователь на VM (создан vm-bootstrap.sh, состоит в группе docker)."
  type        = string
  default     = "ops"
}

variable "ssh_private_key_path" {
  description = "Путь к приватному SSH-ключу на хосте. Пустая строка = использовать ssh-agent."
  type        = string
  default     = "~/.ssh/obs-lab_ed25519"
}

variable "ssh_use_agent" {
  description = "Использовать ssh-agent для provisioner-подключений."
  type        = bool
  default     = false
}

variable "remote_dir" {
  description = "Каталог стенда на VM (создан vm-bootstrap.sh)."
  type        = string
  default     = "/opt/observability"
}

variable "host_min_cpus" {
  description = "Минимум vCPU на VM для проверки готовности."
  type        = number
  default     = 2
}

variable "host_min_memory_mb" {
  description = "Минимум RAM (МиБ) на VM для проверки готовности."
  type        = number
  default     = 5500
}

variable "host_min_free_disk_gb" {
  description = "Минимум свободного места в /var/lib (ГиБ) для проверки готовности."
  type        = number
  default     = 20
}

# ----------------------------- стенд / сеть ----------------------------------
variable "stack_prefix" {
  description = "Префикс Docker-объектов (сети/тома/проект Compose)."
  type        = string
  default     = "obs"
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,10}$", var.stack_prefix))
    error_message = "stack_prefix: 2-11 символов [a-z0-9], начинается с буквы."
  }
}

variable "lab_domain" {
  description = "Локальный домен стенда (записи в /etc/hosts хоста)."
  type        = string
  default     = "lab.local"
}

variable "extra_san_dns_names" {
  description = "Дополнительные DNS-имена для SAN серверного сертификата."
  type        = list(string)
  default     = []
}

variable "edge_bind_ip" {
  description = "IP, на котором nginx публикует 80/443. Пусто = vm_host. 0.0.0.0 — для NAT port-forwarding."
  type        = string
  default     = ""
}

variable "allowed_cidrs" {
  description = "Подсети, которым разрешён доступ к служебным UI (allowlist nginx)."
  type        = list(string)
  default     = ["192.168.56.0/24"]
}

variable "docker_host_gateway_ip" {
  description = "IP docker0 (bip из daemon.json). На нём слушает node_exporter."
  type        = string
  default     = "172.17.0.1"
}

variable "docker_networks" {
  description = "Внешние Docker-сети стенда (создаёт Terraform, использует Compose)."
  type = map(object({
    subnet   = string
    gateway  = string
    internal = bool
  }))
  default = {
    edge       = { subnet = "172.30.10.0/24", gateway = "172.30.10.1", internal = false }
    monitoring = { subnet = "172.30.20.0/24", gateway = "172.30.20.1", internal = false }
    app        = { subnet = "172.30.30.0/24", gateway = "172.30.30.1", internal = true }
    dockerapi  = { subnet = "172.30.40.0/24", gateway = "172.30.40.1", internal = true }
  }
  validation {
    condition     = alltrue([for k in ["edge", "monitoring", "app", "dockerapi"] : contains(keys(var.docker_networks), k)])
    error_message = "docker_networks должен содержать ключи edge, monitoring, app, dockerapi."
  }
}

variable "docker_volumes" {
  description = "Постоянные Docker-тома (логические имена; физические: <stack_prefix>_<имя>)."
  type        = list(string)
  default = [
    "vm_data",
    "vl_data",
    "vmagent_data",
    "pg_data",
    "grafana_data",
    "alertmanager_data",
    "alloy_data",
    "minio_data",
    "vt_data",
  ]
  validation {
    condition     = alltrue([for v in ["vm_data", "vl_data", "vmagent_data", "pg_data", "grafana_data", "alertmanager_data", "alloy_data", "minio_data", "vt_data"] : contains(var.docker_volumes, v)])
    error_message = "docker_volumes должен содержать все тома из docker-compose.yml (в т.ч. vt_data — добавлен в v1.1)."
  }
}

variable "timezone" {
  description = "Часовой пояс контейнеров (TZ)."
  type        = string
  default     = "UTC"
}

# ----------------------------- хранение --------------------------------------
variable "vm_retention" {
  description = "Retention VictoriaMetrics (-retentionPeriod), например 30d."
  type        = string
  default     = "30d"
}

variable "vl_retention" {
  description = "Retention VictoriaLogs (-retentionPeriod), например 14d."
  type        = string
  default     = "14d"
}

variable "vl_max_disk_usage" {
  description = "Потолок диска VictoriaLogs (-retention.maxDiskSpaceUsageBytes)."
  type        = string
  default     = "8GiB"
}

variable "vmagent_max_disk_usage" {
  description = "Дисковый буфер vmagent при недоступности VictoriaMetrics."
  type        = string
  default     = "1GB"
}

variable "vt_retention" {
  description = "Retention VictoriaTraces (-retentionPeriod), например 7d."
  type        = string
  default     = "7d"
}

variable "vt_max_disk_usage" {
  description = "Потолок диска VictoriaTraces (-retention.maxDiskSpaceUsageBytes)."
  type        = string
  default     = "4GiB"
}

# ----------------------------- кардинальность (vmagent) ---------------------
variable "vmagent_max_hourly_series" {
  description = "Лимит уникальных рядов, отправляемых vmagent за час (-remoteWrite.maxHourlySeries)."
  type        = number
  default     = 200000
  validation {
    condition     = var.vmagent_max_hourly_series >= 10000 && floor(var.vmagent_max_hourly_series) == var.vmagent_max_hourly_series
    error_message = "vmagent_max_hourly_series: целое число не меньше 10000 (стенд сам отдаёт ~50 тыс. рядов)."
  }
}

variable "vmagent_max_daily_series" {
  description = "Лимит уникальных рядов, отправляемых vmagent за сутки (-remoteWrite.maxDailySeries)."
  type        = number
  default     = 500000
  validation {
    condition     = var.vmagent_max_daily_series >= 10000 && floor(var.vmagent_max_daily_series) == var.vmagent_max_daily_series
    error_message = "vmagent_max_daily_series: целое число не меньше 10000."
  }
}

variable "vmagent_series_limit_per_target" {
  description = "Лимит уникальных рядов одного scrape target по умолчанию (-promscrape.seriesLimitPerTarget)."
  type        = number
  default     = 20000
  validation {
    condition     = var.vmagent_series_limit_per_target >= 1000 && floor(var.vmagent_series_limit_per_target) == var.vmagent_series_limit_per_target
    error_message = "vmagent_series_limit_per_target: целое число не меньше 1000 (node_exporter и cAdvisor отдают тысячи рядов)."
  }
}

variable "otel_traces_sample_ratio" {
  description = "Доля трейсов demo-app, которые сохраняются (OTEL_TRACES_SAMPLER_ARG, 0..1)."
  type        = number
  default     = 1
  validation {
    condition     = var.otel_traces_sample_ratio >= 0 && var.otel_traces_sample_ratio <= 1
    error_message = "otel_traces_sample_ratio должен быть в диапазоне 0..1."
  }
}

# ----------------------------- алертинг --------------------------------------
variable "alerting_mode" {
  description = "telegram — уведомления в Telegram; offline — локальный Mailpit (без интернета)."
  type        = string
  default     = "telegram"
  validation {
    condition     = contains(["telegram", "offline"], var.alerting_mode)
    error_message = "alerting_mode: telegram или offline."
  }
}

variable "alert_env" {
  description = "Значение внешней метки env для метрик и алертов."
  type        = string
  default     = "lab"
}

variable "telegram_bot_token" {
  description = "Токен бота от @BotFather."
  type        = string
  sensitive   = true
  default     = "CHANGE_ME_TELEGRAM_BOT_TOKEN"
}

variable "telegram_chat_id" {
  description = "ID чата/группы (для групп отрицательный, например -1001234567890)."
  type        = string
  default     = "-1001234567890"
  validation {
    condition     = can(regex("^-?[0-9]+$", var.telegram_chat_id))
    error_message = "telegram_chat_id должен быть целым числом."
  }
}

# Внешний dead man's switch (ADR-0012): ping-URL healthchecks.io, Better Stack
# Heartbeats и аналогов. Пусто — выключен (make verify / make doctor предупредят).
# URL сам по себе секрет: кто его знает, может «пинговать» за стенд —
# лучше TF_VAR_deadman_url, чем файл tfvars.
variable "deadman_url" {
  description = "Ping-URL внешнего heartbeat-сервиса (https://...); пусто — dead man's switch выключен."
  type        = string
  sensitive   = true
  default     = ""
  validation {
    condition     = var.deadman_url == "" || can(regex("^https://\\S+$", var.deadman_url))
    error_message = "deadman_url: пустая строка (выключено) или https://-URL без пробелов."
  }
}

# ----------------------------- сервисы ---------------------------------------
variable "grafana_admin_user" {
  description = "Логин администратора Grafana."
  type        = string
  default     = "admin"
}

variable "basic_auth_user" {
  description = "Пользователь Basic Auth nginx для alerts/vm/logs."
  type        = string
  default     = "obs-admin"
}

variable "nginx_rate_limit_rps" {
  description = "Лимит запросов nginx на IP (r/s)."
  type        = number
  default     = 20
}

variable "traffic_rps" {
  description = "Интенсивность фонового трафика traffic-gen (запросов/с)."
  type        = number
  default     = 5
}

variable "demo_app_version" {
  description = "Тег образа демо-приложения."
  type        = string
  default     = "1.0.0"
}

variable "enable_minio" {
  description = "Включить профиль backup-s3 (локальный MinIO + rclone)."
  type        = bool
  default     = false
}

variable "minio_root_user" {
  description = "Root-пользователь MinIO (пароль генерируется)."
  type        = string
  default     = "obs-minio"
}

variable "minio_bucket" {
  description = "Бакет для бэкапов в MinIO."
  type        = string
  default     = "obs-backups"
}

variable "enable_debug_ports" {
  description = "Подключить docker-compose.debug.yml (порты только на 127.0.0.1 VM, доступ через SSH-туннель)."
  type        = bool
  default     = false
}

# ----------------------------- бэкапы ----------------------------------------
variable "backup_root" {
  description = "Каталог бэкапов на VM."
  type        = string
  default     = "/var/backups/obs-lab"
}

variable "backup_retention_days" {
  description = "Сколько дней хранить локальные бэкапы."
  type        = number
  default     = 7
}

# ----------------------------- PKI -------------------------------------------
variable "ca_validity_days" {
  description = "Срок действия локального Root CA (дни)."
  type        = number
  default     = 3650
}

variable "server_cert_validity_days" {
  description = "Срок действия серверного сертификата (дни)."
  type        = number
  default     = 365
}

variable "cert_early_renewal_days" {
  description = "За сколько дней до истечения `terraform apply` перевыпустит сертификат."
  type        = number
  default     = 30
}
