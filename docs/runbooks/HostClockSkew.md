# HostClockSkew

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | \|смещение NTP\| > 50 мс и не уменьшается, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Часы VM расходятся с NTP. Частая причина — пауза/снапшот/сон хоста: после пробуждения время в VM отстаёт.

## Влияние

- Неверные метки времени метрик и логов, ложные `absent`/`rate`, ошибки TLS «certificate not yet valid».

## Диагностика

1. Состояние chrony:

```bash
# [VM]
chronyc tracking
chronyc sources -v
timedatectl
```

## Устранение

- Принудительная синхронизация: `sudo chronyc makestep` (bootstrap уже разрешает шаг без ограничений: `makestep 1.0 -1`).
- Нет интернета — укажите локальный NTP-сервер хоста (переменная `NTP_SERVERS` для `vm-bootstrap.sh`).
- Включите синхронизацию времени гостя в гипервизоре (VirtualBox Guest Additions).

## Связанные алерты

- [HostClockNotSynchronising](HostClockNotSynchronising.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
