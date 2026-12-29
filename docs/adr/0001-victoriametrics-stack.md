# ADR-0001. Метрики на VictoriaMetrics + vmagent + vmalert

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Стенд работает на одной VM с 6–8 ГБ RAM, но должен вести себя как production: долгий retention,
дисковый буфер при недоступности хранилища, recording/alerting rules, self-monitoring.
Классический Prometheus совмещает сбор, хранение и правила в одном процессе, а долгосрочное
хранение требует Thanos/Mimir — лишние компоненты для одной VM.

## Решение

VictoriaMetrics single-node (TSDB, VMUI, прокси UI vmalert), отдельный **vmagent** (service discovery,
relabeling, дисковый буфер remote write) и отдельный **vmalert** (правила, состояние алертов в TSDB).
Все компоненты одной версии (`make lint` проверяет единый тег). Независимый «сторож» vmagent —
встроенный scraper VictoriaMetrics (`configs/victoriametrics/scrape.yml`).

## Последствия

* (+) Мало RAM/диска на сэмпл, простой single-binary, PromQL-совместимый MetricsQL, Grafana видит VM как Prometheus.
* (+) Сбор, хранение и правила падают независимо — и каждый отказ виден отдельным алертом.
* (−) MetricsQL отличается от PromQL в деталях (`rate` без экстраполяции, обработка первых сэмплов) — тесты правил
  выполняются тем же движком (`vmalert-tool`), а не `promtool`.
* (−) Нет exemplars в связке с трейсами: корреляция метрик и трейсов идёт через дашборды и логи (ADR-0004).

## Альтернативы

* Prometheus + Thanos/Mimir — больше компонентов и памяти; оправдано в многоузловом кластере.
* Prometheus single — нет буфера при сбое хранилища, правила и сбор в одном процессе.
