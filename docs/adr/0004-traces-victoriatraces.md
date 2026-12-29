# ADR-0004. Трейсы: OpenTelemetry → Alloy → VictoriaTraces

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Метрики показывают «что сломалось», логи — «что произошло в процессе», но для ответа «где именно ушло
время в запросе» нужны трейсы. Требования: OpenTelemetry (вендор-нейтральный SDK), без лишних агентов,
малый расход ресурсов, переходы «лог ↔ трейс» в Grafana.

## Решение

* **Инструментирование:** OpenTelemetry Python SDK в demo-app — автоинструментирование FastAPI
  (серверные спаны) и ручные клиентские спаны PostgreSQL с атрибутами семантических соглашений;
  `trace_id`/`span_id` пишутся в каждую JSON-строку лога, `X-Trace-ID` — в ответ. Настройки — стандартные
  `OTEL_*` переменные (endpoint, sampler `parentbased_traceidratio`, атрибуты ресурса).
* **Сбор:** Grafana Alloy принимает OTLP (gRPC 4317 / HTTP 4318, только из сети `app`), защищён
  `memory_limiter`, батчит и отправляет OTLP/HTTP в хранилище.
* **Хранение:** **VictoriaTraces** v0.13 — тот же движок, что VictoriaLogs; Jaeger Query API для Grafana
  (источник типа `jaeger`), service graph (`-servicegraph.enableTask`), healthcheck флагом `-healthcheck`.
* **Корреляция:** derived field `trace_id` в источнике VictoriaLogs (лог → трейс) и `tracesToLogsV2` в
  источнике VictoriaTraces (спан → логи, запрос `trace_id:="${__trace.traceId}"`, Grafana ≥ 12.2).

## Последствия

* (+) Один стек Victoria* для трёх сигналов, одинаковые эксплуатационные приёмы (retention, потолок диска, distroless).
* (+) Приложение не зависит от бэкенда: смена хранилища — правка одного экспортёра в Alloy.
* (−) **Upstream помечает VictoriaTraces как «under active development, not ready for production»**:
  флаги и API могут меняться между версиями `v0.x`. Для стенда приемлемо; перед production — переоценить.
* (−) nginx не создаёт спанов (корень трейса — приложение); связка с edge — через `request_id`.
* (−) Exemplars (переход «точка графика → трейс») не используются.

## Альтернативы

* **Grafana Tempo** — зрелый, TraceQL, metrics-generator (span metrics и service graph в VictoriaMetrics);
  тяжелее в настройке и по памяти. Запасной вариант: заменить экспортёр в Alloy и источник в Grafana.
* **Jaeger v2** (на базе OTel Collector) — зрелый UI, хранение Badger/Elasticsearch; отдельный стек.
* Прямой экспорт из SDK в хранилище без Alloy — меньше звеньев, но нет буфера, батчинга и места для
  tail sampling.
