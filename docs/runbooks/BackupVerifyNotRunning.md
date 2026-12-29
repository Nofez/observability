# BackupVerifyNotRunning

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_last_success_timestamp_seconds - obs_backup_verify_last_run_timestamp_seconds > 26 ч` 10 минут |
| **Граница обнаружения** | 12m15s (`./scripts/detection-model.sh --alert BackupVerifyNotRunning`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Бэкапы создаются (их отметка свежая), а проверка восстановлением за ними не идёт: `obs_backup_verify_last_run_timestamp_seconds` отстаёт больше чем на сутки с запасом. Обычно `scripts/backup-verify.sh` запускается как `ExecStartPost` у `obs-backup.service`, то есть сразу после бэкапа.

Это **другой режим отказа**, чем [BackupVerifyFailed](BackupVerifyFailed.md). Тот срабатывает, когда проверка запустилась и не прошла (`obs_backup_verify_last_status 0`). Здесь она не запускается вовсе — а статусная метрика при этом застывает в последнем хорошем значении, потому что коллектор textfile отдаёт `.prom`-файл независимо от его возраста. Поэтому правило сравнивает не возраст отметки, а её отставание от бэкапа: отметка `last_run` растёт при любом исходе проверки, так что пересечения между двумя алертами нет.

## Влияние

Бэкапы есть, но никто не подтверждал, что из них можно восстановиться. Непроверенный бэкап — гипотеза: расхождение накапливается молча и обнаружится в худший момент, при настоящем восстановлении (README 8.5).

## Диагностика

1. Отрабатывает ли `ExecStartPost`:

```bash
# [VM]
systemctl cat obs-backup.service | grep -A2 ExecStartPost
journalctl -u obs-backup.service -n 200 --no-pager | grep -i -E 'verify|ExecStartPost'
```

2. Обе отметки рядом — видно, какая отстаёт:

```bash
# [VM]
grep -h -E 'obs_backup_(last_success|verify_last_run)_timestamp_seconds ' \
  /var/lib/node_exporter/textfile_collector/obs_backup*.prom
date +%s
```

3. Проверка вручную — здесь же видна причина, по которой она падала молча:

```bash
# [VM]
make backup-verify
```

## Устранение

- `ExecStartPost` потерян после правки юнита — верните его: `make backup-timer-install` переустанавливает `systemd/obs-backup.service` целиком.
- Скрипт падает до записи метрик (нет места, нет доступа к каталогу textfile, нет временного PostgreSQL того же образа) — причина в выводе `make backup-verify`; смежные корни: [HostDiskSpaceLow](HostDiskSpaceLow.md), [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md).
- Проверка запускается, но падает — это уже [BackupVerifyFailed](BackupVerifyFailed.md).

## Связанные алерты

- [BackupVerifyFailed](BackupVerifyFailed.md) — запустилась и не прошла.
- [BackupFailed](BackupFailed.md), [BackupTooOld](BackupTooOld.md) — сам бэкап.
- [DeadManSwitchTimerStalled](DeadManSwitchTimerStalled.md) — та же природа: продюсер textfile-метрик перестал запускаться.

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
