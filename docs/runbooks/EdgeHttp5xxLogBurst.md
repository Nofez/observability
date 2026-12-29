# EdgeHttp5xxLogBurst

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 30 ответов nginx с кодом ≥ 500 за минуту для одного `http_host`, 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по access-логам edge: nginx отдаёт много 5xx для хоста из метки `http_host`. Покрывает все UI (grafana, alerts, vm, logs), а не только demo-app.

## Влияние

- Пользователи этого хоста получают ошибки.

## Диагностика

1. Logs Explorer: `{service="nginx"} status:>=500` — поля `status`, `upstream_status`, `upstream_addr`.

2. 502/504 — upstream недоступен или не ответил вовремя; 500 от upstream — ошибка самого сервиса.

## Устранение

- Поднимите upstream; для demo-app — [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md).

## Связанные алерты

- [EndpointDown](EndpointDown.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
