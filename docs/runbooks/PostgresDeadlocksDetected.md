# PostgresDeadlocksDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `increase(pg_stat_database_deadlocks[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

PostgreSQL обнаружил взаимоблокировку и откатил одну из транзакций.

## Влияние

- Отдельные запросы завершаются ошибкой; при регулярности — признак ошибки в логике приложения.

## Диагностика

1. Детали из лога PostgreSQL (`log_lock_waits=on`):

```bash
# [VM]
docker compose logs postgres | grep -iA5 deadlock | tail -n 40
```

## Устранение

- Единый порядок захвата строк/таблиц в транзакциях приложения, короче транзакции.
- Демо-приложение не создаёт deadlock само — ищите ручные сессии `make psql`.

## Связанные алерты

- [PostgresHighRollbackRatio](PostgresHighRollbackRatio.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
