# HostDiskWillFillIn24h

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `predict_linear(avail[6h], 24h) < 0` при свободных < 40%, 30 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Линейный прогноз по последним 6 часам: раздел заполнится в течение суток. Ранний сигнал до [HostDiskSpaceLow](HostDiskSpaceLow.md).

## Влияние

- Пока нет — это предупреждение с запасом времени.

## Диагностика

1. Lab Overview → «Disk usage by mountpoint»: найдите, когда начался рост.

2. Что растёт быстрее всего (повторите через 10-15 минут и сравните):

```bash
# [VM]
sudo du -xs /var/lib/docker/volumes/* 2>/dev/null | sort -n | tail -n 5
du -s /var/backups/obs-lab 2>/dev/null
```

3. Запущен ли `make chaos-disk` — он даёт именно такой рост.

## Устранение

- Те же меры, что для [HostDiskSpaceLow](HostDiskSpaceLow.md), но спокойно, в рабочее время.
- Резкий рост VictoriaMetrics — проверьте кардинальность: [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
