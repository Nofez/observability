# VMComponentErrorLogs

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_log_messages_total{level="error"}[5m]) > 0` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Компонент VictoriaMetrics-стека (метка `job`: victoriametrics, vmagent, vmalert, vmalert-logs, victorialogs, victoriatraces) пишет ERROR в лог.

## Влияние

- Зависит от ошибки: от единичного таймаута до неработающей функции.

## Диагностика

1. Logs Explorer: сервис из метки `job`, уровень `error` (поле `msg` — текст ошибки).

2. Или напрямую:

```bash
# [VM]
docker compose logs --tail=200 <service> | grep '"level":"error"'
```

## Устранение

- По тексту ошибки; разовые ошибки при рестарте соседних сервисов ожидаемы и уйдут из окна за 5 минут.

## Связанные алерты

- [ContainerFatalLogs](ContainerFatalLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
