# DemoAppDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | нет ни одной живой цели `job="demo-app"` 1 минуту (`or vector(0)` ловит пропажу из DNS SD) |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Ни одна реплика demo-app не отвечает на `/metrics`: контейнер остановлен, упал или не проходит старт.

## Влияние

- Items API недоступен (SLO доступности горит); edge отдаёт 502.
- Симптомные алерты `service=demo-app` (5xx, latency, пробы) подавлены inhibit-правилом.

## Диагностика

1. Контейнер, healthcheck, логи:

```bash
# [VM]
docker compose ps demo-app
docker compose logs --tail=100 demo-app
```

2. Не идёт ли chaos-сценарий:

```bash
# [VM]
pgrep -af 'chaos-test.sh app-down' || echo 'chaos app-down не запущен'
```

## Устранение

- `make up` (или `docker compose up -d demo-app`); после `make chaos-app-down` контейнер стартует сам.
- Падает на старте — ошибка импорта/зависимостей после правки `app/`: `docker compose build demo-app` и смотрите traceback.
- Нет подключения к БД на старте — приложение всё равно стартует (`/livez`), проблема БД видна по [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md).

## Связанные алерты

- [EndpointDown](EndpointDown.md)
- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
