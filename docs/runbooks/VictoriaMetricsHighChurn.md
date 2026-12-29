# VictoriaMetricsHighChurn

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | доля новых рядов среди вставляемых строк > 10% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Постоянно создаются новые временные ряды — признак высокой кардинальности: в метку попадает уникальное значение (id запроса, путь с параметрами, timestamp).

## Влияние

- Рост RAM и диска VictoriaMetrics, медленные запросы.

## Диагностика

1. VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`): метрики и метки с наибольшим числом значений.

2. Типичные виновники: метка `route` без шаблонизации (в demo-app уже используется шаблон маршрута), cAdvisor `id`/`name` для короткоживущих контейнеров `docker compose run`.

## Устранение

- Уберите метку через `metric_relabel_configs` (labeldrop) в `configs/vmagent/vmagent.yml` и `make reload`.
- В коде приложения используйте ограниченные значения меток (шаблон маршрута, класс статуса).

## Связанные алерты

- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
