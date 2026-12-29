# ScrapeTargetSeriesNearLimit

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | `scrape_series_current / scrape_series_limit > 0.8` 15 минут, если ряды ещё не отбрасываются |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Target использует больше 80% своего лимита уникальных рядов за сутки. Предупреждение заранее: когда лимит кончится, новые ряды target перестанут сохраняться ([ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)).

## Влияние

- Пока нет: данные сохраняются полностью.

## Диагностика

1. Динамика `scrape_series_current{job="<job>"}` за сутки в Grafana Explore: плавный рост (новые маршруты, реплики) или скачок (метка с уникальными значениями).

2. VMUI → Cardinality explorer с фильтром по job — какая метрика растёт.

## Устранение

- Скачок — найдите и уберите метку с уникальными значениями (см. ScrapeTargetSeriesLimitExceeded).
- Легитимный рост — увеличьте `series_limit` у job в `configs/vmagent/vmagent.yml` (или `vmagent_series_limit_per_target` в terraform.tfvars) и `make reload` / `make apply && make up`.

## Связанные алерты

- [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
