# =============================================================================
# backend.tf — хранение state.
#
# По умолчанию: локальный backend (terraform/terraform.tfstate на хост-машине).
# ВНИМАНИЕ: state содержит приватные ключи CA/сервера и пароли — файл в
# .gitignore, храните его как секрет (см. `make backup-host-secrets`).
# =============================================================================
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}

# -----------------------------------------------------------------------------
# Пример remote state в ЛОКАЛЬНОМ S3-совместимом хранилище (MinIO из профиля
# backup-s3, docker-compose.minio.yml). Полностью офлайн, без облаков.
#
# Порядок перехода (все команды — на [HOST]):
#   1. terraform.tfvars: enable_minio = true  ->  make apply && make sync && make up
#      (minio-init создаст бакет "tfstate").
#   2. Пробросьте S3 API MinIO на хост:  make tunnel-minio   (127.0.0.1:9000)
#   3. export AWS_ACCESS_KEY_ID=obs-minio
#      export AWS_SECRET_ACCESS_KEY="$(ssh ops@192.168.56.10 cat /opt/observability/.generated/secrets/minio_root_password)"
#   4. Закомментируйте выше блок terraform с backend "local",
#      раскомментируйте блок ниже и выполните:
#         terraform init -migrate-state
#
# Оговорка: MinIO работает на той же VM, которой управляет этот Terraform —
# для тренировки это допустимо, но при потере VM потеряется и state.
# Для "честного" remote state поднимите тот же образ MinIO на хост-машине.
#
# terraform {
#   backend "s3" {
#     bucket                      = "tfstate"
#     key                         = "obs-lab/terraform.tfstate"
#     region                      = "us-east-1"
#     endpoints                   = { s3 = "http://127.0.0.1:9000" }
#     use_path_style              = true
#     skip_credentials_validation = true
#     skip_requesting_account_id  = true
#     skip_metadata_api_check     = true
#     skip_region_validation      = true
#     skip_s3_checksum            = true
#     use_lockfile                = true # Terraform >= 1.10: блокировка через объект .tflock
#   }
# }
# -----------------------------------------------------------------------------
