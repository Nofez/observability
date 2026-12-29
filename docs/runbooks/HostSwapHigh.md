# HostSwapHigh

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | swap занят > 50% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VM активно использует swap — оперативной памяти не хватает рабочему набору.

## Влияние

- Многократное замедление хранилищ (VictoriaMetrics/VictoriaLogs читают данные постранично).

## Диагностика

1. Интенсивность свопинга:

```bash
# [VM]
vmstat 1 5   # si/so > 0 постоянно — активный свопинг
free -h
sudo smem -s swap -r 2>/dev/null | head || true
```

## Устранение

- Как [HostMemoryHigh](HostMemoryHigh.md): уменьшите лимиты или добавьте RAM.
- После устранения нехватки памяти swap освободится сам (или `sudo swapoff -a && sudo swapon -a` при достаточной RAM).

## Связанные алерты

- [HostMemoryHigh](HostMemoryHigh.md)
- [HostDiskIOSaturation](HostDiskIOSaturation.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
