# DetectionLatencyBudgetExceeded

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | последний замер `obs_detection_latency_seconds{stage="notified"}` сценария больше `obs_detection_budget_seconds` (метки `scenario`, `alert`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Chaos-сценарий измерил время от инъекции сбоя до доставленного уведомления, и оно вышло за бюджет из `tests/e2e/scenarios.txt`. Это регрессия качества мониторинга: обещание «узнаем не позже чем через N секунд» не выполнено. Значение держится до следующего прогона сценария.

## Влияние

- Реальный сбой того же типа будет замечен позже, чем заявлено (MTTD растёт).

## Диагностика

1. Этапы последних замеров — какой этап вышел за свою ручку (строка с «!» в выводе сценария):

```bash
# [VM]
./scripts/chaos-test.sh report
make detection-report
```

2. Модель задержек для алерта — какая ручка даёт какую часть:

```bash
# [HOST] или [VM]
./scripts/detection-model.sh --alert <alert>
```

3. Что менялось недавно: `git log -p -- configs/vmagent/vmagent.yml configs/vmalert/ configs/alertmanager/ docker-compose.yml` (scrape_interval, interval группы, `for`, `group_wait`, `-rule.evalDelay`).

4. Сигнал опоздал (этап «сигнал»)? Перегруженная VM задерживает scrape: `VMAgentScrapeErrors`, загрузка CPU.

## Устранение

- Верните ручку, которая выросла, или осознанно поднимите бюджет в `tests/e2e/scenarios.txt` (и длительность сценария по умолчанию) — `make lint` (`model`) не даст бюджету стать меньше модели.
- Перемерьте: `./scripts/chaos-test.sh <scenario>` — алерт погаснет, когда новый замер уложится в бюджет.

## Связанные алерты

- [DetectionScenarioMissed](DetectionScenarioMissed.md)
- [AlertCoverageBelowThreshold](AlertCoverageBelowThreshold.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
