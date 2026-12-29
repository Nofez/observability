# InternetEgressDown

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внешняя ICMP-проба (`scope=external`) не проходит 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет выхода в интернет из VM. В офлайн-режиме это ожидаемо.

## Влияние

- Не работают Telegram-уведомления, установка плагинов Grafana, `make pull`. Следствия подавлены inhibit-правилом.

## Диагностика

1. Маршрут по умолчанию и DNS:

```bash
# [VM]
ip route
ping -c 3 1.1.1.1
resolvectl status | head -n 20
```

## Устранение

- Включите NAT-адаптер VM или используйте `alerting_mode = "offline"`.

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
