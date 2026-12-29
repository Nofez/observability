# DemoAppDbUnhealthy

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | `max(app_db_up) == 0` 1 минуту |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Фоновая проверка `SELECT 1` из demo-app (раз в 10 секунд) не проходит: приложение не может достучаться до PostgreSQL.

## Влияние

- Запросы Items API отвечают 503 «database unavailable».

## Диагностика

1. Со стороны приложения и БД:

```bash
# [VM]
docker compose logs --tail=50 demo-app | grep -i 'db health\|database error'
docker compose ps postgres
```

2. Если горит [PostgresDown](PostgresDown.md) — этот алерт подавлен inhibit-правилом, работайте по нему.

## Устранение

- PostgreSQL упал — [PostgresDown](PostgresDown.md).
- Пароль роли `app` рассинхронизирован с секретом после пересоздания `.generated` — `make psql` → `ALTER ROLE app PASSWORD '<.generated/secrets/app_db_password>';`, затем `docker compose restart demo-app`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
