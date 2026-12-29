# DnsProbeFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | DNS-проба встроенного DNS Docker (127.0.0.11) не проходит 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внутренний DNS Docker не резолвит имена сервисов стека (`victoriametrics` и др.).

## Влияние

- Сервисы перестают находить друг друга: scrape, remote write, проксирование nginx — всё по именам.

## Диагностика

1. Резолвинг из контейнера:

```bash
# [VM]
docker compose exec blackbox-exporter nslookup victoriametrics 127.0.0.11
docker network inspect obs_monitoring --format '{{len .Containers}} контейнеров'
```

## Устранение

- `sudo systemctl restart docker` — встроенный DNS работает внутри dockerd.
- Проверьте, что сети стенда существуют (их создаёт Terraform): `docker network ls | grep obs_`.

## Связанные алерты

- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
