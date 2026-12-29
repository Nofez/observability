# =============================================================================
# tls.tf — локальный Root CA и SAN-сертификат для edge (nginx).
#   CA:     ECDSA P-384, по умолчанию 10 лет. Ключ остаётся ТОЛЬКО на хосте.
#   Server: ECDSA P-256, SAN = grafana/app/alerts/vm/logs.<lab_domain> + IP VM.
#   early_renewal_hours: если до истечения осталось меньше cert_early_renewal_days,
#   следующий `terraform apply` перевыпустит сертификат и передаст его на VM.
# =============================================================================
resource "tls_private_key" "ca" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_self_signed_cert" "ca" {
  private_key_pem       = tls_private_key.ca.private_key_pem
  is_ca_certificate     = true
  validity_period_hours = var.ca_validity_days * 24
  allowed_uses          = ["cert_signing", "crl_signing", "digital_signature"]

  subject {
    common_name         = "Observability Lab Root CA (${var.stack_prefix})"
    organization        = "Observability Lab"
    organizational_unit = "Local Root CA - lab use only"
  }
}

resource "tls_private_key" "server" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "tls_cert_request" "server" {
  private_key_pem = tls_private_key.server.private_key_pem
  dns_names       = local.tls_dns_names
  ip_addresses    = local.tls_ip_sans

  subject {
    common_name  = local.service_fqdns[0]
    organization = "Observability Lab"
  }
}

resource "tls_locally_signed_cert" "server" {
  cert_request_pem      = tls_cert_request.server.cert_request_pem
  ca_private_key_pem    = tls_private_key.ca.private_key_pem
  ca_cert_pem           = tls_self_signed_cert.ca.cert_pem
  validity_period_hours = var.server_cert_validity_days * 24
  early_renewal_hours   = var.cert_early_renewal_days * 24
  allowed_uses          = ["digital_signature", "server_auth"]
}

# ----------------------------- файлы на хосте --------------------------------
# .generated/ca/       — CA для импорта в доверенные хоста (ca.key не покидает хост)
# .generated/vm/tls/   — то, что уезжает на VM (ca.crt, lab.crt, lab.key)
resource "local_file" "ca_crt" {
  content              = tls_self_signed_cert.ca.cert_pem
  filename             = "${local.ca_dir}/ca.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_sensitive_file" "ca_key" {
  content              = tls_private_key.ca.private_key_pem
  filename             = "${local.ca_dir}/ca.key"
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_file" "vm_ca_crt" {
  content              = tls_self_signed_cert.ca.cert_pem
  filename             = "${local.vm_bundle_dir}/tls/ca.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_file" "server_crt" {
  content              = tls_locally_signed_cert.server.cert_pem
  filename             = "${local.vm_bundle_dir}/tls/lab.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_sensitive_file" "server_key" {
  content              = tls_private_key.server.private_key_pem
  filename             = "${local.vm_bundle_dir}/tls/lab.key"
  file_permission      = "0600"
  directory_permission = "0700"
}
