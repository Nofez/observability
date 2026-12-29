# VMAgentSeriesLimitDropping

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | рост `vmagent_hourly_series_limit_rows_dropped_total` или `vmagent_daily_series_limit_rows_dropped_total` за 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Исчерпан глобальный лимит уникальных рядов vmagent за час (`VMAGENT_MAX_HOURLY_SERIES`, 200000) или за сутки (`VMAGENT_MAX_DAILY_SERIES`, 500000). Лимит общий для всех целей: vmagent отбрасывает новые ряды **любого** источника, пока окно не сменится.

## Влияние

- Новые ряды всех целей (новый контейнер, новая метка) не попадают в VictoriaMetrics — графики и алерты по ним молчат.
- Существующие ряды продолжают записываться.

## Диагностика

1. Какой лимит: в Grafana Explore `vmagent_hourly_series_limit_current_series / vmagent_hourly_series_limit_max_series` и то же для `daily`.

2. Источник роста: VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`) — сравните «сегодня» и «вчера»; цели с наибольшим числом рядов — запрос `topk(5, scrape_series_current)`.

3. Совпало с деплоем? Аннотации Deployments на дашбордах (`make annotate`).

## Устранение

- Уберите источник кардинальности (relabel в `configs/vmagent/vmagent.yml`, исправление метрик в коде), `make reload`.
- Если рост легитимен — увеличьте `vmagent_max_hourly_series` / `vmagent_max_daily_series` в terraform.tfvars, затем `make apply && make up` (память лимитера — около 2 байт на ряд).

## Связанные алерты

- [VMAgentSeriesLimitNearlyReached](VMAgentSeriesLimitNearlyReached.md)
- [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
