# VMAgentPersistentQueueDropping

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_persistentqueue_bytes_dropped_total[5m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Дисковый буфер vmagent переполнен (`VMAGENT_MAX_DISK_USAGE`) — старые данные отбрасываются.

## Влияние

- Безвозвратная потеря метрик за период недоступности VictoriaMetrics.

## Диагностика

1. Почему VictoriaMetrics не принимает данные:

```bash
# [VM]
docker compose ps victoriametrics
docker compose logs --tail=100 victoriametrics
```

## Устранение

- Срочно восстановить VictoriaMetrics; затем при необходимости поднять `vmagent_max_disk_usage`.

## Связанные алерты

- [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md)
- [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
