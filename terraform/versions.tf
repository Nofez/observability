# =============================================================================
# versions.tf — версии Terraform и провайдеров.
# Ограничения "~>" фиксируют мажор/минор; точные версии (с хешами) фиксирует
# файл .terraform.lock.hcl, который создаётся при `terraform init` и должен
# быть закоммичен. Обновление: `terraform init -upgrade` + ревью diff lock-файла.
# =============================================================================
terraform {
  # >= 1.7: terraform test с mock_provider (terraform/tests/*.tftest.hcl).
  required_version = ">= 1.7.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.5"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
