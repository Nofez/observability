# =============================================================================
# terraform/tests/plan.tftest.hcl — модульные тесты конфигурации (terraform test).
# Только command = plan: ничего не создаётся, к VM никто не подключается —
# провайдер docker подменён mock_provider (Terraform >= 1.7). tls/random/local —
# настоящие провайдеры: работают локально и в plan файлов не пишут.
# Запуск: make test (scripts/lint.sh terraform-test) или вручную:
#   terraform -chdir=terraform init -backend=false && terraform -chdir=terraform test
# =============================================================================
mock_provider "docker" {}

# Общие значения для всех run: без файла ключа (file() не вызывается).
variables {
  ssh_private_key_path = ""
  ssh_use_agent        = true
}

run "defaults" {
  command = plan

  assert {
    condition     = length(docker_network.this) == 4
    error_message = "Ожидались 4 Docker-сети: edge, monitoring, app, dockerapi."
  }

  assert {
    condition     = docker_network.this["app"].internal && docker_network.this["dockerapi"].internal
    error_message = "Сети app и dockerapi должны быть internal (без выхода наружу)."
  }

  assert {
    condition     = !docker_network.this["edge"].internal && !docker_network.this["monitoring"].internal
    error_message = "Сети edge и monitoring не должны быть internal."
  }

  assert {
    condition     = docker_network.this["monitoring"].name == "obs_monitoring"
    error_message = "Имя сети: <stack_prefix>_<ключ> — на него ссылается docker-compose.yml."
  }

  assert {
    condition     = length(docker_volume.this) == 9 && contains(keys(docker_volume.this), "vt_data")
    error_message = "Ожидались 9 томов, включая vt_data (VictoriaTraces)."
  }

  assert {
    condition     = output.compose_files == "docker-compose.yml"
    error_message = "По умолчанию в COMPOSE_FILE только docker-compose.yml."
  }

  assert {
    condition     = output.compose_profiles == ""
    error_message = "По умолчанию профили Compose не включены (режим telegram, без MinIO)."
  }

  assert {
    condition     = length(tls_cert_request.server.ip_addresses) == 1 && contains(tls_cert_request.server.ip_addresses, "192.168.56.10")
    error_message = "IP SAN сертификата — адрес VM."
  }

  assert {
    condition     = length(tls_cert_request.server.dns_names) == 5 && contains(tls_cert_request.server.dns_names, "logs.lab.local")
    error_message = "DNS SAN — пять имён сервисов *.lab.local."
  }

  assert {
    condition     = strcontains(local_file.allowlist.content, "172.30.30.0/24 1;") && strcontains(local_file.allowlist.content, "192.168.56.0/24 1;")
    error_message = "allowlist nginx должен содержать подсети Docker и allowed_cidrs."
  }

  assert {
    condition     = local_sensitive_file.stack_env.file_permission == "0600" && local_sensitive_file.htpasswd.file_permission == "0600"
    error_message = ".env и htpasswd должны создаваться с правами 0600."
  }

  assert {
    condition     = length(local_sensitive_file.secret) == 9
    error_message = "Ожидались 9 файлов секретов: 8 Docker secrets и deadman_url (его читает таймер obs-deadman)."
  }

  assert {
    condition     = local_sensitive_file.secret["deadman_url"].content == ""
    error_message = "По умолчанию внешний dead man's switch выключен (deadman_url пуст)."
  }
}

run "offline_minio_debug" {
  command = plan

  variables {
    alerting_mode      = "offline"
    enable_minio       = true
    enable_debug_ports = true
    edge_bind_ip       = "0.0.0.0"
  }

  assert {
    condition     = output.compose_files == "docker-compose.yml:docker-compose.minio.yml:docker-compose.debug.yml"
    error_message = "MinIO и debug-порты добавляют свои compose-файлы в COMPOSE_FILE."
  }

  assert {
    condition     = output.compose_profiles == "offline,backup-s3"
    error_message = "Офлайн-режим и MinIO включают профили offline и backup-s3."
  }

  assert {
    condition     = length(tls_cert_request.server.ip_addresses) == 1 && contains(tls_cert_request.server.ip_addresses, "192.168.56.10")
    error_message = "0.0.0.0 (публикация для NAT) не должен попадать в SAN сертификата."
  }
}

run "custom_prefix_and_domain" {
  command = plan

  variables {
    stack_prefix        = "lab2"
    lab_domain          = "obs.test"
    extra_san_dns_names = ["grafana.obs.test", "extra.obs.test"]
  }

  assert {
    condition     = docker_network.this["edge"].name == "lab2_edge" && docker_volume.this["vm_data"].name == "lab2_vm_data"
    error_message = "Префикс стенда применяется к сетям и томам."
  }

  assert {
    condition     = length(tls_cert_request.server.dns_names) == 6 && contains(tls_cert_request.server.dns_names, "extra.obs.test")
    error_message = "SAN = 5 имён сервисов + extra_san_dns_names без дублей."
  }

  assert {
    condition     = output.etc_hosts_line == "192.168.56.10 grafana.obs.test app.obs.test alerts.obs.test vm.obs.test logs.obs.test"
    error_message = "Строка /etc/hosts строится из vm_host и lab_domain."
  }
}

# --- валидация входных переменных: ошибочные значения отклоняются ---------------
run "rejects_unknown_alerting_mode" {
  command = plan

  variables {
    alerting_mode = "pager"
  }

  expect_failures = [var.alerting_mode]
}

run "rejects_bad_stack_prefix" {
  command = plan

  variables {
    stack_prefix = "Obs-Lab"
  }

  expect_failures = [var.stack_prefix]
}

run "rejects_bad_telegram_chat_id" {
  command = plan

  variables {
    telegram_chat_id = "@my_channel"
  }

  expect_failures = [var.telegram_chat_id]
}

run "rejects_missing_volume" {
  command = plan

  variables {
    docker_volumes = ["vm_data", "vl_data"]
  }

  expect_failures = [var.docker_volumes]
}

run "rejects_sample_ratio_out_of_range" {
  command = plan

  variables {
    otel_traces_sample_ratio = 1.5
  }

  expect_failures = [var.otel_traces_sample_ratio]
}

run "rejects_tiny_series_limit" {
  command = plan

  variables {
    vmagent_series_limit_per_target = 100
  }

  expect_failures = [var.vmagent_series_limit_per_target]
}

run "rejects_plain_http_deadman_url" {
  command = plan

  variables {
    deadman_url = "http://hc-ping.com/00000000-0000-0000-0000-000000000000"
  }

  expect_failures = [var.deadman_url]
}

run "rejects_network_set_without_dockerapi" {
  command = plan

  variables {
    docker_networks = {
      edge       = { subnet = "172.30.10.0/24", gateway = "172.30.10.1", internal = false }
      monitoring = { subnet = "172.30.20.0/24", gateway = "172.30.20.1", internal = false }
      app        = { subnet = "172.30.30.0/24", gateway = "172.30.30.1", internal = true }
    }
  }

  expect_failures = [var.docker_networks]
}
