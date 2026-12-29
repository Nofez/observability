# SLOErrorBudgetBurnTicket

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/slo-demo-app.yml`, группа `obs-slo-alerts` (vmalert, MetricsQL) |
| **Условие** | burn rate > 3 в окнах 1d и 2h или > 1 в окнах 3d и 6h, 15 минут |
| **Дашборд** | Demo App — SLO & error budget — `https://grafana.<LAB_DOMAIN>/d/obs-demo-slo` |

## Что это значит

Медленное, но устойчивое сжигание бюджета ошибок: до конца 30-дневного окна бюджета не хватит. Не требует ночного подъёма — заведите задачу.

## Влияние

- Постоянная доля ошибок/задержек выше допустимой по SLO.

## Диагностика

1. Дашборд Demo App SLO → «Burn rate: 1h / 6h / 3d» и остаток бюджета.

2. Demo App RED → какие маршруты дают фоновые ошибки/задержки.

## Устранение

- Исправить системную причину (медленный запрос, нехватка ресурсов, частые ошибки зависимости).
- Если SLO нереалистичен для стенда — пересмотрите цель в `configs/vmalert/rules/slo-demo-app.yml` осознанно, а не порог алерта.

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
