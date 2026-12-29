# PostgresTooManyConnections

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | подключений > 80% `max_connections` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Пул подключений PostgreSQL близок к исчерпанию (`max_connections=100`).

## Влияние

- Новые подключения получат `too many clients` — ошибки 503 в приложении.

## Диагностика

1. Кто держит подключения:

```bash
# [VM]
make psql
-- в psql:
SELECT usename, application_name, state, count(*) FROM pg_stat_activity GROUP BY 1,2,3 ORDER BY 4 DESC;
```

## Устранение

- demo-app держит не больше 10 подключений (`AsyncConnectionPool max_size=10`) на реплику — при `--scale demo-app=N` их N×10.
- Повисшие `idle in transaction` — завершите: `SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE state = 'idle in transaction' AND now() - state_change > interval '5 min';`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)
- [PostgresLongRunningTransaction](PostgresLongRunningTransaction.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
