# HostRootFilesystemReadOnly

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_filesystem_readonly{mountpoint="/"} == 1` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ядро перемонтировало корневую ФС только для чтения — так ext4 реагирует на ошибки ввода-вывода или повреждение (`errors=remount-ro`). Контейнеры и PostgreSQL перестают писать, хотя процессы живы.

## Влияние

- Записи в БД, логи, TSDB VictoriaMetrics и бэкапы падают с ошибками записи — тихо деградирует всё сразу.
- Частая причина в лаборатории — хост-диск переполнился и гипервизор приостановил запись VM.

## Диагностика

1. Причина в журнале ядра:

```bash
# [VM]
dmesg | grep -iE 'remount|I/O error|EXT4-fs error' | tail -n 20
journalctl -k -p err -b --no-pager | tail -n 20
```

2. Подтверждение и состояние диска:

```bash
# [VM]
findmnt -no OPTIONS /
sudo smartctl -H /dev/sda 2>/dev/null || echo 'SMART недоступен (виртуальный диск)'
```

3. На хосте: свободное место под образ диска VM (VirtualBox ставит VM на паузу и ломает запись при нехватке).

## Устранение

- Освободите место на хосте, если гипервизор упёрся в него.
- Перезагрузка VM с проверкой ФС: однократно добавьте параметр ядра `fsck.mode=force` (systemd-fsck) в меню GRUB.
- Повторяется — диск умирает: восстановление на новый диск из бэкапа вне VM (`make backup-offsite`, docs/adr/0012).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [BackupOffsiteTooOld](BackupOffsiteTooOld.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
