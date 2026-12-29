# HostDiskSpaceLow

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | свободно меньше 15% (warning, 5m) или 5% (critical, 2m) на записываемой ФС |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На разделе VM заканчивается место. Типичные потребители: тома VictoriaMetrics/VictoriaLogs/VictoriaTraces, образы Docker, логи контейнеров, бэкапы в `BACKUP_ROOT`.

## Влияние

- При свободных < 1 ГБ VictoriaMetrics переходит в read-only (`-storage.minFreeDiskSpaceBytes`) — новые метрики не пишутся.
- Отказы PostgreSQL на запись, падение контейнеров.

## Диагностика

1. Где место:

```bash
# [VM]
df -h
sudo du -xh --max-depth=1 /var/lib/docker | sort -h | tail
docker system df
du -sh /var/backups/obs-lab/* 2>/dev/null | tail
```

2. Объём томов стека:

```bash
# [VM]
for v in $(docker volume ls -q --filter name=obs_); do printf '%s ' "$v"; sudo du -sh "$(docker volume inspect -f '{{.Mountpoint}}' "$v")" | cut -f1; done
```

3. Не остался ли файл chaos-теста:

```bash
# [VM]
ls -lh /var/tmp/obs-chaos/ 2>/dev/null || echo 'нет файлов chaos'
```

## Устранение

- Удалите файлы `make chaos-disk` (скрипт удаляет их сам; после аварийного выхода — `rm -f /var/tmp/obs-chaos/fill-*.bin`).
- Почистите Docker: `docker image prune -f && docker builder prune -f` (или `make clean`).
- Сократите retention: `vm_retention`, `vl_retention`, `vl_max_disk_usage`, `vt_max_disk_usage` в terraform.tfvars → `make apply && make up`.
- Уменьшите `backup_retention_days` или вынесите бэкапы на хост: `make backup-pull`.
- Увеличьте виртуальный диск VM и расширьте ФС (`growpart` + `resize2fs`).

## Связанные алерты

- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)
- [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
