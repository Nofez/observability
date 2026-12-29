# AlloyLogsDropped

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(loki_write_dropped_entries_total[5m]) > 0` 5 минут |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Alloy исчерпал повторы отправки (`max_backoff_retries`) и выбрасывает записи логов.

## Влияние

- Потеря логов за период проблемы.

## Диагностика

1. Почему VictoriaLogs отклоняет/недоступна:

```bash
# [VM]
docker compose ps victorialogs
docker compose logs --tail=50 alloy | grep -i -E 'drop|error'
```

## Устранение

- Восстановите VictoriaLogs; при регулярных потерях — проверьте место на диске и `vl_max_disk_usage`.

## Связанные алерты

- [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
