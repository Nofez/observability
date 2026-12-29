# DetectionScenarioMissed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | `obs_detection_detected == 0` у последнего прогона сценария (метки `scenario`, `alert`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Chaos-сценарий внёс сбой, но ожидаемый алерт так и не дошёл до firing за время прогона. Это самый важный сигнал о мониторинге: режим отказа, который считался закрытым, сейчас **не обнаруживается**.

## Влияние

- Реальный сбой этого типа пройдёт незамеченным.

## Диагностика

1. Журнал замеров — на каком этапе всё остановилось (нет сигнала / нет pending / нет firing):

```bash
# [VM]
./scripts/chaos-test.sh report
make detection-report
```

2. Нет сигнала — метрика не собирается: `make verify` (раздел Scrape targets), `up{job="<job>"}` в Grafana Explore.

3. Сигнал есть, алерта нет — правило не загружено или с ошибкой: `https://vm.<LAB_DOMAIN>/vmalert/groups`, `make lint`, `make test`.

4. Сценарий короче модели: сравните длительность прогона с `./scripts/detection-model.sh --alert <alert>`.

## Устранение

- Почините цепочку на найденном этапе, затем `./scripts/chaos-test.sh <scenario>` — алерт погаснет после успешного прогона.
- Если правило сознательно изменено — обновите сценарий и бюджет в `tests/e2e/scenarios.txt`.

## Связанные алерты

- [DetectionLatencyBudgetExceeded](DetectionLatencyBudgetExceeded.md)
- [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md)
- [VMAgentScrapeErrors](VMAgentScrapeErrors.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
