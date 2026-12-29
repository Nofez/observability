# TlsCertExpiringSoon

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | до истечения серверного сертификата edge < 30 дней (warning) или < 7 дней (critical) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Сертификат nginx (выпущен Terraform от локального CA) скоро истечёт. Terraform перевыпускает его автоматически при `make apply`, если осталось меньше `cert_early_renewal_days`.

## Влияние

- После истечения браузеры и blackbox получат ошибку TLS — все UI недоступны.

## Диагностика

1. Срок действия:

```bash
# [HOST]
openssl s_client -connect grafana.<LAB_DOMAIN>:443 -servername grafana.<LAB_DOMAIN> </dev/null 2>/dev/null | openssl x509 -noout -dates
```

## Устранение

- `make apply` (перевыпуск по early_renewal) или принудительно `make rotate-certs` — новый ключ и сертификат, передача на VM и перезапуск nginx.
- CA не меняется — переустанавливать доверие на хосте не нужно.

## Связанные алерты

- [EndpointDown](EndpointDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
