# PostgresLowCacheHitRatio

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | cache hit ratio БД `demo` < 90% при заметной нагрузке, 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Большая доля чтений идёт с диска, а не из `shared_buffers` (128MB).

## Влияние

- Рост задержек запросов к БД и IO на VM.

## Диагностика

1. Demo App RED → «PostgreSQL»: cache hit ratio и `app_db_query_duration_seconds`.

2. Медленные запросы (`log_min_duration_statement=500`):

```bash
# [VM]
docker compose logs postgres | grep -i 'duration:' | tail -n 20
```

## Устранение

- Увеличьте `shared_buffers` в command сервиса postgres (и `mem_limit`), `make up`.
- Для стенда обычно временно: после перезапуска кэш прогревается за минуты.

## Связанные алерты

- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
