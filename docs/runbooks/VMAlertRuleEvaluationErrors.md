# VMAlertRuleEvaluationErrors

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | ошибки вычисления правил vmalert или vmalert-logs за 5 минут, 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Правило не вычисляется: синтаксис принят при загрузке, но запрос падает (таймаут, недоступный datasource, ошибка выполнения).

## Влияние

- Алерт молчит, даже если проблема есть — опасная слепая зона.

## Диагностика

1. UI правил: `https://vm.<LAB_DOMAIN>/vmalert/groups` (метрики) — колонка Last error; для vmalert-logs — `make tunnel` → `http://localhost:8881/` (enable_debug_ports).

2. Логи:

```bash
# [VM]
docker compose logs --tail=100 vmalert vmalert-logs | grep -i error
```

## Устранение

- Datasource недоступен — поднимите VictoriaMetrics/VictoriaLogs.
- Ошибка запроса — исправьте правило, `make lint && make test`, `make sync && make reload`.

## Связанные алерты

- [VMAlertConfigReloadFailed](VMAlertConfigReloadFailed.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
