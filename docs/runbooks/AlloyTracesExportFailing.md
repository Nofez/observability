# AlloyTracesExportFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(otelcol_exporter_send_failed_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alloy не может отправить спаны в VictoriaTraces (`otelcol.exporter.otlphttp`): VictoriaTraces недоступна, перегружена или отклоняет данные.

## Влияние

- Трейсы теряются после исчерпания очереди экспортера; в Grafana нет свежих трейсов, кнопка «Открыть трейс» в логах ведёт в пустоту.

## Диагностика

1. VictoriaTraces и ошибки экспортера:

```bash
# [VM]
docker compose ps victoriatraces
docker compose logs --tail=100 alloy | grep -i -E 'otlp|export'
docker compose run --rm --no-deps -T toolbox -fsS http://victoriatraces:10428/health
```

## Устранение

- Поднимите VictoriaTraces; проверьте место (`vt_max_disk_usage`) и `mem_limit`.
- Временно уменьшите поток спанов: `otel_traces_sample_ratio = 0.1` → `make apply && make up`.

## Связанные алерты

- [AlloyTracesRefused](AlloyTracesRefused.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
