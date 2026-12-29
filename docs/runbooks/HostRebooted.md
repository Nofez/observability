# HostRebooted

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | uptime VM меньше 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VM недавно загрузилась — плановая перезагрузка, сбой питания хоста или kernel panic.

## Влияние

- Короткий провал в метриках/логах; при внезапной перезагрузке — возможна потеря незаписанных данных.

## Диагностика

1. Причина и состояние стека:

```bash
# [VM]
last -x reboot | head -n 3
journalctl -b -1 -n 50 --no-pager   # хвост предыдущей загрузки
make status && make verify
```

## Устранение

- Стек поднимается сам (`restart: unless-stopped`, Docker `live-restore`). Если нет — `make up`.
- Неожиданная перезагрузка — проверьте хвост журнала прошлой загрузки на kernel panic / OOM.

## Связанные алерты

- [HostExporterDown](HostExporterDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
