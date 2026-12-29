# SSHBruteForceDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 10 сообщений `Invalid user` / `Failed password` / `Failed publickey` от одного IP за 2 минуты (журнал `ssh.service`) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: кто-то перебирает пользователей или ключи SSH. IP источника — в метке `ip`. Метрик об этом нет вовсе — такие события видны только в логах.

## Влияние

- Риск компрометации при слабых учётных данных (на стенде вход только по ключу, `AllowGroups sshusers`).

## Диагностика

1. Logs Explorer → панель journald или запрос LogsQL: `{unit="ssh.service"} "Invalid user" | extract "from <ip> port " | stats by (ip) count()`.

2. fail2ban уже заблокировал адрес?

```bash
# [VM]
sudo fail2ban-client status sshd
journalctl -u ssh -n 30 --no-pager
```

## Устранение

- fail2ban банит после 5 попыток за 10 минут на 1 час (`scripts/vm-bootstrap.sh`); `127.0.0.1` в исключениях — поэтому учебный `make chaos-ssh` безопасен.
- Внешний источник — ограничьте SSH на уровне сети (только host-only адаптер) или правилом ufw.
- Ручная блокировка: `sudo fail2ban-client set sshd banip <ip>`.

## Связанные алерты

- [HostSystemdUnitFailed](HostSystemdUnitFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
