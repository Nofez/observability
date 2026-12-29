# PostgresHighRollbackRatio

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | доля откатов транзакций в БД `demo` > 10% 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Приложение часто откатывает транзакции — ошибки запросов, конфликты или отменённые операции.

## Влияние

- Косвенный признак ошибок приложения и лишней нагрузки на БД.

## Диагностика

1. Logs Explorer: `{service="demo-app"} "database error"` — какие операции падают.

2. Ошибки на стороне PostgreSQL:

```bash
# [VM]
docker compose logs postgres | grep -E 'ERROR|FATAL' | tail -n 20
```

## Устранение

- Исправить причину ошибок из логов; во время `make chaos-*` — ожидаемо.

## Связанные алерты

- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [PostgresDeadlocksDetected](PostgresDeadlocksDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
