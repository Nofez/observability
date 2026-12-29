# ContainerOomKilled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `increase(container_oom_events_total[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внутри контейнера сработал OOM по лимиту памяти cgroup: процесс убит ядром.

## Влияние

- Рестарт сервиса; для хранилищ — повторная загрузка индексов и короткая недоступность.

## Диагностика

1. Какой контейнер и когда:

```bash
# [VM]
docker inspect --format '{{.Name}} OOMKilled={{.State.OOMKilled}} restarts={{.RestartCount}}' $(docker compose ps -aq)
dmesg -T | grep -i 'memory cgroup out of memory' | tail -n 5
```

## Устранение

- Как [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md): лимит выше или потребление ниже.
- Повторяющийся OOM приводит к [ContainerRestartLoop](ContainerRestartLoop.md).

## Связанные алерты

- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)
- [ContainerRestartLoop](ContainerRestartLoop.md)
- [HostOomKillDetected](HostOomKillDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
