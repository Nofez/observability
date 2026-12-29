# PostgresDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `pg_up == 0` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

postgres_exporter не может подключиться к базе `demo`: PostgreSQL остановлен, перегружен или отклоняет подключения.

## Влияние

- demo-app отвечает 503 на все запросы к БД; симптомные алерты приложения подавлены inhibit-правилом.

## Диагностика

1. Состояние и логи:

```bash
# [VM]
docker compose ps postgres
docker compose logs --tail=100 postgres
docker compose exec postgres pg_isready -U postgres -d demo
```

## Устранение

- Контейнер остановлен/упал — `docker compose up -d postgres`; при `PANIC`/повреждении — восстановление из бэкапа: `make restore BACKUP=<ts> ARGS="--only pg"`.
- Исчерпаны подключения — [PostgresTooManyConnections](PostgresTooManyConnections.md).
- Нет места на диске — [HostDiskSpaceLow](HostDiskSpaceLow.md).

## Связанные алерты

- [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md)
- [PostgresTooManyConnections](PostgresTooManyConnections.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
