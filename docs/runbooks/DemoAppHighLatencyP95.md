# DemoAppHighLatencyP95

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | p95 задержки > 0.5 с (warning) или > 1.5 с (critical) 5 минут |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

95-й перцентиль времени ответа demo-app вырос. В фоне есть медленный синтетический `/api/slow` (до 800 мс) — поэтому порог выше, чем в SLO Items API.

## Влияние

- Медленные ответы; расход бюджета SLO задержки.

## Диагностика

1. Demo App RED → «Latency by route»: медленный один маршрут или все.

2. Панель «Медленные трейсы demo-app (> 250 мс)»: откройте трейс — время в спане БД (`select_items demo`) или в самом обработчике.

3. Chaos-задержка и CPU:

```bash
# [VM]
make chaos-status
docker stats --no-stream demo-app 2>/dev/null || docker stats --no-stream
```

## Устранение

- Chaos latency — `make chaos-reset`.
- Медленные запросы БД — [PostgresLowCacheHitRatio](PostgresLowCacheHitRatio.md), индексы.
- Троттлинг CPU — [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md).

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)
- [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
