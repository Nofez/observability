# ContainerRestartLoop

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `changes(container_start_time_seconds[15m]) > 2` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Контейнер перезапускался больше двух раз за 15 минут — похоже на crash loop.

## Влияние

- Сервис большую часть времени недоступен; для экспортеров — дыры в метриках.

## Диагностика

1. Почему падает:

```bash
# [VM]
docker compose ps -a
docker compose logs --tail=200 <service>
docker inspect --format '{{.State.ExitCode}} {{.State.Error}} OOMKilled={{.State.OOMKilled}}' $(docker compose ps -aq <service>)
```

2. Logs Explorer: сервис `<service>`, уровни `error,fatal` — последние сообщения перед падением.

## Устранение

- Ошибка конфигурации после правки — `make lint`, исправить, `make sync && make reload` (или `make up`).
- OOM — [ContainerOomKilled](ContainerOomKilled.md).
- Нет доступа к тому/секрету (`permission denied`) — README, Troubleshooting 9.5.

## Связанные алерты

- [ContainerOomKilled](ContainerOomKilled.md)
- [ContainerFatalLogs](ContainerFatalLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
