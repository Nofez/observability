# DemoAppHigh5xxRate

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | доля 5xx > 5% (warning) или > 20% (critical) за 5 минут, 2 минуты |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Симптомный алерт: заметная доля ответов demo-app — ошибки сервера. Учитываются все маршруты, включая синтетический `/api/error` (около 1.5% фона).

## Влияние

- Пользователи получают ошибки; бюджет SLO доступности расходуется.

## Диагностика

1. Demo App RED → «5xx ratio» и разбивка по маршрутам: ошибки на всех `/api/*` (chaos, БД) или на одном маршруте.

2. Chaos-режим и логи ошибок:

```bash
# [VM]
make chaos-status
docker compose logs --tail=50 demo-app | grep '"level": "error"'
```

3. Logs Explorer → `{service="demo-app"} detected_level:=error`; поле `trace_id` → «Открыть трейс» покажет, на каком спане ошибка (БД или само приложение).

## Устранение

- Chaos-режим — `make chaos-reset`.
- Ошибки БД (`database error`) — [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md) / [PostgresDown](PostgresDown.md).
- После выкладки новой версии — откат: предыдущий `demo_app_version` в terraform.tfvars → `make apply && make up`.

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)
- [DemoAppErrorLogBurst](DemoAppErrorLogBurst.md)
- [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
