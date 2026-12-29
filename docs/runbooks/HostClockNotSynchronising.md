# HostClockNotSynchronising

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_timex_sync_status == 0` и `maxerror >= 16 s`, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

chrony не синхронизирует время: недоступны NTP-серверы или сервис остановлен.

## Влияние

- Время начнёт дрейфовать — затем сработает [HostClockSkew](HostClockSkew.md).

## Диагностика

1. Сервис и источники:

```bash
# [VM]
systemctl status chrony --no-pager
chronyc sources -v
chronyc activity
```

2. Есть ли исходящий UDP/123 (NAT VM):

```bash
# [VM]
timeout 5 chronyc -n sources | grep -c '^\^\*' || true
```

## Устранение

- `sudo systemctl restart chrony`.
- В офлайн-режиме задайте доступный NTP (хост-машина может раздавать время: `chronyd`/`w32tm`).

## Связанные алерты

- [HostClockSkew](HostClockSkew.md)
- [InternetEgressDown](InternetEgressDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
