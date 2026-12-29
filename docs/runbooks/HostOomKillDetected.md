# HostOomKillDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `increase(node_vmstat_oom_kill[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ядро VM убило процесс из-за нехватки памяти (глобальный OOM или OOM по лимиту cgroup контейнера).

## Влияние

- Упавший процесс перезапускается Docker (`restart: unless-stopped`), его данные в памяти потеряны.
- Если убит vmagent/VictoriaMetrics — пропуски в метриках.

## Диагностика

1. Кого убили:

```bash
# [VM]
dmesg -T | grep -iE 'out of memory|killed process' | tail -n 10
docker ps -a --filter status=exited --format 'table {{.Names}}\t{{.Status}}'
```

2. Был ли это лимит контейнера:

```bash
# [VM]
docker inspect --format '{{.Name}} OOMKilled={{.State.OOMKilled}}' $(docker ps -aq)
```

## Устранение

- OOM по лимиту контейнера — см. [ContainerOomKilled](ContainerOomKilled.md) и увеличьте `mem_limit`.
- Глобальный OOM — как [HostMemoryHigh](HostMemoryHigh.md).

## Связанные алерты

- [HostMemoryHigh](HostMemoryHigh.md)
- [ContainerOomKilled](ContainerOomKilled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
