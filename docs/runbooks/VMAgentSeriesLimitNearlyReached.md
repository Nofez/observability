# VMAgentSeriesLimitNearlyReached

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | занято больше 80% часового или суточного лимита уникальных рядов vmagent 15 минут (метка `window`: `1h` или `24h`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Число уникальных рядов, прошедших через vmagent за окно, приближается к лимиту. Через какое-то время vmagent начнёт отбрасывать новые ряды всех целей ([VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)).

## Влияние

- Пока нет — это ранний сигнал.

## Диагностика

1. График `vmagent_hourly_series_limit_current_series` (или `daily`) за неделю: тренд или скачок.

2. VMUI → Cardinality explorer: какие метрики добавились.

## Устранение

- Скачок — найдите и уберите источник (см. VMAgentSeriesLimitDropping).
- Плавный рост стенда — поднимите лимиты в terraform.tfvars (`vmagent_max_hourly_series`, `vmagent_max_daily_series`) и `make apply && make up`.

## Связанные алерты

- [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)
- [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
