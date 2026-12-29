# SLOErrorBudgetBurnPage

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/slo-demo-app.yml`, группа `obs-slo-alerts` (vmalert, MetricsQL) |
| **Условие** | burn rate > 14.4 в окнах 1h и 5m или > 6 в окнах 6h и 30m, 2 минуты |
| **Дашборд** | Demo App — SLO & error budget — `https://grafana.<LAB_DOMAIN>/d/obs-demo-slo` |

## Что это значит

Бюджет ошибок SLO Items API (`demo-app-availability`: 99.5% без 5xx; `demo-app-latency`: 99% быстрее 250 мс) сгорает так быстро, что при сохранении темпа закончится за часы-дни. Метка `slo` показывает, какой SLO. Это главный «пейджинговый» алерт приложения: он про пользователей, а не про отдельные метрики.

## Влияние

- Пользователи массово получают ошибки или медленные ответы прямо сейчас.
- 2% месячного бюджета уходит за час (порог 14.4) — промедление дорого.

## Диагностика

1. Дашборд Demo App SLO: какой SLO горит, в каких окнах burn rate выше порога, сколько бюджета осталось.

2. Demo App RED: маршрут и тип проблемы (5xx или задержка); симптомные алерты [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md) / [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md) обычно горят параллельно.

3. Logs Explorer `{service="demo-app"} detected_level:=error` → поле `trace_id` → трейс: БД или код.

4. Chaos-сценарий (`make chaos-slo` вызывает этот алерт намеренно):

```bash
# [VM]
make chaos-status
```

## Устранение

- Остановить источник ошибок: `make chaos-reset`, откат версии, восстановление БД.
- После устранения алерт гаснет быстро благодаря короткому окну (5m/30m), даже если длинное окно ещё «помнит» всплеск.
- Разбор: сколько бюджета потрачено (дашборд SLO) — при исчерпании бюджета по политике SLO заморозьте рискованные изменения до восстановления.

## Связанные алерты

- [SLOErrorBudgetBurnTicket](SLOErrorBudgetBurnTicket.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
