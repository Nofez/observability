# SSHLoginFromPublicAddress

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | успешный вход SSH (`Accepted`) с IPv4 вне 10/8, 172.16/12, 192.168/16, 127/8 и 100.64/10 (CGNAT, Tailscale) за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: кто-то вошёл по SSH с публичного адреса. Стенд живёт в host-only сети, `make` с хоста ходит из частной сети — такой вход либо сознательный проброс порта, либо скомпрометированный ключ.

## Влияние

- Если вход не ваш — у злоумышленника shell на VM с правами пользователя из `sshusers` (и docker-группой — это root на VM).

## Диагностика

1. Кто и откуда вошёл:

```bash
# [VM]
journalctl -u ssh --since '-1h' --no-pager | grep Accepted
last -i | head -n 10
who
```

2. Logs Explorer: `{unit="ssh.service"} "Accepted" | extract "from <ip> port " | stats by (ip) count()`.

3. Какие ключи разрешены:

```bash
# [VM]
cat ~/.ssh/authorized_keys
sudo grep -E '^(AllowGroups|PasswordAuthentication|PermitRootLogin)' /etc/ssh/sshd_config.d/*.conf
```

## Устранение

- Вход ваш (VPN без CGNAT, проброс порта на роутере) — добавьте свою сеть в исключения выражения алерта или закройте проброс.
- Вход не ваш — немедленно: `sudo fail2ban-client set sshd banip <ip>`, удалите чужой ключ из `authorized_keys`, смените свой ключ, проверьте `docker ps` и crontab на посторонние задачи; надёжнее — пересоздать VM из бэкапа.
- IPv6-входы выражение не проверяет (сеть стенда — IPv4); если VM получила публичный IPv6 — закройте SSH для него в ufw.

## Связанные алерты

- [SSHBruteForceDetected](SSHBruteForceDetected.md)
- [SudoAuthFailure](SudoAuthFailure.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
