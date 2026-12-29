# AlertCoverageBelowThreshold

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | `obs_alert_coverage_ratio{level="unit"} < obs_alert_coverage_min_ratio` (textfile, пишет `make up`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На стенд выкатили правила, у которых доля покрытых unit-тестами алертов ниже порога-храповика `tests/alert-coverage.min`. В CI такой MR не прошёл бы `make lint` (проверка `coverage`) — значит, правила попали на VM в обход проверок.

## Влияние

- Новые или изменённые правила не проверены: неизвестно, сработают ли они при сбое.

## Диагностика

1. Какие алерты не покрыты:

```bash
# [VM]
./scripts/alert-coverage.sh
make coverage
```

2. Кто и как выкатил: аннотации Deployments на дашбордах, `git log -- configs/vmalert/`.

## Устранение

- Допишите тесты в `tests/vmalert/*.test.yml` (`make test`), затем `make sync && make up`.
- Порог не опускайте ради зелёного CI: храповик существует, чтобы покрытие не откатывалось незаметно.

## Связанные алерты

- [DetectionScenarioMissed](DetectionScenarioMissed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
