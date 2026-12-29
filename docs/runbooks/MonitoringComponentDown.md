# MonitoringComponentDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up == 0` для victoriametrics, vmalert, vmalert-logs, alertmanager, victorialogs, victoriatraces, grafana или alloy, 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Компонент самого стека наблюдаемости не отвечает на scrape. Метка `job` — какой именно.

## Влияние

- victoriametrics/vmalert — алерты по метрикам не вычисляются; alertmanager — уведомления не уходят; victorialogs/alloy — логи не собираются; victoriatraces — трейсы теряются; grafana — нет UI.

## Диагностика

1. Контейнер, healthcheck и логи:

```bash
# [VM]
docker compose ps <service>
docker compose logs --tail=100 <service>
make verify
```

## Устранение

- `docker compose up -d <service>`; ошибка конфигурации — `make lint`.
- Distroless-образы (victorialogs, victoriatraces) проверяются флагом `-healthcheck`; если healthcheck падает при работающем сервисе — README, Troubleshooting «healthcheck distroless».

## Связанные алерты

- [VMAgentDown](VMAgentDown.md)
- [Watchdog](Watchdog.md)
- [LogsWatchdog](LogsWatchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
