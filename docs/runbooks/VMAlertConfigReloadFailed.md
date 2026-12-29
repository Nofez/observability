# VMAlertConfigReloadFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `vmalert_config_last_reload_successful != 1` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

После `make reload` vmalert (или vmalert-logs) не смог загрузить новые правила и продолжает работать со старыми.

## Влияние

- Изменения правил не применены — может молчать новый алерт или гореть удалённый.

## Диагностика

1. Ошибка загрузки:

```bash
# [VM]
docker compose logs --tail=50 vmalert vmalert-logs | grep -i -E 'error|cannot'
```

## Устранение

- `make lint` (vmalert -dryRun) и `make test` (unit-тесты правил) — исправить, затем `make sync && make reload`.

## Связанные алерты

- [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
