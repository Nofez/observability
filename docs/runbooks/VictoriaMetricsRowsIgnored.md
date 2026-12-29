# VictoriaMetricsRowsIgnored

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_rows_ignored_total[5m]) > 0` 5 минут (метка `reason`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VictoriaMetrics отбрасывает часть входящих строк: слишком старые/будущие метки времени, слишком длинные метки, превышение лимитов.

## Влияние

- Часть данных молча теряется.

## Диагностика

1. Причина в логах:

```bash
# [VM]
docker compose logs victoriametrics | grep -i ignor | tail -n 20
```

## Устранение

- `reason=too_small_timestamp`/`too_big_timestamp` — рассинхрон часов: [HostClockSkew](HostClockSkew.md).
- Длинные метки — укоротите на источнике или в relabel.

## Связанные алерты

- [HostClockSkew](HostClockSkew.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
