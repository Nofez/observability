# BackupFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_last_status == 0` (textfile collector) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Последний запуск `scripts/backup.sh` завершился ошибкой. Статус пишет сам скрипт в `/var/lib/node_exporter/textfile_collector/obs_backup.prom`.

## Влияние

- Нет свежей точки восстановления: при потере VM потеряются данные с момента последнего успешного бэкапа.

## Диагностика

1. Лог последнего запуска:

```bash
# [VM]
journalctl -u obs-backup.service -n 200 --no-pager
cat /var/lib/node_exporter/textfile_collector/obs_backup.prom
```

2. Повторить вручную и увидеть шаг с ошибкой:

```bash
# [VM]
make backup
```

## Устранение

- Нет места — [HostDiskSpaceLow](HostDiskSpaceLow.md).
- Ошибка vmbackup/pg_dump — проверьте, что сервисы `victoriametrics` и `postgres` healthy (`make status`).
- Не освободилась блокировка — дождитесь завершения параллельного запуска (`/tmp/obs-backup.lock`).

## Связанные алерты

- [BackupTooOld](BackupTooOld.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
