# ADR-0003. Логи: VictoriaLogs + Grafana Alloy

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Нужны логи контейнеров и journald (sshd, sudo, docker) с поиском по полям и корреляцией с метриками.
ELK/OpenSearch требуют гигабайты RAM; Loki хранит только метки, а поиск по полям JSON дорог.

## Решение

**VictoriaLogs** (single-node, Loki push API, автоматический разбор JSON в поля, LogsQL) и
**Grafana Alloy** как агент: Docker-логи через read-only `docker-socket-proxy`, journald, нормализация
уровня в метку `detected_level` (`info`/`warn`/`error`/`fatal` — одинаково для Docker и journald).
Корреляция: `request_id` (nginx ↔ приложение), с v1.1 — `trace_id`/`span_id` (логи ↔ трейсы, ADR-0004).

## Последствия

* (+) Поиск по любому полю JSON без схемы, малый расход ресурсов, жёсткий потолок диска (`VL_MAX_DISK_USAGE`).
* (+) Alloy — один агент и для логов, и для трейсов (OTLP), конфиг проверяется `alloy validate`.
* (−) Метки потока (`service`, `unit`, `detected_level`) — кардинальность нужно держать низкой: `request_id` и `trace_id` — поля, а не метки.
* (−) Образ VictoriaLogs distroless: healthcheck только встроенным флагом `-healthcheck`.

## Альтернативы

* Loki — дешёвое хранение, но поиск по полям через парсинг при запросе.
* Elasticsearch/OpenSearch — мощно, но тяжело для VM 8 ГБ.
