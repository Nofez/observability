# VictoriaMetricsDiskLow

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `vm_free_disk_space_bytes < 2 GiB` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На томе VictoriaMetrics мало места. При < 1 ГБ (`-storage.minFreeDiskSpaceBytes`) хранилище перестанет принимать данные.

## Влияние

- Скоро — read-only VictoriaMetrics и потеря новых метрик (vmagent будет буферизовать).

## Диагностика

1. Место:

```bash
# [VM]
df -h /var/lib/docker
docker system df
```

## Устранение

- Те же шаги, что [HostDiskSpaceLow](HostDiskSpaceLow.md); быстрее всего освобождает место уменьшение `vm_retention` (данные старше удаляются в течение суток).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
