# DemoAppErrorLogBurst

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 30 записей уровня error от demo-app за минуту, 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по логам: всплеск ERROR в журнале приложения. Дополняет метрический [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md): ловит и ошибки, не дошедшие до HTTP-ответа (фоновые задачи, проверка БД).

## Влияние

- Как правило — пользовательские ошибки 5xx или потеря связи с БД.

## Диагностика

1. Logs Explorer: `{service="demo-app"} detected_level:=error` — сгруппируйте по `msg` (например, `| stats by (msg) count()` в Explore).

2. Поле `trace_id` записи → «Открыть трейс» — где именно ошибка.

## Устранение

- По тексту ошибки: `database error` → [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md); `chaos` → `make chaos-reset`.

## Связанные алерты

- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
