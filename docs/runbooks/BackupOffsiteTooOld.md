# BackupOffsiteTooOld

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `time() - obs_backup_offsite_newest_backup_timestamp_seconds > 50 * 3600` 1 час (отметку ставит `scripts/backup-offsite.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Самому свежему бэкапу, проверенному на хосте, больше 50 часов. Это RPO на случай потери VM целиком: бэкапы на диске VM и в её MinIO погибнут вместе с ней. Метрика появляется после первого `make backup-offsite`; до этого алерт молчит, а `make verify` и `make doctor` предупреждают.

## Влияние

- При потере диска VM потеряется больше двух суток данных: метрики, база demo, Grafana, silences.

## Диагностика

1. На хосте — расписание и последний запуск:

```bash
# [HOST]
systemctl --user list-timers obs-backup-offsite.timer --no-pager
journalctl --user -u obs-backup-offsite -n 30 --no-pager
# macOS: tail -n 30 ~/Library/Logs/obs-lab-backup-offsite.log
```

2. Запуск вручную — видно, на каком из четырёх шагов падает:

```bash
# [HOST]
make backup-offsite
```

3. На VM — создаются ли сами бэкапы:

```bash
# [VM]
systemctl list-timers obs-backup.timer --no-pager
ls -1d /var/backups/obs-lab/20*Z | tail -n 3
```

## Устранение

- Расписания нет — `make backup-offsite-schedule` (systemd --user, launchd или строка для cron).
- Хост был выключен — Persistent=true (systemd) и launchd догонят пропуск при включении; или `make backup-offsite` вручную.
- SSH просит passphrase (в расписании BatchMode) — ключ без passphrase или ssh-agent/Keychain.
- SHA256 на хосте не сходится — отметка намеренно не ставится: удалите битую копию в `backups/vm/` и повторите.
- Бэкапы на VM не создаются — [BackupTooOld](BackupTooOld.md), [BackupFailed](BackupFailed.md).

## Связанные алерты

- [BackupTooOld](BackupTooOld.md)
- [BackupFailed](BackupFailed.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
