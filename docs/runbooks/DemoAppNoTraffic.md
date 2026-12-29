# DemoAppNoTraffic

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | `job:http_requests:rate5m == 0` 10 минут (info) |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

demo-app не получает запросов — скорее всего остановлен генератор трафика `traffic-gen`.

## Влияние

- Дашборды RED/SLO пустеют, алерты по ошибкам и задержкам не вычисляются (нет событий).

## Диагностика

1. Генератор трафика:

```bash
# [VM]
docker compose ps traffic-gen
docker compose logs --tail=20 traffic-gen
```

## Устранение

- `docker compose up -d traffic-gen` (или `make up`).
- `traffic_rps = 0` не поддерживается — минимум 1 запрос/с.

## Связанные алерты

- [DemoAppDown](DemoAppDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
