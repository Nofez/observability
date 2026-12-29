# ContainerMemoryNearLimit

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `service:container_memory_limit:ratio > 0.90` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Рабочий набор памяти контейнера (working set) превысил 90% его `mem_limit` из docker-compose.yml.

## Влияние

- Следующий шаг — OOM-kill процесса внутри контейнера по лимиту cgroup и рестарт сервиса.

## Диагностика

1. Фактическое потребление и лимиты:

```bash
# [VM]
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}'
```

2. Lab Overview → «Container memory vs mem_limit»: рост плавный (утечка/рост данных) или скачком (нагрузка).

## Устранение

- Увеличьте `mem_limit` сервиса в docker-compose.yml (и проверьте, что сумма лимитов влезает в RAM VM) → `make sync && make up`.
- Для VictoriaMetrics/VictoriaLogs/VictoriaTraces уменьшите `-memory.allowedPercent` — они подстраивают кэши под лимит.
- Alloy: уменьшите `limit` в `otelcol.processor.memory_limiter` или поток спанов (`otel_traces_sample_ratio`).

## Связанные алерты

- [ContainerOomKilled](ContainerOomKilled.md)
- [HostMemoryHigh](HostMemoryHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
