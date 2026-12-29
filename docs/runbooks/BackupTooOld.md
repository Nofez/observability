# BackupTooOld

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | последний успешный бэкап старше 26 часов |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ежедневный таймер `obs-backup.timer` не отработал или бэкапы падают больше суток.

## Влияние

- Растёт окно потери данных (RPO).

## Диагностика

1. Таймер установлен и активен?

```bash
# [VM]
systemctl list-timers obs-backup.timer --no-pager
systemctl status obs-backup.timer --no-pager
```

## Устранение

- Таймер не установлен — `make backup-timer-install`.
- VM была выключена в 03:30 — `Persistent=true` догонит пропуск при загрузке; или выполните `make backup` вручную.
- Бэкапы падают — [BackupFailed](BackupFailed.md).

## Связанные алерты

- [BackupFailed](BackupFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
