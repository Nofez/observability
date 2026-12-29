# PostgresExporterDown

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `up{job="postgres"} == 0` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не может забрать метрики postgres_exporter. Сам PostgreSQL при этом может работать.

## Влияние

- Нет метрик БД — алерты `Postgres*` не вычисляются.

## Диагностика

1. Контейнер и подключение экспортера:

```bash
# [VM]
docker compose ps postgres-exporter
docker compose logs --tail=100 postgres-exporter
```

## Устранение

- Ошибка аутентификации — пароль роли `postgres_exporter` создаётся при инициализации тома pg_data (`app/initdb/10-roles.sh`); при пересозданном секрете и старом томе синхронизируйте пароль: `make psql` → `ALTER ROLE postgres_exporter PASSWORD '<значение .generated/secrets/pg_exporter_password>';`.
- Контейнер остановлен — `docker compose up -d postgres-exporter`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
