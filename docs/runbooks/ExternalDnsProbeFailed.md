# ExternalDnsProbeFailed

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внешний DNS не резолвит `api.telegram.org` 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

DNS-сервер, указанный в пробе (`configs/vmagent/targets/blackbox-dns.yml`), не отвечает или не резолвит имя.

## Влияние

- Нет доставки в Telegram.

## Диагностика

1. DNS VM:

```bash
# [VM]
resolvectl query api.telegram.org
cat /etc/resolv.conf
```

## Устранение

- Исправьте DNS VM (netplan `nameservers`) или используйте офлайн-режим.

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [InternetEgressDown](InternetEgressDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
