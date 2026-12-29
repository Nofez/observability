# ContainerFatalLogs

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | в логах контейнера есть записи уровня fatal/panic (за минуту) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Компонент (метка `service`) сообщил о фатальной ошибке — обычно за этим следует аварийный выход и рестарт контейнера.

## Влияние

- Сервис перезапускается или потерял функцию.

## Диагностика

1. Logs Explorer: сервис из метки, уровень `fatal`.

2. Состояние и рестарты:

```bash
# [VM]
docker compose ps <service>
docker compose logs --tail=200 <service>
```

## Устранение

- По тексту ошибки; часто это неверная конфигурация после правки — `make lint`.

## Связанные алерты

- [ContainerRestartLoop](ContainerRestartLoop.md)
- [VMComponentErrorLogs](VMComponentErrorLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
