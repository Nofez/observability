# AlertmanagerNotificationsFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `rate(alertmanager_notifications_failed_total[5m]) > 0` 5 минут (метка `integration`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alertmanager не может доставить уведомления через интеграцию (telegram или email).

## Влияние

- Люди не узнают об инцидентах; видно только в UI Alertmanager.

## Диагностика

1. Причина в логах:

```bash
# [VM]
docker compose logs --tail=100 alertmanager | grep -i notify
```

2. Telegram: неверный `telegram_bot_token`/`telegram_chat_id`, бот не добавлен в группу, нет выхода в интернет ([ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)).

3. Email (офлайн): не запущен Mailpit — `COMPOSE_PROFILES` должен содержать `offline`.

## Устранение

- Исправьте токен/chat_id в terraform.tfvars (или `TF_VAR_*`) → `make apply && make reload`.
- Проверьте доставку: `make chaos-alert` (FIRING и RESOLVED).

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [VMAlertNotifierErrors](VMAlertNotifierErrors.md)
- [ChaosE2ETest](ChaosE2ETest.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
