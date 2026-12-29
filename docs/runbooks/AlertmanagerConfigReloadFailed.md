# AlertmanagerConfigReloadFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `alertmanager_config_last_reload_successful == 0` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alertmanager не принял новую конфигурацию и работает со старой маршрутизацией.

## Влияние

- Изменения маршрутов, получателей или тихих часов не применены.

## Диагностика

1. Ошибка:

```bash
# [VM]
docker compose logs --tail=50 alertmanager | grep -i error
```

## Устранение

- `make lint` (amtool check-config) и `make test` (тесты маршрутов) → исправить → `make sync && make reload`.

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
