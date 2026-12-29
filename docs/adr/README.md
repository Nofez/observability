# Architecture Decision Records

Короткие записи «почему так, а не иначе» (формат Майкла Найгарда): контекст → решение →
последствия → рассмотренные альтернативы. ADR не переписывают задним числом: если решение
меняется, добавляют новый ADR со статусом «Заменяет ADR-XXXX», а старому ставят «Заменён».

| ADR | Решение | Статус |
|-----|---------|--------|
| [0001](0001-victoriametrics-stack.md) | Метрики на VictoriaMetrics + vmagent + vmalert вместо Prometheus | Принят (v1.0) |
| [0002](0002-terraform-foundation-compose-runtime.md) | Terraform — фундамент (PKI, секреты, сети, тома), Docker Compose — контейнеры | Принят (v1.0) |
| [0003](0003-logs-victorialogs-alloy.md) | Логи: VictoriaLogs + Grafana Alloy, нормализация уровней, корреляция по request_id | Принят (v1.0) |
| [0004](0004-traces-victoriatraces.md) | Трейсы: OpenTelemetry SDK → Alloy (OTLP) → VictoriaTraces | Принят (v1.1) |
| [0005](0005-backup-scope-and-verification.md) | Что бэкапим, что нет, и проверка бэкапа восстановлением | Принят (v1.0, дополнен v1.1) |
| [0006](0006-slo-multiwindow-burn-rate.md) | SLO Items API и multi-window multi-burn-rate алерты | Принят (v1.1) |
| [0007](0007-log-based-alerting.md) | Алерты по логам — отдельный vmalert-logs на LogsQL | Принят (v1.1) |
| [0008](0008-config-testing-without-deploy.md) | Тестирование конфигурации без развёртывания | Принят (v1.1) |
| [0009](0009-runbooks-and-notification-links.md) | Runbook на каждый алерт и ссылки в уведомлениях | Принят (v1.1) |
| [0010](0010-measurable-observability.md) | Наблюдаемость как измерительный прибор: модель и замер времени обнаружения, покрытие правил, линт меток | Принят (v1.3) |
| [0011](0011-generated-docs-outside-readme.md) | Листинги файлов — в сгенерированном docs/LISTINGS.md, а не в README | Принят (v1.2) |
| [0012](0012-external-dead-mans-switch.md) | Внешний dead man's switch — таймер на VM, а не маршрут Watchdog в Alertmanager | Принят (v1.4) |

Шаблон нового ADR: скопируйте любой файл, увеличьте номер, заполните разделы, добавьте строку в эту таблицу
и выполните `./scripts/readme-sync.sh`.
