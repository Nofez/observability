# ExternalEndpointUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | проба `https://api.telegram.org` из VM не проходит 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет исходящего доступа к Telegram Bot API: NAT VM, DNS или блокировка. Алерты в Telegram в это время не доставляются (сам этот алерт тоже может не дойти — смотрите Alertmanager UI).

## Влияние

- Уведомления не доставляются (режим `alerting_mode = "telegram"`).

## Диагностика

1. Сеть и DNS из контейнера Alertmanager:

```bash
# [VM]
docker compose exec alertmanager wget -qO- -T 5 https://api.telegram.org >/dev/null && echo OK
resolvectl query api.telegram.org
ip route
```

## Устранение

- Проверьте NAT-адаптер VM (README 4.4) и DNS (`/etc/resolv.conf`).
- Для полностью офлайн-стенда переключитесь на Mailpit: `alerting_mode = "offline"` → `make apply && make up`.

## Связанные алерты

- [InternetEgressDown](InternetEgressDown.md)
- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)
- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
