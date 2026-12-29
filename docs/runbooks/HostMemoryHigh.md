# HostMemoryHigh

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | доступной памяти меньше 10% (warning, 5m) или 3% (critical, 2m) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

`MemAvailable` VM почти исчерпан. Учитывается вся VM, а не лимиты контейнеров.

## Влияние

- Риск OOM-kill процессов ядром (жертвой часто становится самый крупный — VictoriaMetrics или VictoriaLogs).
- Активный swap резко замедляет хранилища.

## Диагностика

1. Кто занимает память:

```bash
# [VM]
free -h
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}'
ps -eo rss,cmd --sort=-rss | head -n 10
```

2. Lab Overview → «Memory» и «Container memory vs mem_limit»: сумма `mem_limit` стека (README 2.3) не должна превышать RAM VM за вычетом ~1 ГБ на ОС.

3. Уже были OOM-kill?

```bash
# [VM]
dmesg -T | grep -i 'killed process' | tail -n 5
```

## Устранение

- Временная мера — остановить необязательное: `docker compose stop traffic-gen`.
- Уменьшите `-memory.allowedPercent` или `mem_limit` крупных сервисов в docker-compose.yml и `make up`.
- Добавьте RAM виртуальной машине (рекомендуется 8 ГБ, README 4.2).

## Связанные алерты

- [HostOomKillDetected](HostOomKillDetected.md)
- [HostSwapHigh](HostSwapHigh.md)
- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
