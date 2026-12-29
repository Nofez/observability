# BackupVerifyFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_verify_last_status == 0` (пишет `scripts/backup-verify.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Бэкап создан, но проверка восстановлением не прошла: не сошлись SHA256, не завершён vmbackup, дамп PostgreSQL не восстанавливается во временный контейнер или повреждены архивы.

## Влияние

- Бэкап, который нельзя восстановить, равен отсутствию бэкапа — RPO фактически больше, чем кажется.

## Диагностика

1. Повторить проверку и увидеть упавший шаг:

```bash
# [VM]
make backup-verify            # последний бэкап
make backup-verify BACKUP=<timestamp>
```

2. Журнал запуска по таймеру:

```bash
# [VM]
journalctl -u obs-backup.service -n 200 --no-pager | grep -A3 -i 'FAIL'
```

## Устранение

- SHA256 не сходится — файл повреждён после записи (диск/ФС): сделайте новый бэкап `make backup` и проверьте диск.
- Нет `backup_complete.ignore` — vmbackup прерван: повторите `make backup`.
- pg_restore падает — проверьте версию образа postgres в docker-compose.yml и содержимое дампа (`pg_restore --list`).
- После исправления метрика станет 1 при следующей успешной проверке.

## Связанные алерты

- [BackupFailed](BackupFailed.md)
- [BackupTooOld](BackupTooOld.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
