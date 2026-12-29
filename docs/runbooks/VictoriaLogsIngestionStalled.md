# VictoriaLogsIngestionStalled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(vl_rows_ingested_total[10m]) == 0` 10 минут |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

VictoriaLogs не принимает логи: Alloy не отправляет, docker-socket-proxy недоступен или VictoriaLogs отклоняет записи.

## Влияние

- Новые логи не сохраняются, алерты по логам (vmalert-logs) молчат.

## Диагностика

1. Цепочка Alloy → VictoriaLogs:

```bash
# [VM]
docker compose ps alloy docker-socket-proxy victorialogs
docker compose logs --tail=100 alloy | grep -i -E 'error|warn'
```

## Устранение

- Поднимите упавший компонент; ошибки конфигурации Alloy — `make lint` (alloy validate).
- docker-socket-proxy не стартует — проверьте `DISABLE_IPV6=1` и `docker compose logs docker-socket-proxy`.

## Связанные алерты

- [AlloyLogsDropped](AlloyLogsDropped.md)
- [LogsWatchdog](LogsWatchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
