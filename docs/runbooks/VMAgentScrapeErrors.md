# VMAgentScrapeErrors

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | ошибки scrape у vmagent 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Часть целей отвечает с ошибками (таймаут, connection refused, неверный формат).

## Влияние

- Пропуски метрик конкретных целей; если цель недоступна совсем — сработает свой `*Down`-алерт.

## Диагностика

1. VMUI (`https://vm.<LAB_DOMAIN>/vmui/`) → запрос `up == 0` и `scrape_duration_seconds > 5`.

2. Страница целей vmagent (нужен enable_debug_ports = true):

```bash
# [HOST]
make tunnel   # затем http://localhost:8429/targets
```

## Устранение

- Устраните причину у цели; лишнюю цель уберите из `configs/vmagent/vmagent.yml` и `make reload`.

## Связанные алерты

- [ExporterDown](ExporterDown.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
