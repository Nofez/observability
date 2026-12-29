# VMAlertNotifierErrors

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | ошибки отправки алертов vmalert/vmalert-logs в Alertmanager, 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Разорвана цепочка vmalert → Alertmanager: алерты вычисляются, но не доставляются.

## Влияние

- Ни одно уведомление не уйдёт, пока цепочка не восстановлена.

## Диагностика

1. Alertmanager и сеть monitoring:

```bash
# [VM]
docker compose ps alertmanager
docker compose logs --tail=50 vmalert vmalert-logs | grep -i notif
```

## Устранение

- Поднимите Alertmanager (`docker compose up -d alertmanager`); при ошибке конфигурации — `make lint`.

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)
- [Watchdog](Watchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
