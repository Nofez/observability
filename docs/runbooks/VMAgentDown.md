# VMAgentDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up{job="vmagent-watchdog"} == 0` 2 минуты (независимый scraper VictoriaMetrics) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не отвечает. Его собственные метрики в этот момент не собираются вообще, поэтому сторожем служит встроенный scraper VictoriaMetrics (`configs/victoriametrics/scrape.yml`).

## Влияние

- Сбор ВСЕХ метрик остановлен: дашборды застывают, алерты по метрикам перестают обновляться (кроме этого и Watchdog).

## Диагностика

1. Контейнер и логи:

```bash
# [VM]
docker compose ps vmagent
docker compose logs --tail=100 vmagent
```

## Устранение

- Ошибка в `configs/vmagent/vmagent.yml` после правки — `make lint`, исправить, `make sync && docker compose up -d vmagent`.
- OOM — увеличьте `mem_limit` vmagent. После старта vmagent досылает буфер с диска (`-remoteWrite.tmpDataPath`).

## Связанные алерты

- [MonitoringComponentDown](MonitoringComponentDown.md)
- [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
