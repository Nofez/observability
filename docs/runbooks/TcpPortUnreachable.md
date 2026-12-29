# TcpPortUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | TCP-проба `blackbox-tcp` не проходит 2 минуты (цели — `configs/vmagent/targets/blackbox-tcp.yml`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Не устанавливается TCP-соединение с сервисом (например, PostgreSQL 5432 или SSH VM).

## Влияние

- Сервис по этому порту недоступен для клиентов в сети стенда.

## Диагностика

1. Сервис и порт:

```bash
# [VM]
docker compose ps
sudo ufw status
ss -ltn
```

## Устранение

- Поднимите сервис; проверьте, что цель в targets-файле актуальна (файл перечитывается каждые 30 с).

## Связанные алерты

- [IcmpUnreachable](IcmpUnreachable.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
