# HostSystemdUnitFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_systemd_unit_state{state="failed"} == 1` 5 минут (юниты из `--collector.systemd.unit-include`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Отслеживаемый systemd-юнит (docker, containerd, ssh, chrony, fail2ban, ufw, journald, obs-backup) в состоянии failed.

## Влияние

- Зависит от юнита: `obs-backup.service` — бэкап/проверка не прошли; `docker.service` — весь стек; `fail2ban` — нет защиты SSH.

## Диагностика

1. Причина:

```bash
# [VM]
systemctl status <имя> --no-pager
journalctl -u <имя> -n 100 --no-pager
```

2. Логи юнита есть и в VictoriaLogs: Logs Explorer → панель journald или запрос `{job="systemd-journal", unit="<имя>"}`.

## Устранение

- Устраните причину из логов и `sudo systemctl restart <имя>`.
- Для `obs-backup.service` — см. [BackupFailed](BackupFailed.md) и [BackupVerifyFailed](BackupVerifyFailed.md); статус сбросится при следующем успешном запуске (`sudo systemctl reset-failed obs-backup.service`).

## Связанные алерты

- [BackupFailed](BackupFailed.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
