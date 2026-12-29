# Watchdog

| | |
|---|---|
| **Severity** | `none` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `vector(1)` — горит всегда (severity `none`, маршрут `blackhole`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Heartbeat цепочки алертинга по метрикам. Его ОТСУТСТВИЕ в Alertmanager означает, что vmalert или VictoriaMetrics не работают.

## Влияние

- Если пропал — алерты по метрикам не вычисляются или не доставляются.

## Диагностика

1. Есть ли Watchdog в Alertmanager:

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS -G http://alertmanager:9093/api/v2/alerts --data-urlencode 'filter=alertname="Watchdog"' | head -c 300
make verify
```

## Устранение

- Восстановите vmalert/VictoriaMetrics.
- Пропажу Watchdog замечает внешний dead man's switch (ADR-0012): `scripts/deadman-ping.sh` раз в минуту проверяет его в Alertmanager и пингует внешний сервис; пока Watchdog нет — шлёт `/fail`, а если мертва вся VM — пинги просто прекращаются. Включение: переменная Terraform `deadman_url` → `make apply && make deadman-install`.

## Связанные алерты

- [LogsWatchdog](LogsWatchdog.md)
- [VMAlertNotifierErrors](VMAlertNotifierErrors.md)
- [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
