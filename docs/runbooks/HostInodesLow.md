# HostInodesLow

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | свободных inodes < 10% 5 минут (кроме tmpfs/overlay/squashfs и read-only ФС) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На файловой системе кончаются inodes: место есть, но новые файлы скоро перестанут создаваться (`No space left on device` при свободных гигабайтах). Обычная причина — миллионы мелких файлов: логи, кеши, слои образов, временные файлы.

## Влияние

- При нуле inodes падают записи в БД, логи, бэкапы и `docker pull` — так же, как при полном диске.
- [HostDiskSpaceLow](HostDiskSpaceLow.md) этого не видит: он смотрит на байты, а не на число файлов.

## Диагностика

1. Сколько inodes занято и где:

```bash
# [VM]
df -i
sudo du --inodes -x -d 3 / 2>/dev/null | sort -n | tail -n 15
```

2. Кандидаты — каталоги Docker и журналы:

```bash
# [VM]
sudo du --inodes -s /var/lib/docker/* 2>/dev/null | sort -n | tail
journalctl --disk-usage
```

## Устранение

- Неиспользуемые образы, слои и build-кеш: `docker system prune` (тома не трогает; посмотрите список перед подтверждением).
- Каталог с мелкими файлами приложения — найдите источник (обычно кеш или временные файлы) и почистите; в стенде таких по замыслу нет.
- Inodes ext4 задаются при создании ФС: если проблема постоянная — диск больше или пересоздание ФС с `-i`.

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
