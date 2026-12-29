# PostgresLongRunningTransaction

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `pg_stat_activity_max_tx_duration > 300` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

В базе `demo` есть транзакция дольше 5 минут. Метрика `pg_stat_activity_max_tx_duration` зависит от версии postgres_exporter (см. README: возможная проверка при первом запуске).

## Влияние

- Держит блокировки и мешает autovacuum (раздувание таблиц).

## Диагностика

1. Найти виновника:

```bash
# [VM]
make psql
SELECT pid, now() - xact_start AS dur, state, query FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY dur DESC LIMIT 5;
```

## Устранение

- Завершите сессию: `SELECT pg_cancel_backend(<pid>);` (или `pg_terminate_backend`).
- Забытая интерактивная сессия `make psql` с `BEGIN` — закройте её.

## Связанные алерты

- [PostgresTooManyConnections](PostgresTooManyConnections.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
