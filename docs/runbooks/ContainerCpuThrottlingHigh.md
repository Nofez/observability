# ContainerCpuThrottlingHigh

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | доля периодов CFS с троттлингом > 50% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Контейнер упирается в квоту `cpus` из docker-compose.yml: ядро приостанавливает его процессы до следующего периода.

## Влияние

- Рост задержек сервиса при нормальной средней загрузке CPU хоста.

## Диагностика

1. Lab Overview → «Container CPU (cores) by service»: потребление сервиса упирается в значение `cpus`.

2. Текущая квота:

```bash
# [VM]
docker inspect --format '{{.Name}} NanoCpus={{.HostConfig.NanoCpus}}' $(docker compose ps -q)
```

## Устранение

- Поднимите `cpus` сервиса в docker-compose.yml → `make sync && make up`.
- Для demo-app — снизьте `traffic_rps` или остановите `make chaos-cpu`.

## Связанные алерты

- [HostHighCpuUsage](HostHighCpuUsage.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
