# ProbeSlow

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | средняя длительность HTTPS-пробы > 1 с за 5 минут, 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Edge отвечает медленно: upstream долго обрабатывает запрос или nginx ограничивает скорость.

## Влияние

- Медленные UI/API.

## Диагностика

1. Logs Explorer: `{service="nginx"}` — поля `request_time`, `upstream_response_time` для `http_host` из метки `instance`.

2. Нагрузка VM:

```bash
# [VM]
uptime
docker stats --no-stream
```

## Устранение

- Медленный upstream — смотрите соответствующий сервис; для demo-app — [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md).

## Связанные алерты

- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)
- [HostHighLoad](HostHighLoad.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
