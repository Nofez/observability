# HostHighCpuUsage

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `instance:node_cpu_utilisation:ratio > 0.85` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Средняя загрузка всех vCPU VM выше 85% пять минут подряд.

## Влияние

- Растут задержки demo-app, scrape и вычисления правил; возможен CPU-троттлинг контейнеров.
- При длительной перегрузке — пропуски scrape и ложные алерты по таймаутам.

## Диагностика

1. Кто потребляет CPU — процессы и контейнеры:

```bash
# [VM]
top -b -o %CPU -n 1 | head -n 20
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}'
```

2. Дашборд Lab Overview → панели «CPU by mode» (высокий `iowait` — проблема диска, а не CPU) и «Container CPU (cores) by service».

3. Не идёт ли chaos-тест:

```bash
# [VM]
pgrep -af 'while :; do :; done' || echo 'chaos cpu не запущен'
```

## Устранение

- Chaos-сценарий `make chaos-cpu` снимает нагрузку сам по окончании (или Ctrl+C).
- Снизьте фоновую нагрузку: `traffic_rps` в terraform.tfvars → `make apply && make up`.
- Добавьте vCPU виртуальной машине (VirtualBox: Settings → System → Processor).
- Если один контейнер упирается в `cpus` — смотрите [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md).

## Связанные алерты

- [HostHighLoad](HostHighLoad.md)
- [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
