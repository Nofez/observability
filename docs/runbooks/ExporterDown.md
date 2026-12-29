# ExporterDown

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up == 0` для cadvisor или blackbox-exporter, 3 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Не собираются метрики контейнеров (cAdvisor) или синтетики (blackbox).

## Влияние

- Алерты `Container*` или проб (`EndpointDown`, TLS) не вычисляются — слепая зона.

## Диагностика

1. Контейнер:

```bash
# [VM]
docker compose ps cadvisor blackbox-exporter
docker compose logs --tail=100 <service>
```

## Устранение

- `docker compose up -d <service>`. cAdvisor требует privileged и доступ к `/dev/kmsg` — после обновления ядра иногда нужен рестарт.

## Связанные алерты

- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
