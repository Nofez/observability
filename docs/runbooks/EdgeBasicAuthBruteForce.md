# EdgeBasicAuthBruteForce

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 20 ответов nginx с кодом 401 для одного `remote_addr` за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по access-логам edge: с одного адреса подбирают пароль — Basic Auth (`alerts.`, `vm.`, `logs.`) или вход в Grafana (её `/login` при неверном пароле тоже отвечает 401). Адрес уже прошёл IP allowlist, значит он из разрешённой сети.

## Влияние

- При слабом пароле — доступ к Alertmanager (silence заглушит любые алерты), VMUI и логам.

## Диагностика

1. Откуда и на какие хосты:

```bash
# [VM]
# Logs Explorer или curl в VictoriaLogs:
docker compose run --rm --no-deps -T toolbox -fsS -G http://victorialogs:9428/select/logsql/query --data-urlencode 'query=_time:15m {service="nginx"} status:=401 | stats by (remote_addr, http_host) count() as n'
```

2. Учебная имитация — `make chaos-basic-auth` (30 неверных паролей с самой VM).

## Устранение

- Свой браузер с устаревшим паролем — обновите пароль в менеджере паролей (`make passwords` покажет актуальный).
- Чужой адрес — сузьте `allowed_cidrs` в terraform.tfvars и `make apply`; пароль Basic Auth генерирует Terraform (`random_password`) — при подозрении на утечку пересоздайте: `terraform -chdir=terraform apply -replace=random_password.basic_auth`.
- fail2ban для nginx в стенде намеренно не настроен: access-лог живёт в контейнере и уходит в VictoriaLogs, а fail2ban читает файлы и journald. Граница доступа — `allowed_cidrs`.

## Связанные алерты

- [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md)
- [SSHBruteForceDetected](SSHBruteForceDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
