# AlloyTracesRefused

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(otelcol_receiver_refused_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Приёмник OTLP в Alloy отклоняет спаны — чаще всего срабатывает `otelcol.processor.memory_limiter` (защита от OOM).

## Влияние

- Приложение теряет часть трейсов (SDK повторяет отправку ограниченно).

## Диагностика

1. Lab Overview → память контейнера alloy относительно лимита.

2. Логи:

```bash
# [VM]
docker compose logs --tail=100 alloy | grep -i -E 'memory|refus'
```

## Устранение

- Снизьте поток: `otel_traces_sample_ratio` или `traffic_rps`.
- Или поднимите `mem_limit` alloy и `limit` в memory_limiter (`configs/alloy/config.alloy`).

## Связанные алерты

- [AlloyTracesExportFailing](AlloyTracesExportFailing.md)
- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
