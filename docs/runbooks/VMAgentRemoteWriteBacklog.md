# VMAgentRemoteWriteBacklog

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | в дисковом буфере vmagent > 10 МБ неотправленных данных, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не успевает отправить данные в VictoriaMetrics и копит их на диске (`/vmagentdata`).

## Влияние

- Метрики приходят с задержкой; при переполнении буфера — потеря данных ([VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)).

## Диагностика

1. Состояние VictoriaMetrics и ошибки remote write:

```bash
# [VM]
docker compose ps victoriametrics
docker compose logs --tail=50 vmagent | grep -i remote
```

## Устранение

- Восстановите VictoriaMetrics — после этого буфер досылается автоматически.
- При долгом простое увеличьте `vmagent_max_disk_usage`.

## Связанные алерты

- [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
