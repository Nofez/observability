# SudoAuthFailure

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | хоть одна строка sudo с `incorrect password attempt`, `NOT in sudoers` или `authentication failure` за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: попытка повышения привилегий не удалась — неверный пароль sudo или пользователь не в sudoers. Удачный sudo — норма (`make backup-timer-install` и др.) и алерта не вызывает.

## Влияние

- Если это не вы — кто-то с доступом к shell пытается стать root.

## Диагностика

1. Кто, откуда и что пытался выполнить:

```bash
# [VM]
journalctl -t sudo --since '-1h' --no-pager | tail -n 20
last -i | head -n 10
```

2. Logs Explorer: `{syslog_identifier="sudo"} ("incorrect password attempt" or "NOT in sudoers")`.

## Устранение

- Опечатка в пароле — алерт снимется сам через 2 минуты.
- Пользователь не ваш или вход не ваш — см. [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md): блокировка адреса, ревизия ключей, лучше — пересоздание VM.

## Связанные алерты

- [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md)
- [SSHBruteForceDetected](SSHBruteForceDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
