# HostDiskIOSaturation

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `rate(node_disk_io_time_seconds_total[5m]) > 0.9` 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Диск занят обслуживанием запросов более 90% времени — очередь IO растёт.

## Влияние

- Медленные запросы к VictoriaMetrics/VictoriaLogs, задержки PostgreSQL, рост load average.

## Диагностика

1. Кто нагружает диск:

```bash
# [VM]
iostat -x 1 5
sudo iotop -o -b -n 3 | head -n 20
vmstat 1 5   # колонки si/so — свопинг
```

## Устранение

- Свопинг — см. [HostSwapHigh](HostSwapHigh.md).
- Во время бэкапа (03:30) — ожидаемо кратковременно; `obs-backup.service` уже запущен с `IOSchedulingClass=best-effort` и низким приоритетом.
- Хост-диск HDD или переполненный — переместите диск VM на SSD.

## Связанные алерты

- [HostHighLoad](HostHighLoad.md)
- [HostSwapHigh](HostSwapHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
