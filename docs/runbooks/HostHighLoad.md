# HostHighLoad

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_load5 / число vCPU > 2` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Очередь на выполнение в 2+ раза длиннее числа vCPU. В load average входят и процессы в состоянии D (ожидание диска), поэтому причина бывает и в IO.

## Влияние

- Общая деградация отклика VM и всех сервисов стека.

## Диагностика

1. Разделите CPU и IO:

```bash
# [VM]
uptime
vmstat 1 5   # r — очередь на CPU, b и wa — ожидание IO
iostat -x 1 3
```

2. Процессы в состоянии D (заблокированы на IO):

```bash
# [VM]
ps -eo state,pid,cmd | awk '$1 == "D"'
```

## Устранение

- Высокий `wa`/`b` — см. [HostDiskIOSaturation](HostDiskIOSaturation.md): часто это swap или компакция VictoriaMetrics/VictoriaLogs.
- Высокий `r` при низком IO — как [HostHighCpuUsage](HostHighCpuUsage.md).
- Хронически — увеличьте ресурсы VM (README, раздел 4.2 Sizing).

## Связанные алерты

- [HostHighCpuUsage](HostHighCpuUsage.md)
- [HostDiskIOSaturation](HostDiskIOSaturation.md)
- [HostSwapHigh](HostSwapHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
