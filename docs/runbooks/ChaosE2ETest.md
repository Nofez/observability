# ChaosE2ETest

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-chaos.yml`, группа `obs-chaos-e2e` (vmalert, MetricsQL) |
| **Условие** | ряд `obs_chaos_e2e_trigger{test_id}` > 0 (записывает `scripts/chaos-test.sh alert-e2e`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Синтетический алерт сквозной проверки доставки: vmalert → Alertmanager → Telegram/Mailpit и обратно RESOLVED.

## Влияние

- Нет — это тест. В Alertmanager у него свой маршрут с короткими таймингами.

## Диагностика

1. Запуск теста:

```bash
# [VM]
make chaos-alert
```

## Устранение

- Ничего делать не нужно. Если тест не проходит — смотрите [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md).

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)
- [Watchdog](Watchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
