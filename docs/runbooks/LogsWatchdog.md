# LogsWatchdog

| | |
|---|---|
| **Severity** | `none` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-watchdog` (vmalert-logs, LogsQL) |
| **Условие** | `* \| stats count()` — горит всегда (severity `none`, маршрут `blackhole`) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Heartbeat алертинга по логам: VictoriaLogs → vmalert-logs → Alertmanager. Пропал — не работает vmalert-logs или VictoriaLogs.

## Влияние

- Алерты по логам (SSH, всплески ошибок) не вычисляются.

## Диагностика

1. Проверка цепочки:

```bash
# [VM]
docker compose ps vmalert-logs victorialogs
docker compose logs --tail=50 vmalert-logs
make verify   # раздел 4/8
```

## Устранение

- Поднимите vmalert-logs/VictoriaLogs; ошибки правил — `make lint` (dryRun с `-rule.defaultRuleType=vlogs`).

## Связанные алерты

- [Watchdog](Watchdog.md)
- [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
