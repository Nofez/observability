# ScrapeTargetSeriesLimitExceeded

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | `max_over_time(scrape_series_limit_samples_dropped[5m]) > 0` 1 минуту (метки `job`, `instance`, `service`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Target отдаёт больше уникальных рядов, чем разрешает `series_limit` (demo-app — 2000, остальные — `VMAGENT_SERIES_LIMIT_PER_TARGET`, 20000). vmagent продолжает собирать уже известные ряды, а **новые ряды этого target отбрасывает** до суточного сброса лимитера. Так лимит превращает «взрыв кардинальности» в контролируемую потерю части рядов одного источника вместо деградации всей VictoriaMetrics.

## Влияние

- Новые метрики/значения меток этого target не сохраняются: графики по ним пустые, алерты по ним молчат.
- Остальные цели и уже существующие ряды target не затронуты.

## Диагностика

1. VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`), фильтр `{job="<job>"}`: какая метрика и какая метка дают больше всего рядов.

2. Топ метрик прямо из ответа target (пример — demo-app):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS http://demo-app:8000/metrics \
  | grep -v '^#' | sed 's/[{ ].*//' | sort | uniq -c | sort -rn | head
```

3. Сколько рядов отдаёт target сейчас и какой у него лимит (Grafana Explore):

```promql
scrape_series_current{job="demo-app"}
scrape_series_limit{job="demo-app"}
```

4. Если идёт сценарий `make chaos-cardinality` — это ожидаемая реакция (метрика `app_chaos_cardinality_series`).

## Устранение

- Исправьте источник: в метках только ограниченные значения (шаблон маршрута, класс статуса), никаких id запросов, пользователей, timestamp.
- Временно отрежьте лишнюю метку: `metric_relabel_configs` (labeldrop или drop по `__name__`) в `configs/vmagent/vmagent.yml`, затем `make lint && make sync && make reload`.
- Лимитер держит уже принятые ряды до суточного сброса; после исправления сбросьте его перезапуском vmagent: `make restart SERVICE=vmagent` (дисковый буфер сохраняется).
- Поднимать `series_limit` — только осознанно, если рост рядов легитимен (больше реплик, новых маршрутов).

## Связанные алерты

- [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md)
- [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
