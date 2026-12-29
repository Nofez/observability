# Observability Lab — production-grade стек наблюдаемости «as Code» на локальной VM

<!-- Замените Nofez/observability-lab на свой путь: до этого бейдж CI будет показывать "repo not found". -->
[![CI](https://github.com/Nofez/observability-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/Nofez/observability-lab/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-informational.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.7-7B42BC.svg)](https://developer.hashicorp.com/terraform)
[![Ubuntu](https://img.shields.io/badge/VM-Ubuntu%20Server%2024.04%20LTS-E95420.svg)](https://ubuntu.com/server)

VictoriaMetrics · vmagent · vmalert (метрики + логи) · Alertmanager (Telegram / офлайн Mailpit) · VictoriaLogs · VictoriaTraces · OpenTelemetry · Grafana Alloy · Grafana · node_exporter · cAdvisor · blackbox_exporter · postgres_exporter · nginx (локальный TLS) · Terraform (+ terraform test) · Docker Compose · GitHub Actions / GitLab CI · SLO / error budget · runbooks

> [!IMPORTANT]
> **Статус материалов.** Весь код, конфигурации и инструкции написаны и **статически сверены чтением** (перекрёстные ссылки — раздел 13), но **автор их не запускал**: ни Terraform, ни Docker, ни скрипты, ни линтеры не выполнялись. Все примеры вывода ниже помечены как *«Ожидаемый вывод (при самостоятельном запуске пользователем)»*. Первая реальная проверка — ваш `make lint`, `make test` и `make verify`.
>
> **Версия v1.4** закрыла главную слепую зону — смерть самого стенда: внешний dead man's switch (opt-in, [ADR-0012](docs/adr/0012-external-dead-mans-switch.md), раздел 10.2) и проверенные копии бэкапов вне VM (раздел 8.6); модель времени обнаружения стала строгой — ни одного молчаливого умолчания (раздел 2.9); у всех critical-алертов есть unit-тест, а числа в прозе документации считает `readme-sync.sh`. **Версия v1.3** превратила стенд в измерительный прибор для собственной наблюдаемости: модель и замер времени обнаружения, покрытие правил тестами, реестр слепых зон и протокол первого запуска (раздел 2.9, [`docs/blind-spots.md`](docs/blind-spots.md), [`docs/first-run.md`](docs/first-run.md)). **Версия v1.2** закрыла находки внешнего ревью 1.1.0 (блокер `make lint`, бэкап `docs/`, таймзона тихих часов и др. — [`CHANGELOG.md`](CHANGELOG.md)), вынесла листинги файлов в [`docs/LISTINGS.md`](docs/LISTINGS.md) и добавила защиту от взрыва кардинальности (раздел 2.8). **Версия v1.1** (подробно — [`CHANGELOG.md`](CHANGELOG.md), решения — [`docs/adr/`](docs/adr/)) добавила трейсинг OpenTelemetry → VictoriaTraces, SLO с multi-window burn-rate алертами, алерты по логам, runbook на каждый алерт, unit-тесты правил/маршрутов/Terraform и проверки безопасности (Trivy, gitleaks). Они написаны по тем же правилам и тоже **не запускались**.

Обозначения в командах: **`[HOST]`** — выполняется на хост-машине (ноутбук/ПК), **`[VM]`** — на виртуальной машине стенда. Типовой IP VM — `192.168.56.10` (где менять — раздел 5).

## Содержание

1. [Что это и зачем](#1-что-это-и-зачем)
2. [Архитектура](#2-архитектура)
3. [Дерево репозитория](#3-дерево-репозитория)
4. [Требования](#4-требования)
5. [Переменные и секреты](#5-переменные-и-секреты)
6. [Развёртывание с нуля (пошагово)](#6-развёртывание-с-нуля-пошагово)
7. [Проверка и сценарии тестирования](#7-проверка-и-сценарии-тестирования)
8. [Бэкап, восстановление и Disaster Recovery](#8-бэкап-восстановление-и-disaster-recovery)
9. [Runbook / Troubleshooting](#9-runbook--troubleshooting)
10. [Security hardening и эволюция до production](#10-security-hardening-и-эволюция-до-production)
11. [Обновление версий и полная очистка](#11-обновление-версий-и-полная-очистка)
12. [CI/CD и локальные проверки](#12-cicd-и-локальные-проверки)
13. [Статическая самопроверка перекрёстных ссылок](#13-статическая-самопроверка-перекрёстных-ссылок)
14. [Полные листинги всех файлов проекта](#14-полные-листинги-всех-файлов-проекта)
15. [Финальный чеклист полноты](#15-финальный-чеклист-полноты)

---

## 1. Что это и зачем

Полностью локальный (без облаков, платных аккаунтов и публичных доменов) стенд наблюдаемости, который описан кодом от первой команды до бэкапа:

| Слой | Что реализовано |
|------|-----------------|
| Подготовка VM | cloud-init (NoCloud) шаблоны, `vm-bootstrap.sh`: non-root `ops`, hardening SSH, Docker Engine + Compose v2, ufw, fail2ban, chrony (`makestep` после сна/снапшотов), swap, sysctl, journald |
| IaC | Terraform: локальный Root CA + SAN-сертификат, генерация секретов, рендер `.env`/htpasswd/allowlist, внешние Docker-сети и тома на VM по `ssh://`, проверка готовности хоста, передача артефактов; local state + пример S3/MinIO backend |
| Метрики | VictoriaMetrics (retention, лимиты, healthcheck), vmagent (static/DNS/file SD, relabeling, дисковый буфер), vmalert (<!--n:record_rules-->42<!--/n--> recording rules, <!--n:alerts-->85<!--/n--> алертов в <!--n:alert_rules-->90<!--/n--> правилах), независимый watchdog-scraper |
| SLO | SLI доступности и задержки Items API, error budget на 30 дней, multi-window multi-burn-rate алерты (page/ticket по SRE Workbook), дашборд SLO, сценарий `make chaos-slo` |
| Алертинг | Alertmanager: группировка, дедупликация, `inhibit_rules`, silences и режим обслуживания (`make silence`, `make maintenance-on`), тихие часы для info, маршрутизация по severity, Telegram (HTML-шаблон, токен и chat_id из Docker secrets) + офлайн-режим с Mailpit; **runbook на каждый алерт** (`docs/runbooks/`, ссылка в уведомлении) |
| Логи | VictoriaLogs + Grafana Alloy: Docker-логи (через read-only docker-socket-proxy) и journald, JSON-парсинг, нормализация уровня, корреляция по `request_id` и `trace_id`; **алерты и метрики из логов** (второй vmalert на LogsQL: перебор SSH, всплески ошибок) |
| Трейсы | OpenTelemetry SDK в demo-app (серверные спаны FastAPI + спаны PostgreSQL) → Alloy (OTLP) → VictoriaTraces; Grafana: Jaeger-источник, переходы «лог → трейс» и «спан → логи» |
| Синтетика | blackbox_exporter: HTTPS (цепочка до локального CA, срок сертификата), 401 для Basic Auth UI, TCP, ICMP, DNS (Docker DNS и внешний), доступность Telegram API |
| Нагрузка | FastAPI + PostgreSQL демо-приложение (RED-метрики, JSON-логи, chaos-режим) + генератор трафика |
| Визуализация | Grafana provisioning: 4 источника данных, папки, 4 полных дашборда в JSON (Overview, RED, SLO, Logs) + загрузка community-дашбордов по ID, аннотации деплоев, контактная точка, пример RBAC |
| Edge | nginx: TLS от локального CA, Basic Auth, IP allowlist, rate limiting, security headers, read-only, non-root |
| Надёжность | бэкап (vmbackup, pg_dump, тома, конфиги/CA) с ротацией, systemd timer, выгрузкой на хост и MinIO; **проверка бэкапа восстановлением** во временный PostgreSQL; восстановление и DR-сценарий; chaos-тесты, `verify.sh`, `make doctor` для хоста |
| CI и тесты | `.gitlab-ci.yml` (static → config → test → security) + то же локально: `make lint`, `make test`; unit-тесты правил (vmalert-tool), маршрутов (amtool), Terraform (`terraform test` с mock-провайдером); Trivy, gitleaks, pre-commit, Renovate |

---

## 2. Архитектура

### 2.1. Поток данных

```mermaid
flowchart LR
  subgraph HOST["Хост-машина"]
    BR["Браузер<br/>(доверяет локальному CA)"]
    TF["Terraform<br/>tls / random / local / docker(ssh://)"]
    MK["make · rsync · ssh"]
  end

  subgraph VM["Ubuntu VM 192.168.56.10 — Docker Engine"]
    NG["nginx :443<br/>TLS · Basic Auth · allowlist · rate limit"]

    subgraph M["Метрики"]
      VA["vmagent<br/>SD · relabel · disk buffer"]
      VM1["VictoriaMetrics<br/>TSDB · VMUI · watchdog"]
      VAL["vmalert<br/>MetricsQL · SLO"]
    end

    subgraph AL["Алертинг"]
      AM["Alertmanager<br/>group · inhibit · silence"]
      MP["Mailpit<br/>(профиль offline)"]
    end

    subgraph L["Логи и трейсы"]
      ALY["Grafana Alloy<br/>logs · OTLP"]
      SP["docker-socket-proxy<br/>(read-only API)"]
      VL["VictoriaLogs"]
      VLA["vmalert-logs<br/>LogsQL"]
      VT["VictoriaTraces"]
    end

    subgraph EX["Экспортеры / синтетика"]
      NE["node_exporter<br/>(host net, 172.17.0.1:9100)"]
      CA["cAdvisor"]
      BB["blackbox_exporter"]
      PE["postgres_exporter"]
    end

    subgraph APP["Демо-нагрузка"]
      TG["traffic-gen"] --> DA["demo-app<br/>FastAPI /metrics"]
      DA --> PG[("PostgreSQL")]
    end

    GF["Grafana"]
  end

  TG2["Telegram Bot API"]

  BR -- "HTTPS *.lab.local" --> NG
  TF -- "CA, секреты, .env, сети, тома" --> VM
  MK -- "rsync / docker compose" --> VM
  NG --> GF & DA & AM & VM1 & VL
  VA -- "scrape" --> NE & CA & BB & PE & DA & VM1 & VAL & AM & VL & GF & ALY
  VA -- "remote_write" --> VM1
  VM1 -- "scrape vmagent (watchdog)" --> VA
  VAL -- "query / remote_write ALERTS" --> VM1
  VAL -- "alerts" --> AM
  AM -- "HTTPS через NAT" --> TG2
  AM -- "SMTP" --> MP
  SP -- "docker logs" --> ALY
  JR["journald VM<br/>(sshd, sudo, docker, chrony)"] -- "journal" --> ALY
  ALY -- "Loki push" --> VL
  DA -- "OTLP/HTTP спаны" --> ALY
  ALY -- "OTLP/HTTP" --> VT
  VLA -- "LogsQL stats" --> VL
  VLA -- "alerts" --> AM
  VLA -- "метрики из логов" --> VM1
  BB -- "HTTPS / TCP / ICMP / DNS" --> NG & PG
  GF -- "PromQL / LogsQL / Jaeger API / AM API" --> VM1 & VL & VT & AM
```

### 2.2. Сегментация Docker-сетей

Сети и тома создаёт **Terraform**, Compose подключается к ним как `external: true` (имена `obs_<сеть>`, `obs_<том>` при `STACK_PREFIX=obs`).

| Сеть | Подсеть | internal | Участники | Назначение |
|------|---------|----------|-----------|-----------|
| `obs_edge` | 172.30.10.0/24 | нет | nginx, grafana, victoriametrics, alertmanager, victorialogs, demo-app, blackbox-exporter, mailpit | всё, что проксирует nginx; у nginx здесь DNS-алиасы `*.lab.local` (для blackbox-проб) |
| `obs_monitoring` | 172.30.20.0/24 | нет | victoriametrics, vmagent, vmalert, vmalert-logs, alertmanager, victorialogs, victoriatraces, grafana, alloy, cadvisor, blackbox-exporter, mailpit, minio | внутренний контур наблюдаемости; есть исходящий NAT (Telegram) |
| `obs_app` | 172.30.30.0/24 | **да** | postgres, demo-app, postgres-exporter, traffic-gen, vmagent, blackbox-exporter, alloy | приложение и БД изолированы от интернета; PostgreSQL недоступен из edge; alloy — приём трейсов OTLP от demo-app |
| `obs_dockerapi` | 172.30.40.0/24 | **да** | docker-socket-proxy, alloy | доступ к Docker API только у Alloy и только на чтение |

```mermaid
flowchart TB
  subgraph E["obs_edge (NAT)"]
    nginx --- grafana & demoapp["demo-app"] & alertmanager & victoriametrics & victorialogs & blackbox
  end
  subgraph Mo["obs_monitoring (NAT)"]
    vmagent --- victoriametrics2["victoriametrics"] & vmalert & vmalertlogs["vmalert-logs"] & alloy & victoriatraces & cadvisor
  end
  subgraph A["obs_app (internal)"]
    postgres --- demoapp2["demo-app"] & pgexp["postgres-exporter"] & trafficgen["traffic-gen"] & alloy3["alloy (OTLP :4318)"]
  end
  subgraph D["obs_dockerapi (internal)"]
    socketproxy["docker-socket-proxy"] --- alloy2["alloy"]
  end
  host["VM host netns: node_exporter 172.17.0.1:9100<br/>(ufw: только из 172.30.0.0/16)"]
```

### 2.3. Матрица компонентов

| Компонент | Образ : тег | Роль | CPU / RAM (лимит) | Порт внутри | Сети | Домен / доступ |
|-----------|-------------|------|-------------------|-------------|------|----------------|
| nginx | `nginxinc/nginx-unprivileged:1.30.6-alpine` | edge, TLS, auth | 0.5 / 128m | 80, 443 → **опубликованы на `EDGE_BIND_IP`** | edge | `*.lab.local` |
| Grafana | `grafana/grafana:12.4.3` (+ плагин VictoriaLogs 0.34.0) | визуализация | 1.0 / 512m | 3000 | edge, monitoring | `grafana.lab.local` |
| VictoriaMetrics | `victoriametrics/victoria-metrics:v1.158.0` | TSDB, VMUI, прокси UI vmalert, watchdog-scraper | 1.0 / 1g | 8428 | edge, monitoring | `vm.lab.local` (Basic Auth) |
| vmagent | `victoriametrics/vmagent:v1.158.0` | сбор, SD, relabel, буфер | 0.5 / 256m | 8429 | monitoring, app | — |
| vmalert | `victoriametrics/vmalert:v1.158.0` | правила по метрикам (MetricsQL), SLO | 0.25 / 128m | 8880 | monitoring | `vm.lab.local/vmalert/` |
| vmalert-logs | `victoriametrics/vmalert:v1.158.0` | правила по логам (LogsQL), метрики из логов | 0.25 / 128m | 8880 | monitoring | `make tunnel` → `localhost:8881` |
| Alertmanager | `prom/alertmanager:v0.35.1` | маршрутизация уведомлений | 0.25 / 128m | 9093 | edge, monitoring | `alerts.lab.local` (Basic Auth) |
| VictoriaLogs | `victoriametrics/victoria-logs:v1.55.0` | хранилище логов | 1.0 / 1g | 9428 | edge, monitoring | `logs.lab.local` (Basic Auth) |
| VictoriaTraces | `victoriametrics/victoria-traces:v0.13.0` | хранилище трейсов, Jaeger Query API | 0.5 / 512m | 10428 | monitoring | Grafana (источник VictoriaTraces) |
| Grafana Alloy | `grafana/alloy:v1.22.0` | сбор логов, приём трейсов OTLP | 0.5 / 384m | 12345, 4317, 4318 | monitoring, dockerapi, app | — |
| docker-socket-proxy | `tecnativa/docker-socket-proxy:v0.4.1` | read-only Docker API | 0.25 / 64m | 2375 | dockerapi | — |
| node_exporter | `prom/node-exporter:v1.13.1` | метрики VM, systemd, textfile | 0.25 / 64m | 9100 на `172.17.0.1` | host network | — |
| cAdvisor | `ghcr.io/google/cadvisor:0.55.1` | метрики контейнеров | 0.5 / 256m | 8080 | monitoring | — |
| blackbox_exporter | `prom/blackbox-exporter:v0.30.0` | синтетика | 0.25 / 64m | 9115 | edge, monitoring, app | — |
| postgres_exporter | `quay.io/prometheuscommunity/postgres-exporter:v0.19.0` | метрики PostgreSQL | 0.25 / 64m | 9187 | app | — |
| PostgreSQL | `postgres:17.9-alpine` | БД демо-приложения | 1.0 / 512m | 5432 | app | — |
| demo-app | сборка `app/` (`python:3.12.11-slim-bookworm`) | RED-метрики, логи, трейсы (OpenTelemetry) | 1.0 / 256m | 8000 | edge, app | `app.lab.local` |
| traffic-gen | `curlimages/curl:8.14.1` | фоновый трафик | 0.25 / 64m | — | app | — |
| init-volumes | `alpine:3.22.2` | one-shot: владельцы томов | 0.25 / 64m | — | none | — |
| Mailpit *(offline)* | `axllent/mailpit:v1.30.0` | SMTP-приёмник + UI/API | 0.25 / 128m | 1025, 8025 | edge, monitoring | `alerts.lab.local/mailpit/` |
| MinIO *(backup-s3)* | сборка `docker/minio` из `RELEASE.2025-10-15T17-29-55Z` | S3 для бэкапов/state | 0.5 / 512m | 9000, 9001 → `127.0.0.1` VM | monitoring | SSH-туннель |
| minio-init, rclone *(backup-s3/tools)* | `rclone/rclone:1.69.1` | бакеты, загрузка бэкапов | — | — | monitoring | — |
| vmbackup / vmrestore *(tools)* | `victoriametrics/vmbackup:v1.158.0` / `vmrestore` | бэкап/восстановление TSDB | — | — | monitoring / none | — |
| toolbox / voltool *(tools)* | `curlimages/curl:8.14.1` / `alpine:3.22.2` | HTTP-проверки / операции с томами | — | — | все / none | — |

Сумма лимитов основного профиля (18 сервисов) ≈ **5.4 ГБ RAM / 9.5 vCPU** (лимиты — потолки, не резервирование; фактическое потребление в покое ≈ 2–3 ГБ RAM).

> [!NOTE]
> **MinIO в 2026 году.** MinIO Inc. прекратила публикацию Docker-образов Community Edition (`minio/minio`, `minio/mc` удалены из Docker Hub/Quay). Поэтому сервер собирается из исходников последнего CE-релиза (`docker/minio/Dockerfile`), а роль клиента выполняет `rclone`. Альтернативы для будущего: Garage, SeaweedFS, RustFS или образы Chainguard (`cgr.dev/chainguard/minio`, закрепляйте по digest).

### 2.4. Что торчит наружу

| Порт VM | Кто слушает | Доступ |
|---------|-------------|--------|
| 22/tcp | sshd (хост) | только ключи, `ufw limit`, fail2ban |
| 80/tcp, 443/tcp | nginx (Docker publish на `EDGE_BIND_IP` = IP VM) | редирект на HTTPS; UI за TLS + Basic Auth/allowlist |
| 9100/tcp | node_exporter на `172.17.0.1` (docker0) | не доступен из LAN; ufw пропускает только 172.30.0.0/16 |
| 127.0.0.1:8428, 9428, 10428, 8429, 8880, 8881, 9093, 3000, 12345 | *только при* `enable_debug_ports=true` | `make tunnel` (SSH -L) |
| 127.0.0.1:9000, 9001 | MinIO *(только при* `enable_minio=true`) | `make tunnel-minio` |

Ни VictoriaMetrics, ни VictoriaLogs, ни VictoriaTraces, ни экспортеры, ни PostgreSQL, ни Alertmanager на `0.0.0.0` не публикуются. OTLP-порты Alloy (4317/4318) доступны только из сети `obs_app`.

### 2.5. Разделение ответственности Terraform ↔ Docker Compose

| Terraform (`terraform/`, запуск на HOST) | Docker Compose (`docker-compose*.yml`, запуск на VM) |
|------------------------------------------|-------------------------------------------------------|
| локальный Root CA и SAN-сертификат (`tls`) | контейнеры, healthchecks, лимиты, профили |
| пароли/ключи (`random`), `.env`, htpasswd, allowlist (`local_sensitive_file`, 0600 на хосте) | подключение к сетям/томам как `external: true` |
| Docker-сети и тома на VM (`kreuzwerker/docker` по `ssh://`) | сборка `demo-app` и `minio` |
| проверка готовности VM и передача артефактов (`terraform_data` + provisioners) | одноразовые утилиты (профиль `tools`) |

Так у одного объекта всегда один владелец: `docker compose down -v` не удаляет данные (тома external), `terraform destroy` не трогает контейнеры (сначала `make down`).

### 2.6. Три сигнала и корреляция (метрики ↔ логи ↔ трейсы)

```mermaid
sequenceDiagram
  autonumber
  participant C as Клиент / traffic-gen
  participant N as nginx (edge)
  participant A as demo-app (OTel SDK)
  participant P as PostgreSQL
  participant Y as Alloy
  participant T as VictoriaTraces
  C->>N: GET /api/items  X-Request-ID: r-1
  N->>A: proxy_pass + X-Request-ID: r-1
  Note over A: серверный спан FastAPI, атрибут app.request_id=r-1
  A->>P: SELECT ... (клиентский спан "select_items demo")
  A-->>N: 200, X-Request-ID: r-1, X-Trace-ID: 4bf9...
  N-->>C: ответ
  Note over N,A: access-лог nginx (request_id) и JSON-лог demo-app (request_id, trace_id, span_id) -> VictoriaLogs
  A-)Y: OTLP/HTTP (batch спанов)
  Y-)T: OTLP/HTTP /insert/opentelemetry/v1/traces
```

| Сигнал | Хранилище | Источник в Grafana | Как перейти к соседнему сигналу |
|--------|-----------|--------------------|---------------------------------|
| Метрики (RED, SLO, ресурсы) | VictoriaMetrics | `VictoriaMetrics` (prometheus) | панели «Последние/медленные трейсы» на Demo App RED; ссылка Source в уведомлении открывает Explore с выражением правила |
| Логи (Docker, journald) | VictoriaLogs | `VictoriaLogs` (плагин) | поле `trace_id` в записи → кнопка **«Открыть трейс»** (derived field); `request_id` → Logs Explorer |
| Трейсы (спаны HTTP и БД) | VictoriaTraces | `VictoriaTraces` (тип jaeger) | в спане кнопка **Logs** → `trace_id:="<id>"` в VictoriaLogs (tracesToLogsV2, Grafana ≥ 12.2) |

Идентификаторы: `request_id` связывает nginx и приложение (включая клиентов без трейсинга), `trace_id` — логи и спаны одного запроса. Доля трейсов задаётся `otel_traces_sample_ratio` (по умолчанию 1 — всё; parent-based sampler уважает решение вызывающей стороны).

### 2.7. Алертинг: два vmalert, маршруты, тишина и runbooks

```mermaid
flowchart LR
  R1["configs/vmalert/rules/*.yml<br/>MetricsQL · SLO"] --> V1["vmalert"]
  R2["configs/vmalert/rules-logs/*.yml<br/>LogsQL"] --> V2["vmalert-logs"]
  V1 -- "query" --> VM[("VictoriaMetrics")]
  V2 -- "stats_query" --> VL[("VictoriaLogs")]
  V1 & V2 -- "ALERTS + recording rules" --> VM
  V1 & V2 --> AM["Alertmanager<br/>group · inhibit · silence · quiet-hours"]
  AM -- "critical / warning" --> CH["Telegram или Mailpit"]
  AM -- "info (вне тихих часов)" --> CH
  AM -- "Watchdog, LogsWatchdog" --> BH["blackhole<br/>(heartbeat)"]
```

* **Два экземпляра vmalert**: у vmalert один datasource на процесс, поэтому правила по логам выполняет отдельный `vmalert-logs` (`-rule.defaultRuleType=vlogs`). Оба пишут состояние алертов и recording-правила в VictoriaMetrics — метрики «из логов» доступны на дашбордах как обычные ряды.
* **Ссылки в уведомлении**: *Runbook* — `https://grafana.<домен>/runbooks/<Алерт>.md` (аннотация `runbook_url` у **каждого** алерта, файлы в `docs/runbooks/`), *Source* — Grafana Explore с выражением правила (`-external.alert.source`), *Dashboard* — `dashboard_uid`, *Silence* — форма Alertmanager.
* **Маршруты**: critical — быстро (`group_wait` 10s, повтор раз в час), warning — по умолчанию, info — раз в сутки и **не в тихие часы** (22:00–08:00 и выходные по `TZ` контейнера; `mute_time_intervals`). Heartbeat-алерты `Watchdog` и `LogsWatchdog` горят всегда и уходят в `blackhole`; их наличие проверяет `make verify`.
* **Подавление** (`inhibit_rules`): critical гасит warning/info того же объекта; `DemoAppDown` — симптомы приложения; `PostgresDown` — ошибки приложения из-за БД; `HostExporterDown` — остальные `Host*`; `InternetEgressDown` — внешние пробы.
* **Тишина**: `make silence ALERT=<имя> DURATION=30m`, `make silences`, `make unsilence ID=...`; на время работ — `make maintenance-on DURATION=2h` (все алерты, кроме heartbeat) и `make maintenance-off`.

### 2.8. Защита от взрыва кардинальности

Одна метка с уникальными значениями (id запроса, пользователь, URL с параметрами) способна за минуты создать сотни тысяч рядов и съесть память и диск TSDB. Защита — в vmagent, **до** записи в VictoriaMetrics, в два уровня:

| Уровень | Где задаётся | По умолчанию | Что происходит при превышении | Алерт |
|---------|--------------|--------------|-------------------------------|-------|
| Один target | `series_limit` у job в `configs/vmagent/vmagent.yml` (demo-app — **2000**), остальные — `-promscrape.seriesLimitPerTarget` (`VMAGENT_SERIES_LIMIT_PER_TARGET`, 20000) | ~400 рядов у demo-app | новые ряды этого target отбрасываются до суточного сброса лимитера, известные — собираются | `ScrapeTargetSeriesNearLimit` (info, > 80 %), `ScrapeTargetSeriesLimitExceeded` (warning) |
| Вся отправка vmagent | `-remoteWrite.maxHourlySeries` / `-remoteWrite.maxDailySeries` (`VMAGENT_MAX_HOURLY_SERIES` 200000, `VMAGENT_MAX_DAILY_SERIES` 500000) | стенд — ~50 тыс. рядов | новые ряды **любых** целей отбрасываются до смены окна | `VMAgentSeriesLimitNearlyReached` (info), `VMAgentSeriesLimitDropping` (warning) |

* Лимит на target изолирует «виновника»: остальные источники не страдают. Глобальный лимит — последний рубеж, если рост размазан по многим целям.
* Метрики лимитеров: `scrape_series_current`, `scrape_series_limit`, `scrape_series_limit_samples_dropped` (на каждый target), `vmagent_{hourly,daily}_series_limit_{current_series,max_series,rows_dropped_total}`. Память — около 2 байт на ряд.
* Проверка: `make chaos-cardinality` (раздел 7.10) — demo-app начинает отдавать 5000 синтетических рядов `app_chaos_cardinality_series{series_id}`; в TSDB попадают только ряды в пределах лимита, срабатывает `ScrapeTargetSeriesLimitExceeded`. Поведение правил закреплено unit-тестами (`tests/vmalert/selfmon.test.yml`).
* Ранний сигнал по churn в самой TSDB — `VictoriaMetricsHighChurn`; поиск источника — VMUI → Cardinality explorer (`https://vm.<домен>/vmui/#/cardinality`).
* **Статический уровень — до выкатки** (`scripts/label-lint.sh`, проверка `labels` в `make lint`). Точное число рядов по тексту не предсказать, но «правка добавляет метку» и «у метки неограниченный домен» видно: метки вроде `id`, `path`, `ip`, `request_id`, `trace_id` в метриках приложения, целях vmagent, правилах и потоках Alloy запрещены (исключение — `ci/label-allowlist.txt` с обоснованием, сейчас там одна строка — намеренная `series_id` chaos-метрики), а каждое новое измерение (источник + метка) против `ci/label-baseline.txt` попадает в дифф и требует ревью домена значений. Готового инструмента такого рода в экосистеме нет; частичная защита была и раньше — `route` как шаблон маршрута (`unmatched` для 404) и `labeldrop` на `id` у cAdvisor.

### 2.9. Наблюдаемость, которая измеряет себя: время обнаружения и покрытие правил

Фраза «у стенда хороший мониторинг» ничего не стоит, пока за ней нет числа. Стенд производит три такие величины и проверяет их так же, как код (ADR-0010):

**1. Модель времени обнаружения** (`scripts/detection-model.sh`, `make detection-model`). Для каждого алерта — верхняя граница задержки от сбоя до уведомления, и **каждое слагаемое — ровно одна ручка конфигурации**:

| Слагаемое | Что это | Ручка |
|-----------|---------|-------|
| S | сбой → сэмпл в TSDB | `scrape_interval` job-а (`configs/vmagent/vmagent.yml`) |
| R | слои recording rules под выражением: у каждого свой такт и свой `evalDelay` — «бесплатных» агрегатов нет | `interval` групп в `recording.yml` и др. |
| D | vmalert не видит данные моложе D | `-rule.evalDelay` (по умолчанию 30s; у vmalert-logs — 15s) |
| G | ожидание такта оценки | `interval` группы правил |
| W | накопление окна выражения (`[5m]`, `*_rate1h`) — зависит от силы сбоя, поэтому оценка сверху | окно в `expr` |
| F | pending → firing, с округлением до такта | `for:` |
| N | firing → первое уведомление новой группы | `group_wait` маршрута Alertmanager |

Модель — регрессионный тест: поднимете `scrape_interval` с 15 до 30 с — граница `DemoAppDown` вырастет на 15 с, и известно почему. `make lint` (проверка `model`) не даст бюджету сценария стать меньше модели с накоплением окна, а модели — молча взять дефолт. **Первая находка модели:** `HostHighCpuUsage` при 100 % CPU сработает только через ~12 минут (rate по 5-минутному окну доходит до 85 % за ~255 с, затем `for: 5m`, слой записи и `evalDelay`), а `make chaos-cpu` держал нагрузку 7 минут — алерт не мог успеть. Так же недотягивали `chaos-disk`, `chaos-errors` и `chaos-latency`; длительности по умолчанию теперь выведены из модели.

**Строгий режим (v1.4): ни одного молчаливого умолчания.** Ревью 1.3 нашло, что модель занижала S двум алертам: `ContainerMemoryNearLimit` читает cAdvisor (30 с) через recording rule, а модель брала 15 с по умолчанию; `VMAgentDown` живёт на независимом scrape второго конфига с глобальными 30 с. Исправлены не два случая, а класс ошибки:

* S выводится **транзитивно**: через recording rules до сырых селекторов, по **обоим** scrape-конфигам (`configs/vmagent/vmagent.yml` и `configs/victoriametrics/scrape.yml`);
* `-rule.evalDelay`, `-evaluationInterval` и `global.scrape_interval` обязаны быть заданы явно — у vmalert флаг `-rule.evalDelay=30s` теперь стоит в compose, а не берётся из апстрима;
* правило, job которого из выражения не выводится (`vector()`, нет `job` в селекторах), — **ошибка**, пока оно не описано в `ci/detection-jobs.txt` с причиной (`-` — без scrape, `*vmagent` — все цели vmagent);
* `or` даёт самую быструю ветвь (алерт поднимет первая сработавшая), внутри ветви берётся самая медленная, правая часть `unless` не участвует (она только гасит);
* бюджет сценария — **потолок**, а не пол: `tests/e2e/scenarios.txt` задаёт накопление окна при силе инъекции сценария (4-е поле), `make lint` требует «граница без окна + накопление ≤ бюджет» и «накопление ≤ W». Граница «с окном» для оконных critical (`SLOErrorBudgetBurnPage`: 1 ч окна) — худший случай едва превышенного порога; сценарий же бьёт 50 % ошибок, и окно набирается за ~518 с — это число и проверяется.

<!-- BEGIN:DETECTION -->

> Сгенерировано `scripts/detection-model.sh` (через `readme-sync.sh`). «Без окна» — граница для
> мгновенного сбоя, «с окном» — плюс самое длинное окно выражения (для оконных правил оценка грубая сверху).

| Алерт | Severity | S scrape | R записи | D evalDelay | G такт | W окно | F for↑G | N group_wait | Без окна | С окном |
|-------|----------|----------|----------|-------------|--------|--------|---------|--------------|----------|---------|
| `DemoAppDown` | critical | 15s (demo-app) | 0 | 30s | 30s | 0 | 1m | 10s | **2m25s** | 2m25s |
| `DemoAppHigh5xxRate` | warning | 15s (demo-app) | 1m | 30s | 30s | 5m | 2m | 30s | **4m45s** | 9m45s |
| `DemoAppHigh5xxRate` | critical | 15s (demo-app) | 1m | 30s | 30s | 5m | 2m | 10s | **4m25s** | 9m25s |
| `DemoAppHighLatencyP95` | warning | 15s (demo-app) | 1m | 30s | 30s | 5m | 5m | 30s | **7m45s** | 12m45s |
| `DemoAppHighLatencyP95` | critical | 15s (demo-app) | 1m | 30s | 30s | 5m | 5m | 10s | **7m25s** | 12m25s |
| `DemoAppNoTraffic` | info | 15s (demo-app) | 1m | 30s | 30s | 5m | 10m | 30s | **12m45s** | 17m45s |
| `DemoAppDbUnhealthy` | critical | 15s (demo-app) | 0 | 30s | 30s | 0 | 1m | 10s | **2m25s** | 2m25s |
| `EndpointDown` | critical | 15s (blackbox-http-auth,blackbox-http) | 0 | 30s | 30s | 0 | 2m | 10s | **3m25s** | 3m25s |
| `ExternalEndpointUnreachable` | warning | 1m (blackbox-http-external) | 0 | 30s | 30s | 0 | 10m | 30s | **12m30s** | 12m30s |
| `TcpPortUnreachable` | warning | 15s (blackbox-tcp) | 0 | 30s | 30s | 0 | 2m | 30s | **3m45s** | 3m45s |
| `IcmpUnreachable` | warning | 15s (blackbox-icmp) | 0 | 30s | 30s | 0 | 2m | 30s | **3m45s** | 3m45s |
| `InternetEgressDown` | info | 15s (blackbox-icmp) | 0 | 30s | 30s | 0 | 10m | 30s | **11m45s** | 11m45s |
| `DnsProbeFailed` | warning | 15s (blackbox-dns) | 0 | 30s | 30s | 0 | 5m | 30s | **6m45s** | 6m45s |
| `ExternalDnsProbeFailed` | info | 15s (blackbox-dns) | 0 | 30s | 30s | 0 | 10m | 30s | **11m45s** | 11m45s |
| `TlsCertExpiringSoon` | warning | 15s (blackbox-http,blackbox-http-auth (явно)) | 1m30s | 30s | 30s | 0 | 10m | 30s | **13m15s** | 13m15s |
| `TlsCertExpiringSoon` | critical | 15s (blackbox-http,blackbox-http-auth (явно)) | 1m30s | 30s | 30s | 0 | 10m | 10s | **12m55s** | 12m55s |
| `ProbeSlow` | info | 15s (blackbox-http-auth,blackbox-http) | 0 | 30s | 30s | 5m | 10m | 30s | **11m45s** | 16m45s |
| `ChaosE2ETest` | warning | 0 (нет scrape) | 0 | 30s | 15s | 0 | 0 | 5s | **50s** | 50s |
| `ContainerMemoryNearLimit` | warning | 30s (cadvisor) | 1m | 30s | 30s | 0 | 5m | 30s | **8m** | 8m |
| `ContainerCpuThrottlingHigh` | warning | 30s (cadvisor) | 0 | 30s | 30s | 5m | 15m | 30s | **17m** | 22m |
| `ContainerOomKilled` | warning | 30s (cadvisor) | 0 | 30s | 30s | 10m | 0 | 30s | **2m** | 12m |
| `ContainerRestartLoop` | warning | 30s (cadvisor) | 0 | 30s | 30s | 15m | 0 | 30s | **2m** | 17m |
| `HostExporterDown` | critical | 15s (node) | 0 | 30s | 30s | 0 | 2m | 10s | **3m25s** | 3m25s |
| `HostHighCpuUsage` | warning | 15s (node) | 1m | 30s | 30s | 5m | 5m | 30s | **7m45s** | 12m45s |
| `HostHighLoad` | warning | 15s (node) | 0 | 30s | 30s | 0 | 10m | 30s | **11m45s** | 11m45s |
| `HostMemoryHigh` | warning | 15s (node) | 1m | 30s | 30s | 0 | 5m | 30s | **7m45s** | 7m45s |
| `HostMemoryHigh` | critical | 15s (node) | 1m | 30s | 30s | 0 | 2m | 10s | **4m25s** | 4m25s |
| `HostOomKillDetected` | warning | 15s (node) | 0 | 30s | 30s | 10m | 0 | 30s | **1m45s** | 11m45s |
| `HostDiskSpaceLow` | warning | 15s (node) | 1m | 30s | 30s | 0 | 5m | 30s | **7m45s** | 7m45s |
| `HostDiskSpaceLow` | critical | 15s (node) | 1m | 30s | 30s | 0 | 2m | 10s | **4m25s** | 4m25s |
| `HostInodesLow` | warning | 15s (node) | 0 | 30s | 30s | 0 | 5m | 30s | **6m45s** | 6m45s |
| `HostRootFilesystemReadOnly` | critical | 15s (node) | 0 | 30s | 30s | 0 | 1m | 10s | **2m25s** | 2m25s |
| `HostDiskWillFillIn24h` | warning | 15s (node) | 1m | 30s | 30s | 6h | 30m | 30s | **32m45s** | 6h32m45s |
| `HostDiskIOSaturation` | warning | 15s (node) | 0 | 30s | 30s | 5m | 15m | 30s | **16m45s** | 21m45s |
| `HostClockSkew` | warning | 15s (node) | 0 | 30s | 30s | 5m | 10m | 30s | **11m45s** | 16m45s |
| `HostClockNotSynchronising` | warning | 15s (node) | 0 | 30s | 30s | 5m | 10m | 30s | **11m45s** | 16m45s |
| `HostSystemdUnitFailed` | warning | 15s (node) | 0 | 30s | 30s | 0 | 5m | 30s | **6m45s** | 6m45s |
| `HostSwapHigh` | warning | 15s (node) | 0 | 30s | 30s | 0 | 15m | 30s | **16m45s** | 16m45s |
| `HostRebooted` | info | 15s (node) | 0 | 30s | 30s | 0 | 0 | 30s | **1m45s** | 1m45s |
| `BackupFailed` | warning | 15s (node) | 0 | 30s | 1m | 0 | 1m | 30s | **3m15s** | 3m15s |
| `BackupVerifyFailed` | warning | 15s (node) | 0 | 30s | 1m | 0 | 1m | 30s | **3m15s** | 3m15s |
| `BackupVerifyNotRunning` | warning | 15s (node) | 0 | 30s | 1m | 0 | 10m | 30s | **12m15s** | 12m15s |
| `BackupTooOld` | warning | 15s (node) | 0 | 30s | 1m | 0 | 10m | 30s | **12m15s** | 12m15s |
| `BackupOffsiteTooOld` | warning | 15s (node) | 0 | 30s | 1m | 0 | 1h | 30s | **1h2m15s** | 1h2m15s |
| `PostgresExporterDown` | warning | 15s (postgres) | 0 | 30s | 30s | 0 | 2m | 30s | **3m45s** | 3m45s |
| `PostgresDown` | critical | 15s (postgres) | 0 | 30s | 30s | 0 | 1m | 10s | **2m25s** | 2m25s |
| `PostgresTooManyConnections` | warning | 15s (postgres) | 1m | 30s | 30s | 0 | 5m | 30s | **7m45s** | 7m45s |
| `PostgresLowCacheHitRatio` | warning | 15s (postgres) | 1m | 30s | 30s | 5m | 15m | 30s | **17m45s** | 22m45s |
| `PostgresDeadlocksDetected` | warning | 15s (postgres) | 0 | 30s | 30s | 10m | 0 | 30s | **1m45s** | 11m45s |
| `PostgresLongRunningTransaction` | warning | 15s (postgres) | 0 | 30s | 30s | 0 | 2m | 30s | **3m45s** | 3m45s |
| `PostgresHighRollbackRatio` | warning | 15s (postgres) | 0 | 30s | 30s | 5m | 10m | 30s | **11m45s** | 16m45s |
| `VMAgentDown` | critical | 30s (vmagent-watchdog) | 0 | 30s | 30s | 0 | 2m | 10s | **3m40s** | 3m40s |
| `MonitoringComponentDown` | critical | 15s (vmalert-logs,vmalert,alloy,grafana,victoriametrics,alertmanager,victoriatraces,victorialogs) | 0 | 30s | 30s | 0 | 2m | 10s | **3m25s** | 3m25s |
| `ExporterDown` | warning | 30s (blackbox-exporter,cadvisor) | 0 | 30s | 30s | 0 | 3m | 30s | **5m** | 5m |
| `VMAgentRemoteWriteBacklog` | warning | 15s (vmagent) | 0 | 30s | 30s | 0 | 10m | 30s | **11m45s** | 11m45s |
| `VMAgentPersistentQueueDropping` | critical | 15s (vmagent) | 0 | 30s | 30s | 5m | 0 | 10s | **1m25s** | 6m25s |
| `VMAgentScrapeErrors` | info | 15s (vmagent) | 0 | 30s | 30s | 10m | 10m | 30s | **11m45s** | 21m45s |
| `VictoriaMetricsDiskLow` | warning | 15s (victoriametrics) | 0 | 30s | 30s | 0 | 5m | 30s | **6m45s** | 6m45s |
| `VictoriaMetricsHighChurn` | warning | 15s (victoriametrics) | 0 | 30s | 30s | 5m | 15m | 30s | **16m45s** | 21m45s |
| `VictoriaMetricsRowsIgnored` | warning | 15s (victoriametrics) | 0 | 30s | 30s | 5m | 5m | 30s | **6m45s** | 11m45s |
| `VMComponentErrorLogs` | warning | 15s (victoriametrics,vmagent,vmalert,vmalert-logs,victorialogs,victoriatraces (явно)) | 0 | 30s | 30s | 5m | 5m | 30s | **6m45s** | 11m45s |
| `ScrapeTargetSeriesLimitExceeded` | warning | 1m (все цели vmagent (явно)) | 0 | 30s | 30s | 0 | 1m | 30s | **3m30s** | 3m30s |
| `ScrapeTargetSeriesNearLimit` | info | 1m (все цели vmagent (явно)) | 0 | 30s | 30s | 0 | 15m | 30s | **17m30s** | 17m30s |
| `VMAgentSeriesLimitDropping` | warning | 15s (vmagent) | 0 | 30s | 30s | 5m | 0 | 30s | **1m45s** | 6m45s |
| `VMAgentSeriesLimitNearlyReached` | info | 15s (vmagent) | 0 | 30s | 30s | 0 | 15m | 30s | **16m45s** | 16m45s |
| `DetectionLatencyBudgetExceeded` | warning | 15s (node) | 0 | 30s | 1m | 0 | 0 | 30s | **2m15s** | 2m15s |
| `DetectionScenarioMissed` | warning | 15s (node) | 0 | 30s | 1m | 0 | 0 | 30s | **2m15s** | 2m15s |
| `AlertCoverageBelowThreshold` | info | 15s (node) | 0 | 30s | 1m | 0 | 0 | 30s | **2m15s** | 2m15s |
| `VMAlertRuleEvaluationErrors` | warning | 15s (vmalert-logs,vmalert) | 0 | 30s | 30s | 5m | 5m | 30s | **6m45s** | 11m45s |
| `VMAlertNotifierErrors` | critical | 15s (vmalert-logs,vmalert) | 0 | 30s | 30s | 5m | 5m | 10s | **6m25s** | 11m25s |
| `VMAlertConfigReloadFailed` | warning | 15s (vmalert-logs,vmalert) | 0 | 30s | 30s | 0 | 1m | 30s | **2m45s** | 2m45s |
| `AlertmanagerConfigReloadFailed` | warning | 15s (alertmanager) | 0 | 30s | 30s | 0 | 1m | 30s | **2m45s** | 2m45s |
| `AlertmanagerNotificationsFailing` | warning | 15s (alertmanager) | 0 | 30s | 30s | 5m | 5m | 30s | **6m45s** | 11m45s |
| `VictoriaLogsIngestionStalled` | warning | 15s (victorialogs) | 0 | 30s | 1m | 10m | 10m | 30s | **12m15s** | 22m15s |
| `AlloyTracesExportFailing` | warning | 15s (alloy) | 0 | 30s | 1m | 5m | 10m | 30s | **12m15s** | 17m15s |
| `AlloyTracesRefused` | warning | 15s (alloy) | 0 | 30s | 1m | 5m | 10m | 30s | **12m15s** | 17m15s |
| `AlloyLogsDropped` | warning | 15s (alloy) | 0 | 30s | 1m | 5m | 5m | 30s | **7m15s** | 12m15s |
| `Watchdog` | none | 0 (нет scrape) | 0 | 30s | 1m | 0 | 0 | — | **—** | — |
| `DeadManSwitchPingFailing` | warning | 15s (node) | 0 | 30s | 1m | 0 | 10m | 30s | **12m15s** | 12m15s |
| `DeadManSwitchTimerStalled` | warning | 15s (node) | 0 | 30s | 1m | 10m | 5m | 30s | **7m15s** | 17m15s |
| `SLOErrorBudgetBurnPage` | critical | 15s (demo-app) | 1m30s | 30s | 30s | 1h | 2m | 10s | **4m55s** | 1h4m55s |
| `SLOErrorBudgetBurnTicket` | warning | 15s (demo-app) | 5m30s | 30s | 30s | 24h | 15m | 30s | **22m15s** | 24h22m15s |
| `LogsWatchdog` | none | 0 (логи) | 0 | 15s | 1m | 1m | 0 | — | **—** | — |
| `SSHBruteForceDetected` | warning | 0 (логи) | 0 | 15s | 2m | 2m | 0 | 30s | **2m45s** | 4m45s |
| `SSHLoginFromPublicAddress` | warning | 0 (логи) | 0 | 15s | 2m | 2m | 0 | 30s | **2m45s** | 4m45s |
| `SudoAuthFailure` | warning | 0 (логи) | 0 | 15s | 2m | 2m | 0 | 30s | **2m45s** | 4m45s |
| `EdgeBasicAuthBruteForce` | warning | 0 (логи) | 0 | 15s | 2m | 2m | 0 | 30s | **2m45s** | 4m45s |
| `DemoAppErrorLogBurst` | warning | 0 (логи) | 0 | 15s | 1m | 1m | 2m | 30s | **3m45s** | 4m45s |
| `EdgeHttp5xxLogBurst` | warning | 0 (логи) | 0 | 15s | 1m | 1m | 2m | 30s | **3m45s** | 4m45s |
| `ContainerFatalLogs` | warning | 0 (логи) | 0 | 15s | 1m | 1m | 0 | 30s | **1m45s** | 2m45s |

<!-- END:DETECTION -->

**2. Замер времени обнаружения** (`scripts/lib/detection.sh`). Каждый chaos-сценарий фиксирует t0 — момент инъекции — и засекает четыре отметки по часам VM: **сигнал** (сбой виден в хранилище — первый сэмпл, где условие из `tests/e2e/scenarios.txt` истинно), **pending** и **firing** (опрос API vmalert раз в ~5 с), **уведомление** (Mailpit — время письма; Telegram — рост `alertmanager_notifications_total`). Каждый этап сравнивается со своей ручкой из модели, итог — с бюджетом сценария (*ожидаемый вывод — при самостоятельном запуске пользователем*):

```text
[14:02:41] Время обнаружения: app-down -> DemoAppDown (t0 = 14:00:00, канал mailpit)
      этап           от t0, с   этап, с  модель, с   ручка конфигурации
      сигнал               11        11       ≤ 30   scrape_interval 15s job demo-app (rate/irate — 2 сэмпла)
      pending              52        41       ≤ 60   записи 0s + evalDelay 30s + такт 30s + окно 0s
      firing              113        61       ≤ 66   for 60s (с округлением до такта) + шаг опроса
      уведомление         121         8       ≤ 20   group_wait 10s (severity="critical") + отправка
  OK итого 121 с из бюджета 180 с
```

Результат уходит в журнал (`~/.local/state/obs-lab/detection-history.tsv` на VM, `make detection-report` — медиана и худшее время по сценариям) и в textfile-метрики `obs_detection_latency_seconds{scenario, alert, stage}`, `obs_detection_budget_seconds`, `obs_detection_detected`. Алерты `DetectionLatencyBudgetExceeded` (уведомление дольше бюджета) и `DetectionScenarioMissed` (сценарий не поднял свой алерт — режим отказа стенд **не видит**) держатся до следующего прогона: регрессия видна, пока её не перемерят. Это SLO мониторинга на самого себя: SLI `obs:detection_runs_within_budget:ratio_30d` против цели `obs:detection_objective:ratio` (90 %); burn-rate алертов нет — на редких ручных прогонах они шумят. Метка алерта в метриках — `alert`, а не `alertname`: её vmalert перезаписывает именем правила.

**3. Покрытие правил алертинга** (`scripts/alert-coverage.sh`, `make coverage`) — величина, которую в экосистеме Prometheus почти никто не меряет. Три уровня: **none** — правило есть, но никто не видел, как оно срабатывает; **unit** — `vmalert-tool` доказывает firing (и, где есть, молчание/resolved); **e2e** — chaos-сценарий доводит алерт до уведомления на живом стенде (подтверждается замером). Порог unit-покрытия — храповик в `tests/alert-coverage.min`, проверка `coverage` в `make lint` и CI; отдельно от храповика — **инвариант**: у каждого алерта, который может разбудить (старшая severity — critical, включая двухуровневые warning/critical под одним именем), есть позитивный unit-тест, и первый же critical без теста роняет `make lint`; `make up` пишет `obs_alert_coverage*` в textfile, алерт `AlertCoverageBelowThreshold` ловит выкатку в обход CI. Обратная сторона — `make alert-graveyard`: правила, которые не срабатывали N дней и ничем не проверены, — кандидаты в мёртвые. Правила по логам unit-тестом не покрыть (vmalert-tool не умеет VictoriaLogs) — для них достижимы только none и e2e.

<!-- BEGIN:COVERAGE -->

> Сгенерировано `scripts/alert-coverage.sh` (через `readme-sync.sh`).

| Уровень | Алертов | Доля |
|---------|---------|------|
| e2e — chaos-сценарий доводит до уведомления | 10 | 11% |
| unit — только unit-тест | 62 | 72% |
| none — никто не видел, как срабатывает | 13 | 15% |
| **всего** | **85** | |

Unit-тест есть у 70 алертов (82%), из них с негативным кейсом (молчит / resolved) — 65; e2e-сценарий — у 10.
По старшей severity алерта: critical — 16 из 16 с unit-тестом (инвариант: все), warning — 45 из 58, info — 8 из 9, none — 1 из 2.
Порог unit-покрытия (храповик) — 82%, проверка — `make lint` (`coverage`). По алертам — таблица в разделе 15.

<!-- END:COVERAGE -->

Чего методика не умеет — в реестре слепых зон [`docs/blind-spots.md`](docs/blind-spots.md).

---

## 3. Дерево репозитория

```text
observability-lab/
├── .env.example                     # эталон переменных Compose (рабочий .env рендерит Terraform)
├── .gitattributes                 # LISTINGS.md — сгенерирован (-diff); *.yml — diff=yaml (make git-setup)
├── .gitignore
├── .gitlab-ci.yml                   # CI: static -> config -> test -> security
├── .gitleaks.toml                   # поиск секретов: исключения с обоснованием
├── .pre-commit-config.yaml          # быстрые проверки перед коммитом
├── .yamllint.yml
├── CHANGELOG.md                     # история версий (v1.0 -> v1.4)
├── Makefile                         # единые команды жизненного цикла (make help)
├── make.env.example                 # параметры подключения Makefile к VM
├── README.md
├── renovate.json                    # автообновление образов, провайдеров, pip, pre-commit
├── docker-compose.yml               # основной стек (+ профили offline, tools)
├── docker-compose.minio.yml         # профиль backup-s3: MinIO + rclone
├── docker-compose.debug.yml         # отладочные порты только на 127.0.0.1
├── app/                             # демо-приложение FastAPI + схема PostgreSQL
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── init.sql
│   ├── initdb/10-roles.sh
│   ├── main.py                      # FastAPI: RED-метрики, JSON-логи, OpenTelemetry
│   └── requirements.txt
├── ci/label-baseline.txt  label-allowlist.txt  # известные измерения меток и обоснованные исключения
├── ci/detection-jobs.txt            # job для правил, где модель не выводит его из выражения (с причиной)
├── ci/tool-versions.env             # версии образов инструментов проверок
├── cloud-init/                      # NoCloud: автоматическая инициализация Ubuntu
│   ├── meta-data
│   ├── network-config.example
│   └── user-data.example
├── configs/
│   ├── alertmanager/                # alertmanager.yml (Telegram), alertmanager.offline.yml (Mailpit), templates/
│   ├── alloy/config.alloy           # Docker-логи и journald -> VictoriaLogs; OTLP -> VictoriaTraces
│   ├── blackbox/blackbox.yml        # модули проб
│   ├── grafana/
│   │   ├── dashboards/{Overview,Applications,Logs,Community}/
│   │   └── provisioning/{datasources,dashboards,alerting}/
│   ├── nginx/                       # nginx.conf, templates/lab.conf.template, snippets/
│   ├── victoriametrics/scrape.yml   # watchdog-scraper vmagent
│   ├── vmagent/                     # vmagent.yml + targets/*.yml (file_sd)
│   └── vmalert/
│       ├── rules/                   # recording.yml, alerts-*.yml, slo-demo-app.yml (MetricsQL)
│       └── rules-logs/              # logs-alerts.yml (LogsQL, выполняет vmalert-logs)
├── docker/minio/Dockerfile          # сборка MinIO CE из исходников
├── docs/
│   ├── blind-spots.md               # реестр слепых зон: что стенд не видит и почему
│   ├── first-run.md                 # протокол первого живого запуска и журнал
│   ├── adr/                         # Architecture Decision Records (почему так, а не иначе)
│   ├── runbooks/                    # по runbook на каждый алерт + README.md (индекс)
│   └── LISTINGS.md                  # все файлы проекта в <details> (генерирует readme-sync.sh)
├── scripts/
│   ├── lib/common.sh                # общие функции скриптов
│   ├── lib/detection.sh             # замер времени обнаружения в chaos-сценариях
│   ├── detection-model.sh           # модель времени обнаружения (make detection-model)
│   ├── alert-coverage.sh            # покрытие правил тестами (make coverage, кладбище алертов)
│   ├── label-lint.sh                # статический линт меток (make lint: labels)
│   ├── backup.sh  backup-verify.sh  restore.sh  verify.sh  chaos-test.sh
│   ├── backup-offsite.sh            # [HOST] копия бэкапов вне VM: pull + SHA256 + отметка (make backup-offsite)
│   ├── backup-offsite-schedule.sh   # [HOST] расписание копии: systemd --user / launchd / cron
│   ├── deadman-ping.sh              # внешний dead man's switch (таймер obs-deadman, ADR-0012)
│   ├── doctor.sh                    # [HOST] предполётная проверка (make doctor)
│   ├── silence.sh  annotate.sh      # тишина/обслуживание, аннотации деплоя в Grafana
│   ├── fetch-dashboards.sh  grafana-rbac.sh  traffic-gen.sh
│   ├── lint.sh                      # make lint / make test / CI
│   ├── readme-sync.sh               # docs/LISTINGS.md и генерируемые таблицы README
│   └── vm-bootstrap.sh              # первичная настройка VM
├── systemd/obs-backup.{service,timer}   # ежедневный бэкап на VM
├── systemd/obs-deadman.{service,timer}  # пинг внешнего dead man's switch раз в минуту
├── terraform/
│   ├── .tflint.hcl
│   ├── backend.tf  docker_foundation.tf  main.tf  outputs.tf  providers.tf
│   ├── secrets.tf  tls.tf  variables.tf  versions.tf
│   ├── terraform.tfvars.example
│   ├── templates/{stack.env.tftpl, allowlist.conf.tftpl}
│   └── tests/plan.tftest.hcl        # terraform test: plan + mock_provider docker
└── tests/
    ├── alert-coverage.min           # храповик unit-покрытия правил (make lint: coverage)
    ├── alertmanager/routes.txt      # ожидаемая маршрутизация (amtool)
    ├── e2e/scenarios.txt            # chaos-сценарии: алерт, бюджет обнаружения, сигнал
    └── vmalert/*.test.yml           # unit-тесты правил (vmalert-tool): 8 файлов
```

Генерируемое (в `.gitignore`): `.generated/` (CA, TLS, секреты, `.env`), `terraform/terraform.tfstate`, `terraform/terraform.tfvars`, `make.env`, `backups/`, `.trivycache/`, `configs/grafana/dashboards/Community/*.json`.

---

## 4. Требования

### 4.1. Хост-машина

| Что | Версия / примечание |
|-----|---------------------|
| ОС | Linux, macOS или Windows 10/11 **с WSL2** (все команды `[HOST]` — в WSL) |
| Гипервизор | VirtualBox 7.x, VMware Workstation/Fusion, KVM/libvirt, Hyper-V, UTM, Proxmox |
| Terraform | ≥ 1.7 (`terraform test` с `mock_provider`; проверено чтением под 1.12; для S3 `use_lockfile` нужен ≥ 1.10) |
| OpenSSH client, rsync, make, curl, jq, git | любые актуальные (macOS: `brew install make jq`; WSL: `sudo apt install make rsync jq`) |
| Docker на хосте | **не обязателен**; нужен только для `make lint` / `make test` на хосте (иначе `make lint-vm`) |
| pre-commit | опционально: `pip install pre-commit && pre-commit install` (хуки — `.pre-commit-config.yaml`) |
| RAM хоста | ≥ 12 ГБ (8 ГБ отдаём VM) |

### 4.2. Sizing VM

| Профиль | vCPU | RAM | Диск | Комментарий |
|---------|------|-----|------|-------------|
| Минимальный | 2 | 6 ГБ | 40 ГБ | без MinIO, retention 7d/7d/3d, `otel_traces_sample_ratio = 0.2`, `host_min_memory_mb` по умолчанию 5500 |
| **Рекомендуемый** | **4** | **8 ГБ** | **60 ГБ** | все профили, retention 30d/14d, сборка MinIO |
| Комфортный | 6 | 12 ГБ | 100 ГБ | долгий retention, эксперименты с кардинальностью |

ОС: **Ubuntu Server 24.04 LTS** (minimal). На 26.04 скрипты должны работать, но там sudo-rs/rust-coreutils — проверяйте вывод bootstrap.

### 4.3. Расчёт диска под retention

```text
Метрики:  disk_VM ≈ active_series × (86400 / scrape_interval) × retention_days × bytes_per_sample × 1.2
Логи:     disk_VL ≈ lines_per_day × avg_line_bytes × retention_days / compression(≈10–20)
Трейсы:   disk_VT ≈ requests_per_day × sample_ratio × spans_per_request × avg_span_bytes × retention_days / compression(≈10)
```

Пример для стенда (≈ 8 000 активных рядов, scrape 15 s, ~0.8 байта/сэмпл):
`8000 × 5760 × 30 × 0.8 × 1.2 ≈ 1.3 ГБ` за 30 дней. Логи: ~1.5 млн строк/сутки × 250 байт × 14 / 15 ≈ 0.35 ГБ. Трейсы: 5 rps × 86 400 ≈ 430 тыс. запросов/сутки × 1.0 × ~2.5 спана × ~400 байт × 7 / 10 ≈ 0.3 ГБ.
Плюс образы (~5 ГБ), json-file логи Docker (≤ 30 МБ на контейнер), journald (≤ 500 МБ), бэкапы (7 × размер TSDB + дампы) → 60 ГБ с запасом. Жёсткие потолки логов и трейсов — `VL_MAX_DISK_USAGE`, `VT_MAX_DISK_USAGE`, защита TSDB — `-storage.minFreeDiskSpaceBytes=1GB` (переход в read-only).

### 4.4. Сеть VM

**Рекомендуется: Host-Only + NAT.**
* Адаптер 1 — NAT: выход в интернет (apt, docker pull, Telegram API).
* Адаптер 2 — Host-Only `192.168.56.0/24`: статический `192.168.56.10`, хост — `192.168.56.1`.

**Bridged** — один адаптер в вашей LAN со статическим IP (тогда стенд виден из LAN: оставьте `allowed_cidrs` узким). **KVM/libvirt default** — `192.168.122.0/24`, например `192.168.122.10` (NAT + доступ с хоста из коробки).

Где менять IP: `cloud-init/network-config.example` (или netplan вручную), `terraform/terraform.tfvars` (`vm_host`, `allowed_cidrs`), `make.env` (`VM_IP`). Всё остальное (`.env`, SAN сертификата, `/etc/hosts`-строка) выводится автоматически.

### 4.5. Telegram (опционально)

Нужны токен бота (@BotFather) и `chat_id` (раздел 6.9). Без них выберите `alerting_mode = "offline"` — уведомления уйдут в локальный Mailpit. Белый IP и проброс портов **не нужны**: Alertmanager сам ходит в `api.telegram.org` через NAT VM.

---

## 5. Переменные и секреты

### 5.1. `terraform/terraform.tfvars` (шаблон — `terraform.tfvars.example`)

| Переменная | По умолчанию | Назначение |
|------------|--------------|-----------|
| `vm_host` | `192.168.56.10` | IP VM (провайдер docker, provisioners, SAN, `.env`) |
| `vm_ssh_port` / `vm_user` | `22` / `ops` | SSH к VM |
| `ssh_private_key_path` / `ssh_use_agent` | `~/.ssh/obs-lab_ed25519` / `false` | ключ для SSH (пусто + agent=true — ssh-agent) |
| `remote_dir` | `/opt/observability` | каталог стенда на VM |
| `host_min_cpus` / `host_min_memory_mb` / `host_min_free_disk_gb` | `2` / `5500` / `20` | пороги проверки готовности VM |
| `stack_prefix` | `obs` | префикс сетей/томов/проекта Compose |
| `lab_domain` | `lab.local` | локальный домен |
| `extra_san_dns_names` | `[]` | доп. имена в сертификате |
| `edge_bind_ip` | `""` (= `vm_host`) | где публикуются 80/443; `0.0.0.0` для NAT port-forwarding |
| `allowed_cidrs` | `["192.168.56.0/24"]` | allowlist служебных UI |
| `docker_host_gateway_ip` | `172.17.0.1` | IP docker0 (= `bip` в daemon.json) |
| `docker_networks` | 4 сети 172.30.{10,20,30,40}.0/24 | сети стенда |
| `docker_volumes` | 9 томов (в т.ч. `vt_data`) | тома стенда; валидация требует все тома из docker-compose.yml |
| `timezone` | `UTC` | TZ контейнеров |
| `vm_retention` / `vl_retention` | `30d` / `14d` | retention метрик/логов |
| `vl_max_disk_usage` / `vmagent_max_disk_usage` | `8GiB` / `1GB` | потолок логов / буфер vmagent |
| `vt_retention` / `vt_max_disk_usage` | `7d` / `4GiB` | retention и потолок диска трейсов (VictoriaTraces) |
| `otel_traces_sample_ratio` | `1` | доля сохраняемых трейсов demo-app, 0..1 (валидация) |
| `vmagent_max_hourly_series` / `vmagent_max_daily_series` | `200000` / `500000` | лимиты уникальных рядов vmagent за час / сутки (раздел 2.8; целые ≥ 10000) |
| `vmagent_series_limit_per_target` | `20000` | лимит рядов одного target по умолчанию (≥ 1000; у demo-app свой `series_limit: 2000`) |
| `alerting_mode` | `telegram` | `telegram` или `offline` (Mailpit) |
| `alert_env` | `lab` | метка `env` |
| `telegram_bot_token` (sensitive) / `telegram_chat_id` | `CHANGE_ME_TELEGRAM_BOT_TOKEN` / `-1001234567890` | канал Telegram |
| `deadman_url` (sensitive) | `""` (выключен) | ping-URL внешнего dead man's switch (healthchecks.io, Better Stack), только `https://`; лучше через `TF_VAR_deadman_url` (README 10.2, ADR-0012) |
| `grafana_admin_user` / `basic_auth_user` | `admin` / `obs-admin` | логины (пароли генерируются) |
| `nginx_rate_limit_rps` / `traffic_rps` | `20` / `5` | rate limit edge / интенсивность трафика |
| `demo_app_version` | `1.0.0` | тег образа приложения |
| `enable_minio` / `minio_root_user` / `minio_bucket` | `false` / `obs-minio` / `obs-backups` | профиль backup-s3 |
| `enable_debug_ports` | `false` | `docker-compose.debug.yml` |
| `backup_root` / `backup_retention_days` | `/var/backups/obs-lab` / `7` | бэкапы на VM |
| `ca_validity_days` / `server_cert_validity_days` / `cert_early_renewal_days` | `3650` / `365` / `30` | PKI |

### 5.2. `.env` на VM (рендерит Terraform; эталон — `.env.example`)

| Переменная | Пример | Где используется |
|------------|--------|------------------|
| `STACK_PREFIX` | `obs` | имя проекта Compose, имена внешних сетей/томов, `%{STACK_PREFIX}` в vmagent, Alloy |
| `COMPOSE_FILE` | `docker-compose.yml[:docker-compose.minio.yml][:docker-compose.debug.yml]` | Docker Compose CLI (по `enable_minio`/`enable_debug_ports`) |
| `COMPOSE_PROFILES` | `` / `offline` / `backup-s3` | Compose CLI, скрипты (по `alerting_mode`/`enable_minio`) |
| `TZ` | `UTC` | контейнеры |
| `LAB_DOMAIN` | `lab.local` | nginx server_name и алиасы, Grafana root_url, Alertmanager external URL, `-external.url` vmalert/vmalert-logs (`https://grafana.<домен>`: runbooks и Explore), цели blackbox |
| `VM_IP` / `EDGE_BIND_IP` | `192.168.56.10` | публикация nginx, проверки verify/chaos |
| `DOCKER_HOST_GATEWAY_IP` | `172.17.0.1` | адрес node_exporter |
| `VM_RETENTION`, `VL_RETENTION`, `VL_MAX_DISK_USAGE`, `VMAGENT_MAX_DISK_USAGE` | `30d`, `14d`, `8GiB`, `1GB` | флаги VictoriaMetrics/VictoriaLogs/vmagent |
| `VT_RETENTION`, `VT_MAX_DISK_USAGE` | `7d`, `4GiB` | флаги VictoriaTraces |
| `OTEL_TRACES_SAMPLE_RATIO` | `1` | `OTEL_TRACES_SAMPLER_ARG` demo-app (sampler `parentbased_traceidratio`) |
| `VMAGENT_MAX_HOURLY_SERIES`, `VMAGENT_MAX_DAILY_SERIES`, `VMAGENT_SERIES_LIMIT_PER_TARGET` | `200000`, `500000`, `20000` | лимиты кардинальности vmagent (раздел 2.8) |
| `ALERTMANAGER_CONFIG` | `alertmanager.yml` / `alertmanager.offline.yml` | файл конфигурации Alertmanager |
| `ALERT_ENV` | `lab` | external label `env` в vmagent (попадает в ряды и в алерты без агрегации) |
| `GRAFANA_ADMIN_USER` | `admin` | Grafana |
| `NGINX_RATE_LIMIT_RPS` | `20` | `limit_req_zone` |
| `TRAFFIC_RPS` / `DEMO_APP_VERSION` | `5` / `1.0.0` | traffic-gen / тег demo-app |
| `BACKUP_ROOT` / `BACKUP_RETENTION_DAYS` | `/var/backups/obs-lab` / `7` | тома утилит, backup.sh |
| `MINIO_ROOT_USER` / `MINIO_BUCKET` | `obs-minio` / `obs-backups` | профиль backup-s3 |

### 5.3. `make.env` (шаблон `make.env.example`)

`VM_IP`, `VM_USER`, `SSH_PORT`, `SSH_KEY`, `BOOTSTRAP_USER`, `REMOTE_DIR`, `BACKUP_ROOT` — параметры подключения Makefile. Любую можно передать в CLI: `make up VM_IP=192.168.122.10`.

### 5.4. Секреты (генерирует Terraform)

| Файл (`.generated/vm/secrets/` → VM `.generated/secrets/`) | Потребитель |
|-------------------------------------------------------------|-------------|
| `grafana_admin_password`, `grafana_secret_key` | Grafana (`GF_*__FILE`) |
| `postgres_superuser_password`, `app_db_password`, `pg_exporter_password` | PostgreSQL (`POSTGRES_PASSWORD_FILE`, `initdb/10-roles.sh`), demo-app, postgres_exporter (`DATA_SOURCE_PASS_FILE`) |
| `telegram_bot_token`, `telegram_chat_id` | Alertmanager (`bot_token_file`, `chat_id_file`) |
| `minio_root_password` | MinIO (`MINIO_ROOT_PASSWORD_FILE`), rclone |
| `deadman_url` (может быть пустым) | `scripts/deadman-ping.sh` на VM — не Docker secret, читается таймером `obs-deadman` |
| `.generated/vm/nginx/htpasswd` (bcrypt), `allowlist.conf` | nginx |
| `.generated/vm/tls/{ca.crt,lab.crt,lab.key}` | nginx, blackbox, verify |
| `.generated/ca/{ca.crt,ca.key}` | **только хост**: импорт в доверенные; ключ CA на VM не передаётся |

Права: на хосте — 0600 (`local_sensitive_file`), на VM — каталог `.generated` 0700 (владелец `ops`), файлы 0444 (читаются контейнерами с любым UID, недоступны другим пользователям VM). Terraform state содержит все секреты — храните его как секрет (`make backup-host-secrets`).

---

## 6. Развёртывание с нуля (пошагово)

Общий маршрут: **doctor → VM → bootstrap → Terraform → hosts/CA → sync → up → verify**. `make doctor` можно запускать после любого шага — он подсвечивает, что ещё не сделано.

### 6.1. [HOST] Репозиторий, SSH-ключ, параметры

```bash
# [HOST]
git clone <URL-вашего-репозитория> observability-lab && cd observability-lab
ssh-keygen -t ed25519 -f ~/.ssh/obs-lab_ed25519 -C obs-lab        # пустая passphrase или ssh-agent
cp make.env.example make.env                                        # VM_IP/VM_USER/SSH_KEY при необходимости
cp terraform/terraform.tfvars.example terraform/terraform.tfvars    # vm_host, allowed_cidrs, Telegram
chmod 600 terraform/terraform.tfvars
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):* `Your identification has been saved in /home/you/.ssh/obs-lab_ed25519` и fingerprint ключа.

Предполётная проверка хоста (ничего не меняет; читает `make.env` и `terraform.tfvars`):

```bash
# [HOST]
make doctor
```

*Ожидаемый вывод (при самостоятельном запуске пользователем) до создания VM:*

```text
[10:01:02] 1/5 Инструменты хоста
  PASS ssh: /usr/bin/ssh
  ...
  PASS terraform 1.12.2 (>= 1.7 нужен для terraform test с mock_provider)
  WARN docker на хосте недоступен — используйте make lint-vm (проверки на VM)
[10:01:03] 3/5 Сеть и SSH до VM ops@192.168.56.10:22
  FAIL TCP 192.168.56.10:22 недоступен: VM выключена или не тот IP/адаптер (README 6.2, Troubleshooting 9.3)
...
ИТОГ: 9 PASS, 3 WARN, 6 FAIL
```

После шага 6.11 все пункты должны стать PASS (WARN про Docker на хосте допустим).

### 6.2. [HOST] Создание VM

**Вариант A — VirtualBox + ISO Ubuntu Server 24.04 (ручная установка).**

```bash
# [HOST] host-only сеть 192.168.56.0/24 (если vboxnet0 уже есть — пропустите первые две команды)
VBoxManage hostonlyif create
VBoxManage hostonlyif ipconfig vboxnet0 --ip 192.168.56.1 --netmask 255.255.255.0

VBoxManage createvm --name obs-lab --ostype Ubuntu_64 --register
VBoxManage modifyvm obs-lab --cpus 4 --memory 8192 --rtcuseutc on \
  --nic1 nat --nic2 hostonly --hostonlyadapter2 vboxnet0
VBoxManage createmedium disk --filename "$HOME/VirtualBox VMs/obs-lab/obs-lab.vdi" --size 61440 --format VDI
VBoxManage storagectl obs-lab --name SATA --add sata --controller IntelAhci
VBoxManage storageattach obs-lab --storagectl SATA --port 0 --device 0 --type hdd \
  --medium "$HOME/VirtualBox VMs/obs-lab/obs-lab.vdi"
VBoxManage storageattach obs-lab --storagectl SATA --port 1 --device 0 --type dvddrive \
  --medium ~/Downloads/ubuntu-24.04-live-server-amd64.iso
VBoxManage startvm obs-lab --type gui
```

*Ожидаемый вывод:* `Virtual machine 'obs-lab' is created and registered.`, `UUID: ...`, `Waiting for VM "obs-lab" to power on... VM "obs-lab" has been successfully started.`

> На macOS (Apple Silicon) VirtualBox 7 использует «Host-only Networks» (`VBoxManage hostonlynet add --name obs-lab --netmask 255.255.255.0 --lower-ip 192.168.56.100 --upper-ip 192.168.56.200` и `--nic2 hostonlynet --host-only-net2 obs-lab`); UTM — режим «Host Only» + «Shared Network».

В установщике: минимальная установка, **OpenSSH server — включить**, пользователь (например `labadmin`), сеть — DHCP на обоих адаптерах (статический IP зададим ниже). После установки извлеките ISO и перезагрузите.

```bash
# [VM] (консоль VirtualBox, пользователь labadmin): статический IP на host-only адаптере
ip -br link                                   # найдите второй адаптер, обычно enp0s8
sudo tee /etc/netplan/60-obs-lab.yaml >/dev/null <<'EOF'
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: false
      addresses: [192.168.56.10/24]
EOF
sudo chmod 600 /etc/netplan/60-obs-lab.yaml
sudo netplan apply && ip -br addr show enp0s8
```

*Ожидаемый вывод:* `enp0s8  UP  192.168.56.10/24 fe80::.../64`.

**Вариант B — cloud-init NoCloud (без установщика).** Замените в `cloud-init/user-data.example` строку `CHANGE_ME_PASTE_YOUR_PUBLIC_KEY` на ваш ключ:

```bash
# [HOST]
mkdir -p .ci-tmp/seed
sed "s#ssh-ed25519 CHANGE_ME_PASTE_YOUR_PUBLIC_KEY obs-lab#$(cat ~/.ssh/obs-lab_ed25519.pub)#" \
  cloud-init/user-data.example > .ci-tmp/seed/user-data
cp cloud-init/meta-data .ci-tmp/seed/meta-data
cp cloud-init/network-config.example .ci-tmp/seed/network-config
```

* **KVM/libvirt:**
  ```bash
  # [HOST] (для одной сетевой карты в сети default поправьте network-config:
  #  enp1s0 static 192.168.122.10/24, routes: [{to: default, via: 192.168.122.1}],
  #  nameservers: {addresses: [192.168.122.1]})
  wget https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img
  qemu-img create -f qcow2 -F qcow2 -b "$PWD/noble-server-cloudimg-amd64.img" obs-lab.qcow2 60G
  virt-install --name obs-lab --memory 8192 --vcpus 4 --import --os-variant ubuntu24.04 \
    --disk obs-lab.qcow2,format=qcow2 --network network=default --graphics none --noautoconsole \
    --cloud-init user-data=.ci-tmp/seed/user-data,meta-data=.ci-tmp/seed/meta-data,network-config=.ci-tmp/seed/network-config
  ```
* **VirtualBox + seed-ISO:** конвертируйте cloud image (`qemu-img convert -O vdi noble-server-cloudimg-amd64.img obs-lab.vdi && VBoxManage modifymedium disk obs-lab.vdi --resize 61440`), соберите ISO с меткой `cidata`: Linux — `cloud-localds --network-config=.ci-tmp/seed/network-config seed.iso .ci-tmp/seed/user-data .ci-tmp/seed/meta-data`, macOS — `hdiutil makehybrid -o seed.iso -hfs -joliet -iso -default-volume-name cidata .ci-tmp/seed`, и подключите `seed.iso` вторым DVD.
* **Multipass:** `multipass launch 24.04 --name obs-lab --cpus 4 --memory 8G --disk 60G --cloud-init .ci-tmp/seed/user-data` (IP выдаёт Multipass: `multipass info obs-lab` → впишите в `make.env`/`terraform.tfvars`).
* **Hyper-V / VMware / Proxmox:** аналогично — 2 адаптера (NAT + внутренний/host-only) либо Bridged со статикой; в Proxmox удобно использовать встроенный cloud-init (`qm set <id> --cicustom user=local:snippets/user-data`).

В варианте B пользователь `ops` с вашим ключом уже создан → в шаге 6.4 `BOOTSTRAP_USER=ops`.

### 6.3. [HOST] Проверка SSH

```bash
# [HOST] вариант A: пользователь установщика (пароль), вариант B: ops (ключ)
ssh labadmin@192.168.56.10 'hostnamectl --static; uname -r'
```

*Ожидаемый вывод:* имя хоста и ядро вида `6.8.0-xx-generic`.

### 6.4. [HOST] Первичная настройка VM (`vm-bootstrap.sh`)

```bash
# [HOST]
make bootstrap BOOTSTRAP_USER=labadmin     # вариант B: make bootstrap (BOOTSTRAP_USER=ops)
```

Скрипт копируется на VM и выполняется через `sudo` (спросит пароль `labadmin`). Он идемпотентен — повторный запуск безопасен. Параметры (переменные окружения скрипта): `OPS_USER`, `SSH_PORT`, `SUDO_NOPASSWD` (по умолчанию `true`), `SWAP_SIZE_GB=2`, `TIMEZONE=UTC`, `DOCKER_APT_VERSION` (закрепить версию Docker и `apt-mark hold`), `NTP_SERVERS`, `FAIL2BAN_IGNOREIP`.

*Ожидаемый вывод (при самостоятельном запуске пользователем), конец:*

```text
================ obs-lab bootstrap завершён ================
  Пользователь:     ops (группы: ops,sudo,sshusers,docker)
  IP-адреса VM:     10.0.2.15 192.168.56.10
  SSH:              порт 22, только ключи
  Docker:           29.x.x
  Compose:          2.x.x
  Каталог стенда:   /opt/observability
  Бэкапы:           /var/backups/obs-lab
  Время:            синхронизировано
Дальше на ХОСТЕ: make init && make apply && make sync && make up
```

Проверка с хоста (новая сессия — чтобы применилась группа `docker`):

```bash
# [HOST]
ssh -i ~/.ssh/obs-lab_ed25519 ops@192.168.56.10 'docker info --format "{{.ServerVersion}} {{.CgroupVersion}}"; sudo ufw status | head -n 8'
```

*Ожидаемый вывод:* `29.x.x 2`, `Status: active`, правила `22/tcp LIMIT`, `80/tcp`, `443/tcp`, `172.17.0.1 9100/tcp ALLOW 172.30.0.0/16`.

### 6.5. [HOST] Terraform: CA, секреты, сети/тома, передача на VM

Отредактируйте `terraform/terraform.tfvars` (минимум — `vm_host`, `allowed_cidrs`, `alerting_mode` и Telegram, см. 6.9). Токен можно не писать в файл: удалите строку `telegram_bot_token` из `terraform.tfvars` и `export TF_VAR_telegram_bot_token='123456:ABC...'` — значение из файла **перекрывает** переменную окружения (порядок приоритетов Terraform), и скопированная из примера строка молча отменила бы токен; `make doctor` об этом предупреждает.

```bash
# [HOST]
make init
make plan
make apply        # подтвердите 'yes'
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
Terraform has been successfully initialized!
...
Plan: 43 to add, 0 to change, 0 to destroy.
...
terraform_data.host_ready (remote-exec): == obs-lab: проверка готовности VM ==
terraform_data.host_ready (remote-exec): Docker Compose version v2.x.x
terraform_data.host_ready (remote-exec): OK: vCPU=4 RAM=7940MiB free=51G
...
terraform_data.push_generated (remote-exec): OK: артефакты переданы в /opt/observability
Apply complete! Resources: 43 added, 0 changed, 0 destroyed.

Outputs:
etc_hosts_line = "192.168.56.10 grafana.lab.local app.lab.local alerts.lab.local vm.lab.local logs.lab.local"
urls = { "alerts" = "https://alerts.lab.local/" ... }
```

Что появилось: на хосте `.generated/ca/ca.crt|ca.key`, `.generated/stack.env`, `.generated/vm/{tls,secrets,nginx}`; на VM — `/opt/observability/.env`, `/opt/observability/.generated/`, Docker-сети `obs_edge|obs_monitoring|obs_app|obs_dockerapi` и 9 томов `obs_*` (включая `obs_vt_data` для трейсов). Проверка: `ssh ops@192.168.56.10 'docker network ls --filter label=com.obs-lab.managed-by=terraform'`.

### 6.6. [HOST] Записи в `/etc/hosts`

```bash
# [HOST] Linux / macOS / WSL (в WSL правьте и hosts Windows, если браузер в Windows)
make hosts-line
sudo sh -c "echo '$(make -s hosts-line)' >> /etc/hosts"
getent hosts grafana.lab.local || dscacheutil -q host -a name grafana.lab.local
```

Windows (PowerShell от администратора):

```powershell
Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "192.168.56.10 grafana.lab.local app.lab.local alerts.lab.local vm.lab.local logs.lab.local"
ipconfig /flushdns
```

*Ожидаемый вывод:* `192.168.56.10   grafana.lab.local app.lab.local ...`. Про задержки резолва `.local` на macOS — Troubleshooting #3.

### 6.7. [HOST] Доверие к локальному Root CA («зелёный замок»)

Файл: `.generated/ca/ca.crt` (CN `Observability Lab Root CA (obs)`).

```bash
# Ubuntu/Debian/WSL
sudo cp .generated/ca/ca.crt /usr/local/share/ca-certificates/obs-lab-ca.crt && sudo update-ca-certificates
# Chrome/Chromium на Linux (своё хранилище NSS)
certutil -d sql:$HOME/.pki/nssdb -A -t "C,," -n "Obs Lab Root CA" -i .generated/ca/ca.crt
# Fedora/RHEL
sudo cp .generated/ca/ca.crt /etc/pki/ca-trust/source/anchors/obs-lab-ca.crt && sudo update-ca-trust
# macOS
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain .generated/ca/ca.crt
```

```powershell
# Windows (PowerShell от администратора; из WSL файл доступен как \\wsl$\Ubuntu\home\<you>\observability-lab\.generated\ca\ca.crt)
Import-Certificate -FilePath .\ca.crt -CertStoreLocation Cert:\LocalMachine\Root
```

Firefox: *Настройки → Приватность и защита → Сертификаты → Просмотр → Центры сертификации → Импорт* (или `security.enterprise_roots.enabled = true`). Проверка без браузера:

```bash
# [HOST]
curl -sS --cacert .generated/ca/ca.crt https://grafana.lab.local/api/health
openssl s_client -connect 192.168.56.10:443 -servername grafana.lab.local -CAfile .generated/ca/ca.crt </dev/null 2>/dev/null | grep -E 'Verify return code|subject='
```

*Ожидаемый вывод:* `{"database":"ok","version":"12.4.3",...}` и `Verify return code: 0 (ok)` (после шага 6.10).

### 6.8. [HOST] Режим алертинга

* `alerting_mode = "telegram"` — нужен шаг 6.9.
* `alerting_mode = "offline"` — Terraform пропишет `ALERTMANAGER_CONFIG=alertmanager.offline.yml` и `COMPOSE_PROFILES=offline` (запустится Mailpit). Письма: `https://alerts.lab.local/mailpit/`.

Переключение в любую сторону: правка tfvars → `make apply && make up`.

### 6.9. [HOST] Telegram-бот

1. В Telegram откройте **@BotFather** → `/newbot` → получите токен вида `123456789:AA...`.
2. Добавьте бота в группу (или напишите ему `/start` в личке) и отправьте любое сообщение.
3. Узнайте `chat_id`:
   ```bash
   # [HOST]
   curl -s "https://api.telegram.org/bot<ТОКЕН>/getUpdates" | jq '.result[].message.chat | {id, title, type}'
   ```
   *Ожидаемый вывод:* `{"id": -1001234567890, "title": "obs-lab alerts", "type": "supergroup"}` (у групп id отрицательный).
4. Пропишите в `terraform.tfvars` (`telegram_chat_id = "-100..."`) и токен — строкой `telegram_bot_token` или через `TF_VAR_telegram_bot_token` (тогда строки `telegram_bot_token` в файле быть не должно: она перекрывает окружение), затем `make apply && make restart SERVICE=alertmanager`.

### 6.10. [HOST] Синхронизация и запуск стека

```bash
# [HOST]
make sync          # rsync репозитория в /opt/observability (без .git, state, tfvars, .generated)
make pull          # (опционально) заранее скачать образы
make up            # docker compose up -d --build на VM + аннотация "deploy" в Grafana
```

*Ожидаемый вывод (при самостоятельном запуске пользователем), сокращённо:*

```text
 ✔ Container obs-init-volumes-1       Exited
 ✔ Container obs-victoriametrics-1    Healthy
 ✔ Container obs-alertmanager-1       Healthy
 ✔ Container obs-vmagent-1            Healthy
 ✔ Container obs-vmalert-1            Healthy
 ✔ Container obs-vmalert-logs-1       Healthy
 ✔ Container obs-victoriatraces-1     Healthy
 ✔ Container obs-postgres-1           Healthy
 ✔ Container obs-demo-app-1           Healthy
 ✔ Container obs-nginx-1              Started
 ...
NAME                    SERVICE           STATUS
obs-grafana-1           grafana           Up 40 seconds (healthy)
...
[10:20:41] Аннотация Grafana записана: make up: rev 1a2b3c4 by you | demo-app 1.0.0 [deploy obs-lab]
```

Первый запуск дольше: pull ~3–4 ГБ образов, сборка demo-app (с OpenTelemetry SDK), установка плагина VictoriaLogs в Grafana (нужен интернет при первом старте Grafana). Если Grafana ещё стартует, `annotate.sh` ждёт до 90 с и при неудаче лишь предупреждает — выкладка не падает.

### 6.11. [HOST] Проверка и вход в UI

```bash
# [HOST]
make verify
make passwords
```

*Ожидаемый вывод (при самостоятельном запуске пользователем), конец:*

```text
[10:42:12] 6/9 Трейсы (Alloy OTLP -> VictoriaTraces)
  PASS VictoriaTraces: сервис demo-app найден
  PASS логи demo-app с trace_id: 1460 за 5 минут (корреляция логи <-> трейсы)
[10:42:13] 7/9 Edge (nginx, TLS от локального CA, 192.168.56.10)
  PASS https://grafana.lab.local/api/health -> 200
  PASS https://grafana.lab.local/runbooks/README.md -> 200
  PASS https://app.lab.local/health -> 200
  PASS https://app.lab.local/admin/chaos -> 403
  PASS https://alerts.lab.local/ -> 401
  ...
[10:42:15] 9/9 Допущения: метрики, от которых зависят правила (WARN — правило молча мертво)
  PASS postgres_exporter отдаёт pg_stat_activity_max_tx_duration: рядов 1
  PASS vmagent отдаёт метрики лимитера scrape_series_*: рядов 1
  ...
ИТОГ: 85 PASS, 0 FAIL — стенд работоспособен
Grafana:    admin / <24 символа>
Basic Auth: obs-admin / <24 символа>
```

| URL | Что | Вход |
|-----|-----|------|
| https://grafana.lab.local/ | Grafana: папки Overview / Applications (RED, SLO) / Logs / Community; Explore → источник VictoriaTraces — трейсы | `admin` + пароль из `make passwords` |
| https://grafana.lab.local/runbooks/ | runbooks алертов (текст Markdown) | IP allowlist, без пароля |
| https://app.lab.local/docs | Swagger демо-приложения (`/health`, `/api/*`) | без авторизации (`/admin/*` закрыт) |
| https://alerts.lab.local/ | Alertmanager UI (alerts, silences) | Basic Auth `obs-admin` |
| https://alerts.lab.local/mailpit/ | Mailpit (только offline) | Basic Auth |
| https://vm.lab.local/vmui/ | VMUI: запросы MetricsQL, cardinality explorer | Basic Auth |
| https://vm.lab.local/vmalert/ | UI vmalert (группы, алерты) | Basic Auth |
| https://logs.lab.local/select/vmui/ | VictoriaLogs UI (LogsQL) | Basic Auth |

### 6.12. Дополнительно (рекомендуется)

```bash
# [HOST] community-дашборды grafana.com (Node Exporter Full, VictoriaMetrics, vmagent, vmalert,
#        VictoriaLogs, PostgreSQL, Blackbox, cAdvisor, Alertmanager) — ревизии фиксируются в dashboards.lock
make dashboards && make sync
# [HOST] пример ролей/прав Grafana: команды SRE/Developers, пользователи sre (Editor) и dev (Viewer)
make grafana-rbac
# [HOST] ежедневный бэкап в 03:30 + проверка свежего бэкапа восстановлением (systemd timer на VM)
make backup-timer-install
# [HOST] тесты правил, маршрутов и Terraform (нужен Docker; иначе make lint-vm включает их же)
make test
# [HOST] хуки перед коммитом (опционально)
pip install pre-commit && pre-commit install
```

*Ожидаемый вывод:* `OK   1860 rev 4x -> Community/node-exporter-full.json` …; для RBAC — `Новый пользователь dev / пароль: ...` и `PASS Папка 'Applications': SRE=Admin, Developers=Edit`; для таймера — строка `NEXT ... obs-backup.timer obs-backup.service`.

---

## 7. Проверка и сценарии тестирования

Все сценарии ограничены по времени и снимаются по `Ctrl+C` (trap). Сценарии с алертом **замеряют время обнаружения** по этапам и сравнивают его с моделью и бюджетом из `tests/e2e/scenarios.txt` (раздел 2.9); длительности по умолчанию не меньше бюджета — иначе алерт не успеет. «Когда» — граница модели «без окна» + накопление окна при силе сбоя сценария.

| # | Сценарий | Команда `[HOST]` | Ожидаемый алерт | Когда (бюджет замера) |
|---|----------|------------------|-----------------|-------|
| 1 | Все `/health` и `up == 1` | `make chaos-health` (= `make verify`) | — | сразу |
| 2a | Перегрузка CPU (busy-loop на все vCPU) | `make chaos-cpu` (840 с) | `HostHighCpuUsage` (warning) | ≤ 13 мин (780 с): окно 5m + `for: 5m` |
| 2b | Заполнение диска временным файлом до 90 % (оставляет ≥ 2 ГиБ, удаляется автоматически) | `make chaos-disk ARGS="90 540"` | `HostDiskSpaceLow` (warning) | ≤ 8,5 мин (510 с) |
| 3a | Падение контейнера приложения | `make chaos-app-down ARGS=180` | `DemoAppDown` (critical); `EndpointDown{service="demo-app"}` подавлен inhibit | ≤ 3 мин (180 с) |
| 3b | Всплеск 5xx (chaos-режим, 50 %) | `make chaos-errors ARGS="420 0.5"` | `DemoAppHigh5xxRate` warning → critical (critical гасит warning) | ≤ 6 мин (360 с) |
| 3c | Рост задержки (+800 мс) | `make chaos-latency ARGS="600 800"` | `DemoAppHighLatencyP95` | ≤ 9 мин (540 с) |
| 3d | Длительные 5xx — сжигание error budget | `make chaos-slo ARGS="900 0.5"` | `SLOErrorBudgetBurnPage{slo="demo-app-availability"}` (critical) | ≤ 15 мин (900 с): 1h-окно доходит до порога за ~518 с |
| 4 | Доставка vmalert → Alertmanager → Telegram/Mailpit + resolved | `make chaos-alert` | `ChaosE2ETest` FIRING → RESOLVED | ≤ 2 мин (120 с): чистая задержка конвейера |
| 5 | Корреляция логов по `request_id` и переход к трейсу | `make chaos-correlation` | — | ~20 с |
| 6 | Перебор SSH (алерт по **логам**) | `make chaos-ssh ARGS=15` | `SSHBruteForceDetected{ip="127.0.0.1"}` (warning) | ≤ 5 мин (300 с) |
| 7 | Взрыв кардинальности demo-app (5000 синтетических рядов) | `make chaos-cardinality ARGS="300 5000"` | `ScrapeTargetSeriesLimitExceeded{job="demo-app"}` (warning) | ≤ 4 мин (240 с) |
| 8 | Перебор пароля Basic Auth на edge (алерт по **логам** nginx) | `make chaos-basic-auth ARGS=30` | `EdgeBasicAuthBruteForce{remote_addr="…"}` (warning) | ≤ 4 мин (240 с) |

### 7.1. Сценарий 2: CPU и диск

*Ожидаемый вывод `make chaos-cpu` (при самостоятельном запуске пользователем):*

```text
[11:00:00] CPU: 4 busy-loop на 840s. Ожидается HostHighCpuUsage (>85% по окну 5m, for 5m).
[11:00:00] Замер обнаружения: HostHighCpuUsage; бюджет 780 с; модель: ≤ 465 с без окна, ≤ 765 с с окном
    11:00:30  метрика=0.231  HostHighCpuUsage=
    11:02:30  метрика=0.598  HostHighCpuUsage=
    11:05:00  метрика=0.912  HostHighCpuUsage=pending
    ...
    11:10:30  метрика=0.998  HostHighCpuUsage=firing
    ...
[11:14:31] Время обнаружения: cpu -> HostHighCpuUsage (t0 = 11:00:00, канал telegram)
      этап           от t0, с   этап, с  модель, с   ручка конфигурации
      сигнал               16        16       ≤ 30   scrape_interval 15s job - (rate/irate — 2 сэмпла)
      pending             304       288      ≤ 420   записи 60s + evalDelay 30s + такт 30s + окно 300s
      firing              604       300      ≤ 306   for 300s (с округлением до такта) + шаг опроса
      уведомление         636        32       ≤ 40   group_wait 30s (severity="warning") + отправка
  OK итого 636 с из бюджета 780 с
[11:14:31] Замер записан: /home/ops/.local/state/obs-lab/detection-history.tsv; метрики obs_detection_* (textfile, видны через ~15 с)
[11:14:31] CPU-нагрузка снята
```

Метрика — `rate` по 5-минутному окну, поэтому растёт плавно: 85 % при полной нагрузке достигается только через ~255 с, и лишь затем начинается `for: 5m`. До v1.2 сценарий держал нагрузку 420 с и алерт не мог успеть — это показала модель (раздел 2.9). Параллельно смотрите дашборд **Lab Overview** (CPU, Firing alerts) и Telegram. RESOLVED придёт через 1–3 минуты после снятия нагрузки: окно «остывает» ниже 85 % за ~45 с плюс такты оценки.

### 7.2. Сценарий 3: падение приложения и всплеск 5xx

```text
[11:10:00] Останавливаю demo-app на 180s. Ожидается DemoAppDown (critical);
    11:11:30  метрика=0.000  DemoAppDown=firing
  PASS DemoAppDown resolved
```

В Alertmanager (`https://alerts.lab.local/#/alerts`, фильтр `service="demo-app"`) видно: `DemoAppDown` активен, а `EndpointDown`/`DemoAppHigh5xxRate` для `service="demo-app"` — *inhibited*. Для 5xx: панель **Demo App — RED → 5xx ratio** краснеет, аннотация «chaos mode» отмечает интервал.

### 7.3. Сценарий 4: сквозная доставка алерта и resolved

Механика: скрипт каждые 10 с пишет в VictoriaMetrics ряд `obs_chaos_e2e_trigger{test_id="e2e-<ts>"} 1` (import API, изнутри сети), правило `ChaosE2ETest` (группа с интервалом 15 с) срабатывает, Alertmanager отправляет уведомление по отдельному маршруту (`group_wait 5s`, `group_interval 15s`); затем пишется `0` → vmalert шлёт resolved → Alertmanager отправляет RESOLVED.

*Ожидаемый вывод (telegram, при самостоятельном запуске пользователем):*

```text
[12:00:00] Сквозной тест доставки: test_id=e2e-1766145600, канал=telegram
  PASS vmalert: ChaosE2ETest firing
  PASS Alertmanager получил алерт
  PASS Telegram: Alertmanager отправил уведомление (+1)
[12:00:41] Снимаю триггер -> ожидаем RESOLVED
  PASS vmalert: алерт больше не firing
  PASS Telegram: отправлено уведомление RESOLVED (+2)
[12:01:20] Проверьте чат Telegram: два сообщения ChaosE2ETest (FIRING и RESOLVED) с test_id=e2e-1766145600
```

В режиме offline проверка идёт через API Mailpit (`/mailpit/api/v1/search`): письма `[FIRING:1] ChaosE2ETest ...` и `[RESOLVED] ChaosE2ETest ...`. Сообщение в Telegram содержит severity, summary/description, `instance`/`service`, время, краткий runbook и ссылки *Runbook* (`grafana.lab.local/runbooks/ChaosE2ETest.md`), *Dashboard* (Grafana), *Source* (Grafana Explore с выражением правила) и *Silence* (Alertmanager). В группе показываются первые 10 алертов — длинные сообщения не упираются в лимит Telegram 4096 символов.

### 7.4. Сценарий 5: корреляция по `request_id` в Grafana

Цепочка: клиент → nginx (принимает `X-Request-ID` или генерирует `$request_id`, пишет его в JSON access-лог и передаёт upstream) → demo-app (берёт тот же ID, пишет в каждую JSON-строку лога и возвращает в заголовке `X-Request-ID`) → Alloy → VictoriaLogs (JSON разбирается в поля, `request_id` — отдельное поле).

```bash
# [HOST]
make chaos-correlation
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[12:10:00] Запрос через nginx (TLS) с X-Request-ID: corr-1766146200-21345 -> /api/error?code=500
[12:10:00] Ответ: HTTP 500. Жду доставки логов (Alloy -> VictoriaLogs)...
    2026-12-19T12:10:00.412Z  demo-app  [warn]  status=-  synthetic error requested
    2026-12-19T12:10:00.413Z  demo-app  [error]  status=500  request completed
    2026-12-19T12:10:00.414Z  nginx  [error]  status=500  GET app.lab.local/api/error?code=500 -> 500
  PASS найдено записей: 3 (ожидается >= 2: nginx и demo-app)
```

Вручную в Grafana:

1. Откройте **Logs → Logs Explorer**, вставьте ID в переменную `request_id` — нижняя панель покажет все записи nginx и demo-app по запросу в хронологическом порядке.
2. Или **Explore → VictoriaLogs**, запрос LogsQL `request_id:="corr-1766146200-21345"` (сузьте время до ±5 минут).
3. Найти ID «от симптома»: на дашборде **Demo App — RED** в панели *errors & warnings* раскройте строку лога → поле `request_id` → скопируйте.
4. Любой ваш запрос: `curl -si --cacert .generated/ca/ca.crt https://app.lab.local/api/items | grep -i -E 'x-request-id|x-trace-id'`.
5. **К трейсу:** у записи demo-app раскройте детали → поле `trace_id` → кнопка **«Открыть трейс»**: VictoriaTraces покажет серверный спан `GET /api/error` (статус ERROR) — см. 7.8.

### 7.5. Полезные запросы

| Задача | Запрос |
|--------|--------|
| Цели, которые не отвечают | `up == 0` |
| Топ-5 контейнеров по памяти | `topk(5, service:container_memory_working_set:bytes)` |
| RPS / 5xx / p95 приложения | `job:http_requests:rate5m`, `job:http_requests_5xx:ratio_rate5m`, `job:http_request_duration_seconds:p95_5m` |
| Дней до истечения сертификата | `instance:probe_ssl_cert_expiry:days` |
| Буфер vmagent | `sum(vm_persistentqueue_bytes_pending)` |
| Активные алерты (из vmalert) | `ALERTS{alertstate="firing"}` |
| Ошибки демо-приложения (LogsQL) | `{service="demo-app", detected_level="error"}` |
| Медленные запросы (LogsQL) | `{service="demo-app"} duration_ms:>500 \| sort by (duration_ms desc) \| limit 20` |
| 5xx на edge (LogsQL) | `{service="nginx"} status:>=500` |
| SSH-входы на VM (LogsQL) | `{job="systemd-journal", unit="ssh.service"} "Accepted"` (в OpenSSH ≥ 9.8 пишет `sshd-session`, поэтому фильтр по юниту) |
| Объём логов по сервисам (LogsQL) | `_time:1h \| stats by (service) count() rows \| sort by (rows desc)` |
| SLI, burn rate, остаток бюджета | `slo:sli_error:ratio_rate1h`, `slo:burn_rate:ratio_rate1h`, `slo:error_budget_remaining:ratio` |
| Метрики из логов (vmalert-logs) | `sum by (detected_level) (logs:entries_by_level:count1m)`, `sum(logs:ssh_auth_failures:count1m)` |
| Логи одного трейса (LogsQL) | `trace_id:="<32 hex>"` |
| Медленные спаны БД (Explore → VictoriaTraces) | Search: Service `demo-app`, Operation `select_items demo`, Min duration `100ms` |


### 7.6. Сценарий 3d: SLO и error budget

SLO описаны в `configs/vmalert/rules/slo-demo-app.yml`, дашборд — **Applications → Demo App — SLO & error budget**:

| SLO | SLI (хорошие события / все) | Цель, 30 дней | Бюджет |
|-----|------------------------------|---------------|--------|
| `demo-app-availability` | ответы Items API (`/api/items*`) без 5xx | 99.5% | 0.5% |
| `demo-app-latency` | ответы Items API быстрее 250 мс (`le="0.25"`) | 99% | 1% |

Синтетические `/api/error`, `/api/slow`, `/api/cpu` в SLI не входят: их «плохое» поведение задано генератором трафика и съело бы бюджет без всякой аварии. **Burn rate** — во сколько раз быстрее допустимого тратится бюджет (1 — ровно за 30 дней). Алерты multi-window multi-burn-rate (SRE Workbook):

| Алерт | Длинное & короткое окно | Порог burn rate | Сколько бюджета сгорит | Severity |
|-------|-------------------------|-----------------|------------------------|----------|
| `SLOErrorBudgetBurnPage` | 1h & 5m | 14.4 | 2% за час | critical |
| `SLOErrorBudgetBurnPage` | 6h & 30m | 6 | 5% за 6 часов | critical |
| `SLOErrorBudgetBurnTicket` | 1d & 2h | 3 | 10% за сутки | warning |
| `SLOErrorBudgetBurnTicket` | 3d & 6h | 1 | 10% за 3 дня | warning |

Короткое окно нужно, чтобы алерт **гас** вскоре после устранения проблемы, а не висел час. Сравните со симптомным `DemoAppHigh5xxRate` (порог 5%, окно 5 минут): он срабатывает быстрее, но не знает про цель и бюджет.

```bash
# [HOST]
make chaos-slo ARGS="900 0.5"
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[13:00:00] SLO burn: доля ошибок 0.5 на 900s. Burn rate 1h доступности вырастет выше 14.4;
[13:00:00] SLOErrorBudgetBurnPage (critical) ожидается примерно через 10-15 минут (окна 1h и 5m + for 2m).
    13:00:30  метрика=0.417  SLOErrorBudgetBurnPage=
    13:05:30  метрика=9.167  SLOErrorBudgetBurnPage=
    13:09:00  метрика=15.000  SLOErrorBudgetBurnPage=pending
    13:11:00  метрика=18.333  SLOErrorBudgetBurnPage=firing
    ...
[13:15:00] Остаток бюджета (30d): 47.9%
```

Пример — для стенда с двухдневной историей. На молодом стенде остаток может уйти в минус: окно «30 дней» пока содержит только часы истории, и 15 минут с 50% ошибок многократно превышают допустимые 0.5% — это честная математика. На стенде с месячной историей тот же эксперимент съест около 3.5% бюджета. Тесты правил SLO — `tests/vmalert/slo.test.yml`.

### 7.7. Сценарии 6 и 8: алерты по логам — перебор SSH и пароля на edge

О неудачных входах SSH нет ни одной метрики — только строки журнала. Правило `SSHBruteForceDetected` (`configs/vmalert/rules-logs/logs-alerts.yml`) выполняет **vmalert-logs** на LogsQL:

```text
{job="systemd-journal", unit="ssh.service"} ("Invalid user" or "Failed password" or "Failed publickey")
  | extract "from <ip> port " | filter ip:* | stats by (ip) count() as failures | filter failures:>=10
```

```bash
# [HOST]
make chaos-ssh ARGS=15
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[13:20:00] SSH: 15 входов несуществующим пользователем на 127.0.0.1:22.
[13:20:00] Безопасно: fail2ban не банит 127.0.0.0/8 (ignoreip), ufw не ограничивает loopback.
[13:20:06] Попытки отправлены. Жду доставки journald -> Alloy -> VictoriaLogs...
[13:20:26] VictoriaLogs: записей "Invalid user" за 5 минут: 15
  PASS vmalert-logs: SSHBruteForceDetected firing
```

В уведомлении метка `ip="127.0.0.1"`, ссылка *Source* открывает Grafana Explore с этим LogsQL-запросом. Метрики «из логов» (recording-правила vmalert-logs) — на дашборде **Logs Explorer**, панели внизу: записи по уровням, ответы nginx по статусам, неудачные входы SSH.

**Сценарий 8 — перебор пароля на edge.** `EdgeBasicAuthBruteForce` считает ответы 401 в access-логе nginx по адресу клиента: `{service="nginx"} status:=401 | stats by (remote_addr) count() as failures | filter failures:>=20`. Basic Auth закрывает `alerts.`, `vm.` и `logs.`; неверный пароль в `/login` Grafana тоже отвечает 401 и попадает сюда же. `make chaos-basic-auth` шлёт 30 запросов с неверным паролем с самой VM (её адрес в allowlist, fail2ban на nginx не настроен) — порог 20 набирается за секунду, поэтому накопления окна нет и бюджет 240 с.

```bash
# [HOST]
make chaos-basic-auth ARGS=30
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[13:40:00] Basic Auth: 30 запросов с неверным паролем к https://alerts.lab.local/ (через 192.168.56.10).
[13:40:01] Запросы отправлены. Жду доставки docker -> Alloy -> VictoriaLogs...
[13:40:16] VictoriaLogs: ответов 401 за 5 минут: 30
  PASS vmalert-logs: EdgeBasicAuthBruteForce firing
```

Ещё два алерта по логам безопасно не имитировать, поэтому у них нет сценария (уровень покрытия — none, честно): `SSHLoginFromPublicAddress` — успешный вход SSH с IPv4 вне частных сетей и CGNAT (входы `make` с хоста из host-only сети его не трогают) и `SudoAuthFailure` — неверный пароль sudo или «NOT in sudoers».

### 7.8. Трейсы: от лога к трейсу и обратно

1. **Grafana → Explore → VictoriaTraces → Search**: Service `demo-app` → Run query. Список трейсов; откройте любой `GET /api/items`.
2. В трейсе: серверный спан FastAPI (`http.route`, `http.response.status_code`, `app.request_id`), под ним клиентский спан PostgreSQL `select_items demo` (`db.system.name=postgresql`, `db.query.text`, `db.response.returned_rows`) и служебные спаны ASGI `http send`.
3. Кнопка **Logs** у спана → VictoriaLogs с запросом `trace_id:="<id>"`: JSON-логи demo-app этого запроса (у записей есть `trace_id` и `span_id`).
4. Обратно: в **Logs Explorer** у записи demo-app поле `trace_id` → **«Открыть трейс»**.
5. На **Demo App — RED** внизу — таблицы «Последние трейсы» и «Медленные трейсы (> 250 мс)»: кандидаты на нарушение SLO задержки. Во время `make chaos-latency` в медленных трейсах видно, что время уходит в обработчик, а не в БД.

Ограничения стенда: nginx не создаёт спанов (корень трейса — demo-app; расширение — `ngx_otel_module`, см. раздел 10.3), `traffic-gen` не передаёт `traceparent`, поэтому каждый запрос — отдельный трейс. Связка с edge — через `request_id`.

### 7.9. Обслуживание: тишина, режим работ, аннотации деплоя

```bash
# [HOST]
make silence ALERT=HostHighCpuUsage DURATION=30m COMMENT="нагрузочный тест"
make silences
make unsilence ID=<id из make silences>
make maintenance-on DURATION=2h COMMENT="обновление VictoriaMetrics"   # тишина для всех, кроме heartbeat
make maintenance-off
make annotate TEXT="ручная аннотация: смена retention"                 # метка на дашбордах
```

*Ожидаемый вывод `make maintenance-on` (при самостоятельном запуске пользователем):*

```text
[14:00:00] Режим обслуживания включён на 2h: silence 3f5c2a9e-... (все алерты, кроме Watchdog/LogsWatchdog)
[14:00:00] Выключить досрочно: make maintenance-off
```

`make up` сам ставит аннотацию с тегом `deploy` (ревизия git хоста, автор, версия demo-app) — на дашбордах Overview, RED и SLO она видна синей вертикальной меткой: удобно сопоставлять всплески с выкладками.

### 7.10. Сценарий 7: взрыв кардинальности

```bash
# [HOST] 5 минут demo-app отдаёт 5000 рядов app_chaos_cardinality_series{series_id="s00000".."s04999"}
make chaos-cardinality ARGS="300 5000"
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[15:00:00] Взрыв кардинальности: demo-app отдаст 5000 синтетических рядов app_chaos_cardinality_series{series_id} на 300s.
[15:00:00] vmagent примет ряды только до series_limit=2000 для target, остальные отбросит.
[15:00:00] Ожидается ScrapeTargetSeriesLimitExceeded (warning) через ~1-2 минуты; TSDB при этом не раздувается.
{"active":false,"error_rate":0.0,"extra_latency_ms":0,"seconds_left":0,"cardinality_series":5000,"cardinality_seconds_left":300}
    15:00:30  метрика=3412.000  ScrapeTargetSeriesLimitExceeded=pending
    15:01:00  метрика=3412.000  ScrapeTargetSeriesLimitExceeded=firing
    ...
[15:05:00] Принято рядов app_chaos_cardinality_series: 1588 из 5000.
[15:05:01] Синтетические ряды убраны из /metrics demo-app.
[15:05:12] vmagent перезапущен: счётчики series_limit сброшены (дисковый буфер сохранён).
```

Что посмотреть: запрос `scrape_series_current{job="demo-app"}` упирается в `scrape_series_limit` (2000), `scrape_series_limit_samples_dropped` ≈ 5000 − 1588 ≈ 3400 за scrape; в VMUI → Cardinality explorer видно, что `app_chaos_cardinality_series` ограничена ~1600 рядами. Точные числа зависят от того, сколько собственных рядов demo-app успел отдать. После сценария vmagent перезапускается, иначе принятые синтетические ряды занимали бы квоту target до суточного сброса лимитера. Ряды автоматически исчезают из `/metrics` и без скрипта — по истечении `duration_s`.

### 7.11. Журнал замеров, покрытие правил и «кладбище алертов»

```bash
make detection-report        # [HOST] последние замеры и сводка по сценариям
make detection-model         # [HOST] модель: граница и ручки для каждого алерта
make coverage                # [HOST] покрытие правил unit-тестами и e2e-сценариями
make alert-graveyard DAYS=30 # [HOST] не срабатывали 30 дней и ничем не проверены
```

*Ожидаемый вывод `make detection-report` (при самостоятельном запуске пользователем, после нескольких сценариев):*

```text
[15:20:00] По сценариям: прогонов, в бюджете, медиана и худшее время до уведомления:
    app-down     прогонов   3   в бюджете   3 (100%)   медиана   118 с   худшее   124 с   бюджет 180 с
    cpu          прогонов   1   в бюджете   1 (100%)   медиана   636 с   худшее   636 с   бюджет 780 с
    errors       прогонов   2   в бюджете   1 ( 50%)   медиана 336.5 с   худшее   371 с   бюджет 360 с
```

Прогон `errors` вне бюджета — повод открыть вывод сценария: строка с «!» показывает этап и ручку, которая его определяет (например, рост `group_wait` или длинный `scrape_interval` после правки). Число становится регрессионным тестом конфигурации наблюдаемости, а не прогнозом «ждите минут пять».

---

## 8. Бэкап, восстановление и Disaster Recovery

### 8.1. Что и как бэкапится (`scripts/backup.sh`, выполняется на VM)

| Компонент | Способ | Консистентность |
|-----------|--------|-----------------|
| VictoriaMetrics | `vmbackup` (утилита из того же релиза) через `-snapshot.createURL` | мгновенный снапшот TSDB |
| PostgreSQL `demo` | `pg_dump -Fc` (+ `pg_dumpall --globals-only` без паролей — справочно) | транзакционный дамп |
| Grafana | `tar` тома `grafana_data` при `docker compose pause grafana` | файлы на паузе |
| Alertmanager | `tar` тома (silences, notification log) | — |
| Конфигурация и CA | `config.tar.gz`: `.env`, `.generated` (TLS, `ca.crt`; секреты — только с `BACKUP_INCLUDE_SECRETS=true`), `configs`, compose, app, scripts | — |
| VictoriaLogs, VictoriaTraces | **не бэкапятся** (логи и трейсы эфемерны в пределах retention) — осознанное решение, см. раздел 10 и ADR-0005 | — |

Каждый бэкап — каталог `${BACKUP_ROOT}/<UTC-timestamp>/` с `MANIFEST.txt` и `SHA256SUMS`; ротация старше `BACKUP_RETENTION_DAYS`; метрики `obs_backup_*` для node_exporter (алерты `BackupFailed`, `BackupTooOld`); при `enable_minio=true` — копия в `s3://obs-backups/<timestamp>/` (rclone) с той же ротацией. По таймеру сразу после бэкапа выполняется **проверка восстановлением** (`ExecStartPost` → `scripts/backup-verify.sh`, раздел 8.5).

```bash
# [HOST]
make backup                 # разовый бэкап
make backup-list            # список на VM
make backup-pull            # rsync всех бэкапов VM -> ./backups/vm/
make backup-host-secrets    # архив .generated/ca + terraform.tfstate + tfvars -> ./backups/host/ (зашифруйте!)
make backup-timer-install   # systemd timer 03:30 ежедневно (Persistent=true)
make backup-offsite         # копия вне VM: pull + SHA256 на хосте + ротация + отметка на VM (8.6)
make backup-offsite-schedule  # то же ежедневно в 05:15 по времени хоста (systemd --user / launchd / cron)
```

*Ожидаемый вывод `make backup` (при самостоятельном запуске пользователем):*

```text
[03:30:02] Бэкап 20261219T033002Z -> /var/backups/obs-lab/20261219T033002Z
[03:30:02] 1/6 VictoriaMetrics (vmbackup)
{"level":"info",...,"msg":"backup succeeded; srcPath=/storage/snapshots/..., dst=fs:///backups/20261219T033002Z/victoriametrics, ..."}
[03:30:09] 2/6 PostgreSQL (pg_dump -Fc demo)
[03:30:10] 3/6 Grafana data volume
[03:30:11] 4/6 Alertmanager data volume
[03:30:12] 5/6 Конфигурация и сертификаты
[03:30:13] 6/6 Ротация (старше 7 дн.)
[03:30:13] Бэкап 20261219T033002Z завершён успешно за 11s, размер 46M
```

### 8.2. Локальный S3 (MinIO, профиль `backup-s3`) и remote state Terraform

```bash
# [HOST] terraform.tfvars: enable_minio = true
make apply && make sync && make up     # первая сборка MinIO из исходников — несколько минут
make backup                            # бэкап уйдёт и локально, и в MinIO
make tunnel-minio                      # в другом терминале: S3 API http://127.0.0.1:9000, веб-консоль :9001
# Веб-консоль Community Edition — обозреватель бакетов и объектов; пользователи,
# политики и ключи доступа — через CLI: docker compose exec minio mc admin ...
```

Перевод state Terraform в MinIO — пошагово описан в комментариях `terraform/backend.tf` (бакет `tfstate` создаёт `minio-init`; затем `terraform init -migrate-state`).

### 8.3. Восстановление на той же VM

```bash
# [HOST]
make backup-list
make restore BACKUP=20261219T033002Z                     # всё: vm,pg,grafana,alertmanager (спросит подтверждение)
make restore BACKUP=20261219T033002Z ARGS="--only pg --yes"
make restore BACKUP=20261219T033002Z ARGS="--from-s3"   # сначала скачать из MinIO
make verify
```

Порядок внутри: `sha256sum -c` → подтверждение (`restore`) → остановка писателей → `vmrestore` / `pg_restore --clean --if-exists` / распаковка томов → запуск. После восстановления Grafana действует пароль admin **из бэкапа**; вернуть текущий: `make grafana-reset-admin`.

### 8.4. Disaster Recovery: полная потеря VM (или откат/потеря снапшота)

Предпосылки: на хосте есть проверенная копия `backups/vm/<ts>/` (`make backup-offsite`, раздел 8.6; `make backup-pull` копирует без проверки), а также `terraform.tfstate` (или архив `make backup-host-secrets`). MinIO живёт на той же VM и при её потере погибает вместе с ней.

1. **[HOST]** Создайте чистую VM с тем же IP (раздел 6.2) и выполните `make bootstrap`.
2. **[HOST]** Если VM пересоздана с тем же IP — удалите старый host key: `ssh-keygen -R 192.168.56.10`.
3. **[HOST]** Восстановите state/CA при необходимости: `tar -xzf backups/host/obs-lab-host-secrets-<ts>.tar.gz` в корне репозитория.
4. **[HOST]** `make repush` — это `terraform apply` с `-replace` для `terraform_data.host_ready` и `terraform_data.push_generated`: их триггеры не изменились, а VM новая, поэтому проверку и передачу артефактов нужно форсировать. Сети и **пустые** тома Terraform пересоздаст сам (при refresh обнаружит, что их нет). Секреты и сертификаты — прежние из state (CA тот же, доверие в браузере сохраняется). Если state потерян, обычный `make apply` создаст новый CA и секреты — тогда повторите шаг 6.7.
5. **[HOST]** `make sync && make up` — стек поднимется с пустыми данными; PostgreSQL инициализируется со схемой и ролями из `initdb/`.
6. **[HOST]** Верните бэкап на VM: `make backup-push BACKUP=<ts>`.
7. **[HOST]** `make restore BACKUP=<ts> ARGS="--yes"` и `make verify`.
8. **[HOST]** `make backup-timer-install`, при необходимости `make grafana-reset-admin`.

Целевые показатели для стенда: RPO ≤ 24 ч при сбое данных на живой VM (ежедневный бэкап; чаще — правкой `OnCalendar`); RPO при потере VM целиком — возраст самой свежей копии вне VM: при ежедневном расписании `backup-offsite` до ~26 ч, алерт `BackupOffsiteTooOld` — при 50 ч. RTO ≈ 20–30 минут (большая часть — bootstrap и pull образов).

### 8.5. Проверка бэкапа восстановлением (`make backup-verify`)

Бэкап, который ни разу не восстанавливали, — гипотеза. `scripts/backup-verify.sh` проверяет последний (или указанный) бэкап, **ничего не меняя в работающем стенде**:

1. `sha256sum -c SHA256SUMS` — целостность всех файлов;
2. маркер `victoriametrics/backup_complete.ignore` — vmbackup завершился;
3. дамп PostgreSQL восстанавливается во **временный** контейнер `postgres` того же образа (`--network none`, данные в tmpfs, `pg_restore --exit-on-error`), затем `SELECT count(*) FROM items`;
4. архивы Grafana/Alertmanager/конфигурации читаются (`tar -t`), `grafana.db` на месте.

Результат пишется в метрики `obs_backup_verify_*` (textfile collector) → алерт `BackupVerifyFailed`. Таймер `obs-backup.timer` запускает проверку автоматически после каждого бэкапа.

```bash
# [HOST]
make backup-verify                          # последний бэкап
make backup-verify BACKUP=20261219T033002Z  # конкретный
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[03:31:02] Проверка бэкапа /var/backups/obs-lab/20261219T033002Z
  PASS SHA256SUMS: все файлы совпадают
  PASS VictoriaMetrics: vmbackup завершён (backup_complete.ignore)
[03:31:09]   восстановлено строк в items: 2468
  PASS PostgreSQL: дамп восстанавливается (временный postgres:17.9-alpine, --network none)
  PASS Grafana: архив читается и содержит grafana.db
  PASS Alertmanager: архив читается
  PASS Конфигурация: архив читается и содержит docker-compose.yml

[03:31:10] Бэкап 20261219T033002Z пригоден для восстановления
```

### 8.6. Копии вне VM (`make backup-offsite`, v1.4)

Бэкап на диске VM и в её MinIO не переживает потерю самой VM. `scripts/backup-offsite.sh` на **хосте** делает четыре шага: rsync бэкапов с VM в `./backups/vm/`, проверку `SHA256SUMS` самого свежего завершённого бэкапа **уже на хосте**, ротацию (оставляет `OFFSITE_KEEP=14` — не меньше, чем хранит VM, иначе rsync будет докачивать удалённое) и отметку на VM — метрики `obs_backup_offsite_*` в textfile node_exporter. Отметка ставится только после успешной проверки: битая копия не «освежает» RPO. По отметке работает алерт `BackupOffsiteTooOld` (> 50 ч); пока копий вне VM не было, он молчит, а `make verify` и `make doctor` предупреждают.

```bash
# [HOST]
make backup-offsite                      # разово
make backup-offsite-schedule ARGS=--print  # показать, что будет установлено
make backup-offsite-schedule             # Linux: systemd --user (+ loginctl enable-linger), macOS: launchd, иначе — строка cron
```

Для расписания SSH-ключ должен работать без вопросов (BatchMode): ключ без passphrase или ssh-agent/Keychain. Копия на хосте **не зашифрована** (внутри `.env`, с `BACKUP_INCLUDE_SECRETS=true` — и секреты): каталог создаётся с правами 700, шифрование — пункт 10.2.

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
[05:15:03] 1/4 rsync ops@192.168.56.10:/var/backups/obs-lab/ -> backups/vm/
[05:15:09] 2/4 SHA256SUMS 20261220T033105Z — проверка уже на хосте
[05:15:10] 3/4 Ротация на хосте: оставить 14 последних
[05:15:10] 4/4 Отметка на VM: obs_backup_offsite_* (алерт BackupOffsiteTooOld)
[05:15:11] отметка записана: самая свежая проверенная копия вне VM — 20261220T033105Z
[05:15:11] Готово: вне VM 7 бэкап(ов), самый свежий проверенный — 20261220T033105Z (46M)
```

---

## 9. Runbook / Troubleshooting

Общий порядок диагностики: `make status` → `make verify` → `make logs SERVICE=<имя>` → Grafana *Logs Explorer* → `up == 0` в VMUI.

### 9.0. Runbooks алертов

Для **каждого** алерта есть runbook `docs/runbooks/<Алерт>.md` (индекс — [`docs/runbooks/README.md`](docs/runbooks/README.md)): что значит, влияние, команды диагностики с пометками `[VM]`/`[HOST]`, устранение, связанные алерты. Ссылка приходит в уведомлении (аннотация `runbook_url`), в браузере — `https://grafana.lab.local/runbooks/`. Соответствие «алерт ↔ runbook» проверяет `scripts/readme-sync.sh` (таблица «Алерты … и runbooks» в разделе 15). Ниже — проблемы самого стенда, которые не сводятся к одному алерту.

### 9.1. Рассинхрон времени после паузы/снапшота VM

**Симптомы:** `HostClockSkew`/`HostClockNotSynchronising`, «дыры» и точки «из будущего» на графиках, TLS-ошибки `certificate is not yet valid`, сбои Telegram API.
```bash
# [VM]
chronyc tracking | grep -E 'System time|Leap status'
timedatectl show -p NTPSynchronized
```
**Фикс:** `sudo chronyc makestep` (bootstrap уже ставит `makestep 1.0 -1` — шаговая коррекция при любом скачке). Включите синхронизацию времени гипервизора (VirtualBox Guest Additions, Hyper-V Integration Services «Time synchronization», VMware Tools). В офлайне — локальный NTP-сервер: `NTP_SERVERS="192.168.56.1" make bootstrap`.

### 9.2. Недоверенный CA / `NET::ERR_CERT_AUTHORITY_INVALID`

```bash
# [HOST]
openssl s_client -connect 192.168.56.10:443 -servername grafana.lab.local -CAfile .generated/ca/ca.crt </dev/null 2>/dev/null | grep 'Verify return code'
openssl x509 -in .generated/ca/ca.crt -noout -subject -fingerprint -sha256
```
**Фикс:** импортируйте `.generated/ca/ca.crt` в нужное хранилище (раздел 6.7: системное, NSS для Chrome на Linux, Firefox отдельно), перезапустите браузер. Если CA пересоздан (`terraform destroy`/потеря state) — удалите старый CA из хранилища и импортируйте новый. «Залипший» HSTS: `chrome://net-internals/#hsts` → Delete domain. Ошибка `ERR_CERT_COMMON_NAME_INVALID` — имя не из SAN (добавьте в `extra_san_dns_names`, `make apply && make restart SERVICE=nginx`).

### 9.3. `/etc/hosts`, сеть VM, задержки `.local`

```bash
# [HOST]
ping -c2 192.168.56.10; getent hosts grafana.lab.local
curl -sk -o /dev/null -w '%{http_code}\n' --resolve grafana.lab.local:443:192.168.56.10 https://grafana.lab.local/api/health
```
**Фикс:** проверьте host-only адаптер хоста (`ip addr show vboxnet0` / «VirtualBox Host-Only Ethernet Adapter» в Windows) и IP VM (`ip -br a` на VM). На macOS/Linux с Avahi зона `.local` сначала ищется через mDNS — возможны задержки 5 с: `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder` (macOS) или переход на `lab_domain = "lab.internal"` (`.internal` зарезервирован под частное использование) → `make apply && make up`, обновите `/etc/hosts`. В WSL2 браузер Windows читает `C:\Windows\System32\drivers\etc\hosts`, а не hosts WSL.

### 9.4. `ufw` + Docker iptables

Опубликованные Docker-порты обходят цепочку INPUT (DNAT в `DOCKER`), поэтому правила ufw их **не фильтруют**. В стенде это закрыто тем, что nginx публикуется только на `EDGE_BIND_IP`, а остальное не публикуется вовсе. Обратная проблема — ufw блокирует трафик контейнеров к хосту (node_exporter):
```bash
# [VM]
sudo ufw status numbered | grep 9100
sudo iptables -S DOCKER-USER; sudo iptables -t nat -S DOCKER | grep -E ':(80|443)'
docker compose run --rm --no-deps -T toolbox -s -o /dev/null -w '%{http_code}\n' http://host.docker.internal:9100/metrics
```
**Фикс:** `sudo ufw allow proto tcp from 172.30.0.0/16 to 172.17.0.1 port 9100` (подсеть = `docker_networks`). После `ufw reset`/`ufw disable` перезапустите Docker (`sudo systemctl restart docker`) — он пересоздаст свои цепочки. Для фильтрации опубликованных портов по источнику используйте цепочку `DOCKER-USER` (например, через `/etc/ufw/after.rules`, проект ufw-docker).

### 9.5. `permission denied` на томах и секретах

```bash
# [VM]
docker compose logs init-volumes
docker run --rm -v obs_vm_data:/v alpine:3.22.2 ls -lnd /v /v/*
ls -la /opt/observability/.generated /opt/observability/.generated/secrets
```
**Фикс:** `docker compose up -d` (init-volumes выравнивает владельцев: VictoriaMetrics/VictoriaLogs/vmagent/Alertmanager/MinIO — 65534, Grafana — 472). Секреты должны быть `0444` в каталоге `0700` (`make repush`). Не запускайте `docker compose` через `sudo` из другого каталога — относительные пути `./.generated` станут неверными.

### 9.6. vmagent не достукивается до VictoriaMetrics

**Симптомы:** `VMAgentRemoteWriteBacklog`, пустые свежие данные, в логах vmagent `cannot send ... connection refused`.
```bash
# [VM]
docker compose ps victoriametrics vmagent
docker compose logs --tail=50 vmagent | grep -iE 'remote|error'
docker compose run --rm --no-deps -T toolbox -s http://vmagent:8429/metrics | grep -E '^vm_persistentqueue_bytes_pending'
docker network inspect obs_monitoring --format '{{range .Containers}}{{.Name}} {{end}}'
```
**Фикс:** поднимите VictoriaMetrics (`make restart SERVICE=victoriametrics`); буфер на диске (`/vmagentdata`, до `VMAGENT_MAX_DISK_USAGE`) отправится автоматически. Если VictoriaMetrics в read-only — освободите диск (`df -h`, retention).

### 9.7. 502 Bad Gateway в nginx

```bash
# [VM]
docker compose logs --tail=50 nginx | grep -E '" 50[24] |upstream|resolve'
docker compose exec nginx wget -qO- http://grafana:3000/api/health
```
**Фикс:** upstream не запущен/не healthy (`make status`), или контейнер не в сети `obs_edge`. Upstream-ы резолвятся при запросе (`resolver 127.0.0.11`), поэтому nginx не нужно перезапускать после рестарта backend. `https://alerts.lab.local/mailpit/` отдаёт 502, если профиль `offline` выключен — это ожидаемо.

### 9.8. Пустые дашборды

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -sG http://victoriametrics:8428/api/v1/query --data-urlencode 'query=count(up)'
docker compose logs grafana | grep -iE 'plugin|provision' | tail
```
**Фикс:** проверьте диапазон времени и источник данных (Connections → Data sources → *Save & test*). Логи пустые и источник VictoriaLogs «plugin not found» — плагин ставится при старте Grafana из интернета (`GF_PLUGINS_PREINSTALL`); без интернета скачайте zip на хосте (`https://grafana.com/api/plugins/victoriametrics-logs-datasource/versions/0.34.0/download`), распакуйте в том: `docker compose cp ./victoriametrics-logs-datasource grafana:/var/lib/grafana/plugins/` и `make restart SERVICE=grafana`. Панели cAdvisor пусты — проверьте метку `service` (имя контейнера должно быть `<STACK_PREFIX>-<сервис>-<N>`).

### 9.9. Не приходят алерты в Telegram (через NAT)

```bash
# [VM]
docker compose logs --tail=100 alertmanager | grep -iE 'telegram|notify|error'
docker compose run --rm --no-deps -T toolbox -s http://alertmanager:9093/metrics | grep -E 'alertmanager_notifications_(failed_)?total\{.*telegram'
docker compose exec alertmanager wget -qO- --timeout=5 https://api.telegram.org >/dev/null && echo egress OK
docker compose run --rm --no-deps -T toolbox -sG http://alertmanager:9093/api/v2/alerts --data-urlencode 'filter=alertname="Watchdog"'
```
**Фикс по причине:** `Unauthorized` — неверный токен; `chat not found` / `bot is not a member` — бот не в группе или неверный `chat_id` (у супергрупп `-100…`); `Forbidden: bot was blocked by the user` — напишите боту `/start`; нет egress — проверьте NAT-адаптер VM (`ping -c2 1.1.1.1`), DNS (`resolvectl status`), корпоративный прокси (добавьте `http_config: {proxy_url: http://proxy:3128}` в `telegram_configs`), MTU во вложенной виртуализации (`ip link set dev enp0s3 mtu 1400`). Нет Watchdog — разорвана цепочка vmalert → Alertmanager (`VMAlertNotifierErrors`). После правки токена/chat_id: `make apply && make restart SERVICE=alertmanager`, затем `make chaos-alert`. Без интернета — `alerting_mode = "offline"`.

### 9.10. Высокий расход RAM/диска на VM

```bash
# [VM]
docker stats --no-stream; free -h; df -h /; docker system df; sudo journalctl --disk-usage
```
**Фикс:** снизьте `vm_retention`/`vl_retention`/`vl_max_disk_usage`, `TRAFFIC_RPS`; найдите кардинальность — VMUI → *Cardinality explorer* (`https://vm.lab.local/vmui/#/cardinality`); `docker image prune -f && docker builder prune -f` (`make clean` без удаления данных); уменьшите `BACKUP_RETENTION_DAYS`. Лимиты контейнеров — `mem_limit`/`cpus` в `docker-compose.yml`, `-memory.allowedPercent=60` у VictoriaMetrics-компонентов.

### 9.11. Ошибка подключения Terraform к Docker по `ssh://`

**Симптомы:** `error during connect`, `Host key verification failed`, `permission denied while trying to connect to the Docker daemon socket`.
```bash
# [HOST]
ssh -i ~/.ssh/obs-lab_ed25519 -o BatchMode=yes ops@192.168.56.10 docker version --format '{{.Server.Version}}'
```
**Фикс:** ключ без passphrase или `ssh-add` + `ssh_use_agent = true`; новая VM с тем же IP — `ssh-keygen -R 192.168.56.10`; пользователь не в группе `docker` — перелогиньтесь после bootstrap (`id ops`); на Windows запускайте Terraform из WSL (нужен `ssh` в PATH); после пересоздания VM — `make repush`.

### 9.12. Конфликт портов или уже существующих сетей/томов

```bash
# [VM]
sudo ss -ltnp '( sport = :80 or sport = :443 )'
docker network ls --filter name=obs_; docker volume ls --filter name=obs_
```
**Фикс:** освободите 80/443 (системный nginx/apache: `sudo systemctl disable --now nginx apache2`). `Error: network with name obs_edge already exists` при `terraform apply` — объект создан вне state: `terraform -chdir=terraform import 'docker_network.this["edge"]' $(docker network inspect -f '{{.Id}}' obs_edge)` (то же для томов: `import 'docker_volume.this["vm_data"]' obs_vm_data`) или удалите его. `network obs_edge declared as external, but could not be found` при `make up` — сначала `make apply`. Пересечение подсетей с LAN/VPN — поменяйте `docker_networks` и `DOCKER_SUBNETS_CIDR` в bootstrap.

### 9.13. Ошибки правил/конфигов после правок

`VMAlertConfigReloadFailed`, `AlertmanagerConfigReloadFailed` или контейнер в restart loop после изменения конфигов. **Фикс:** `make lint` (vmalert `-dryRun` для MetricsQL и LogsQL, `amtool check-config`, `nginx -t`, `alloy fmt` + `alloy validate`) и `make test` до `make sync`; горячее применение — `make reload`.

### 9.14. Alloy не присылает логи

```bash
# [VM]
docker compose logs --tail=50 alloy | grep -iE 'error|denied|journal'
ls -ld /var/log/journal; docker compose logs docker-socket-proxy | tail
```
**Фикс:** journald должен быть persistent (`/var/log/journal` создаёт bootstrap); `403` от socket proxy — нужен `CONTAINERS=1`; позиции чтения хранятся в томе `alloy_data` (после его удаления логи перечитаются за `max_age=12h`).

### 9.15. Не собирается MinIO (профиль backup-s3)

**Симптомы:** OOM/`signal: killed` или ошибка загрузки toolchain при `docker compose build minio`. **Фикс:** проверьте swap (`swapon --show`), соберите при остановленном стеке (`make down && docker compose build minio && make up`), нужен доступ к github.com и proxy.golang.org.

### 9.16. Нет трейсов в Grafana (VictoriaTraces пустая)

```bash
# [VM]
docker compose exec demo-app env | grep ^OTEL_
docker compose logs --tail=50 demo-app | grep -i -E 'otel|export|tracing'
docker compose logs --tail=50 alloy | grep -i -E 'otlp|otelcol'
docker compose run --rm --no-deps -T toolbox -fsS http://victoriatraces:10428/select/jaeger/api/services
docker compose run --rm --no-deps -T toolbox -s http://alloy:12345/metrics | grep -E '^otelcol_(receiver_accepted|exporter_sent)_spans'
```
**Фикс по причине:** старый образ demo-app без OpenTelemetry — `make up` (пересобирает `--build`); в логе старта `"tracing": false` — `OTEL_SDK_DISABLED=true` или `otel_traces_sample_ratio = 0`; demo-app не достаёт `alloy:4318` — Alloy должен быть в сети `obs_app` (docker-compose.yml); Alloy принимает, но не отправляет — `AlloyTracesExportFailing`, проверьте VictoriaTraces. Grafana: источник **VictoriaTraces** → *Save & test*; URL обязан оканчиваться на `/select/jaeger`.

### 9.17. Healthcheck VictoriaLogs / VictoriaTraces «unhealthy», хотя сервис работает

Образы distroless (без shell/wget), проверка — встроенным флагом: `["CMD", "/victoria-logs-prod", "-healthcheck"]` (флаг есть с VictoriaLogs v1.54.0; у VictoriaTraces — с v0.13.0). Путь к бинарю — допущение по соглашению образов VictoriaMetrics (`/<имя>-prod`).
```bash
# [VM]
docker inspect --format '{{json .Config.Entrypoint}}' victoriametrics/victoria-logs:v1.55.0 victoriametrics/victoria-traces:v0.13.0
docker inspect --format '{{json .State.Health.Log}}' obs-victorialogs-1 | jq -r '.[-1].Output'
```
**Фикс:** если `Entrypoint` другой — подставьте этот путь в `healthcheck.test` сервиса в docker-compose.yml и `make up`. От healthcheck VictoriaLogs ничего не зависит (alloy и vmalert-logs ждут `service_started`), поэтому стек работает и при ошибке проверки — но `make verify` покажет FAIL.

### 9.18. `make test` падает

* **vmalert-tool** печатает ожидаемые и полученные алерты: аннотации сравниваются **точно** (текст, `humanizePercentage`, `$externalURL` = `https://grafana.lab.test`). Поменяли текст алерта — обновите `tests/vmalert/*.test.yml`. Пустой результат при ожидаемом алерте — проверьте `for:` и `eval_time` (правила вычисляются каждую минуту, `input_series` с шагом `interval`). Лишняя метка `exported_<имя>` в полученном алерте — метка из `labels:` правила совпала по имени с меткой ряда, но не по значению: vmalert оставляет своё значение, а исходное сохраняет с префиксом `exported_` (при равных значениях префикса нет). Пример — тест `VMAlertConfigReloadFailed` для vmalert-logs (`service` цели против `service` правила).
* **amtool routes**: строка `FAIL alertmanager.yml: ... (ожидалось X)` — маршрут сработал иначе; посмотрите дерево: `docker run --rm -v "$PWD:/w" prom/alertmanager:v0.35.1 amtool config routes show --config.file=/w/.ci-tmp/alertmanager/alertmanager.yml`.
* **terraform test**: нужен Terraform ≥ 1.7 (`mock_provider`) и `terraform init` (делает `scripts/lint.sh`); `expect_failures` срабатывает только на валидации переменной — если тест «неожиданно прошёл», валидация в `variables.tf` ослаблена.

### 9.19. Находки Trivy или gitleaks

**Trivy** (`make lint` → `trivy`): мисконфигурации Dockerfile/Terraform уровня HIGH/CRITICAL и CRITICAL-уязвимости Python-зависимостей с доступным исправлением. Правильный путь — исправить (обновить пакет в `app/requirements.txt` — это же предложит Renovate). Осознанное исключение — `.trivyignore` в корне: ID проверки + комментарий с причиной и датой пересмотра (`exp:2027-03-31`).
**gitleaks** (`make lint` → `secrets`): секрет в коде или истории. Настоящий секрет — **отзовите** его (токен бота у @BotFather), удалите из истории (`git filter-repo`), затем `make apply`. Ложное срабатывание — комментарий `gitleaks:allow` в строке или исключение с обоснованием в `.gitleaks.toml`.

### 9.20. Тихие часы info-алертов «не в том времени»

`quiet-hours` (22:00–08:00 и выходные) считаются по `location: Local` — часовому поясу контейнера Alertmanager (`TZ` из `.env`, переменная `timezone` в terraform.tfvars). Если в контейнере нет файла зоны, Go **молча** берёт UTC: для Киева окно 22:00–08:00 превращается в 00:00–10:00 по местному времени, и `amtool check-config` этого не видит. Поэтому база зон хоста смонтирована в контейнер (`/usr/share/zoneinfo:ro`, пакет `tzdata` ставит `vm-bootstrap.sh`), а `make verify` проверяет, что файл зоны виден внутри Alertmanager.
```bash
# [VM]
docker compose exec alertmanager sh -c 'echo "TZ=$TZ"; ls -l "/usr/share/zoneinfo/$TZ"; date'
```
**Фикс:** `timezone = "Europe/Kyiv"` (ваш пояс) → `make apply && make up`. Если файла зоны нет — `sudo apt-get install -y tzdata` на VM и `make up`; как запасной вариант пересчитайте интервалы в `time_intervals` на UTC.

### 9.21. Алерты по логам не срабатывают

```bash
# [VM]
docker compose logs --tail=50 vmalert-logs | grep -i -E 'error|cannot'
docker compose run --rm --no-deps -T toolbox -fsS http://vmalert-logs:8880/api/v1/rules | jq -r '.data.groups[].rules[] | "\(.name)\t\(.health)\t\(.lastError)"'
```
**Фикс:** проверьте выражение в VictoriaLogs UI (`https://logs.lab.local/select/vmui/`) **без** `_time:` — vmalert-logs сам добавляет `_time:<interval группы>`; выражение обязано заканчиваться пайпом `stats`. Поля потока (`service`, `unit`, `detected_level`) — метки Alloy; поля из JSON (`status`, `http_host`) — из разбора сообщения. Лаг доставки логов покрывает `-rule.evalDelay=15s`.

---

## 10. Security hardening и эволюция до production

### 10.1. Что уже сделано

* **Сеть:** наружу только 22/80/443; 80/443 — только на IP VM; 4 сегмента Docker, `app`/`dockerapi` — `internal`; IP allowlist для служебных UI; node_exporter только на docker0 + ufw.
* **Доступ:** SSH только по ключу, `AllowGroups sshusers`, `MaxAuthTries 3`, fail2ban, `ufw limit`; Basic Auth (bcrypt) на Alertmanager/VMUI/VictoriaLogs; Grafana — без регистрации и анонимов, `cookie_secure`, `SameSite=strict`.
* **TLS:** собственный CA (ключ не покидает хост), ECDSA, TLS 1.2/1.3, HSTS и security headers, перевыпуск сертификата Terraform-ом за 30 дней + алерт `TlsCertExpiringSoon`.
* **Контейнеры:** non-root UID у всех, кроме осознанных исключений (cAdvisor — privileged, Alloy — root без capabilities для journald, socket-proxy — root без capabilities); `read_only: true` + `tmpfs`; `cap_drop: [ALL]` (+ минимальные `cap_add` для PostgreSQL); `no-new-privileges`; лимиты CPU/RAM; ротация json-file логов.
* **Секреты:** только файлы (Docker secrets), не env; в `.env` и репозитории секретов нет; Docker API для Alloy — через read-only прокси (`POST=0`).
* **Запись снаружи запрещена:** `/api/v1/write|import|admin`, `/snapshot`, `/insert` закрыты в nginx; `/admin/*` демо-приложения и `/metrics` скрыты.
* **Supply chain:** все теги закреплены, `:latest` запрещён проверкой `make lint`; lock-файлы Terraform и dashboards; **Trivy** (Dockerfile/Terraform HIGH+, CRITICAL-уязвимости pip с исправлением), **gitleaks** (рабочее дерево и вся история в CI), **pre-commit**, **Renovate** (обновления приходят MR через тот же CI; сканеры и мажорные версии — с ручным подтверждением; после компрометации trivy 0.69.4–0.69.6 в марте 2026 версии сканеров только точные).
* **Обнаружение:** алерты по логам — перебор SSH (`SSHBruteForceDetected`) поверх fail2ban, успешный вход SSH с публичного адреса (`SSHLoginFromPublicAddress`), отказы sudo (`SudoAuthFailure`), перебор паролей на edge (`EdgeBasicAuthBruteForce`, 401 по `remote_addr`); heartbeat-алерты обеих цепочек правил и внешний dead man's switch поверх них (opt-in, ADR-0012); проверка бэкапов восстановлением и копии вне VM.

### 10.2. Чеклист усиления (следующие шаги)

Первым пунктом — то, без чего остальное не имеет смысла: стенд, который умер целиком, сам об этом не расскажет.

- [x] **Внешний dead man's switch** — v1.4, opt-in (ADR-0012). Таймер на VM раз в минуту проверяет в Alertmanager `Watchdog` и `LogsWatchdog` и отсутствие `AlertmanagerNotificationsFailing`, затем пингует внешний heartbeat-сервис (healthchecks.io, Better Stack); при беде — `/fail` с причиной, при смерти VM — тишина, по которой сервис и будит. Включение — четыре шага ниже. Закрывает шесть строк реестра слепых зон: VM, Docker, VictoriaMetrics, vmalert, Alertmanager и недоступность Telegram API (о ней без switch сообщают в тот же Telegram, который не работает). Падение `vmalert-logs` в этот список не входит: его видит `MonitoringComponentDown{job="vmalert-logs"}`, которое вычисляет основной vmalert, — switch лишь ускоряет доставку.
  1. В сервисе создайте проверку: period **1 min**, grace **5 min**, канал уведомлений — **не** тот же Telegram-бот (почта, SMS или другое приложение).
  2. `export TF_VAR_deadman_url=https://hc-ping.com/<uuid>` и `make apply` (или раскомментированная строка `deadman_url` в terraform.tfvars — она перекрывает переменную окружения).
  3. `make deadman-install` — таймер `obs-deadman.timer` на VM; `make deadman-check` — решение прямо сейчас.
  4. `make deadman-test` — учебный `/fail`: внешний сервис должен разбудить, через минуту плановый пинг снимет инцидент.
- [x] **Копии бэкапов вне VM** — v1.4: `make backup-offsite` (pull, SHA256 на хосте, ротация, отметка на VM) и `make backup-offsite-schedule` (systemd --user, launchd или cron на хосте); RPO при потере VM контролирует алерт `BackupOffsiteTooOld`.
- [ ] `-snapshotAuthKey`, `-deleteAuthKey`, `-metricsAuthKey` у VictoriaMetrics (ключи из секрета через `%{ENV}`), vmauth перед VictoriaMetrics/VictoriaLogs вместо Basic Auth nginx.
- [ ] SSO: OAuth2-Proxy/Keycloak перед всеми UI, Grafana `auth.generic_oauth`.
- [ ] mTLS между компонентами или сервис-меш; TLS для PostgreSQL.
- [ ] Шифрование бэкапов (`age`/`restic`/`rclone crypt`) и третья копия во внешнем S3/NAS (сейчас копия вне VM — на хосте, в открытом виде); полный DR-тест (восстановление на чистую VM) по расписанию — проверка дампа уже автоматическая (8.5).
- [ ] Vault / SOPS + age вместо секретов в Terraform state; remote state с шифрованием и блокировкой.
- [x] Trivy (IaC + зависимости), gitleaks, pre-commit, Renovate — v1.1.
- [ ] Сканирование собранных образов в CI (`trivy image` после сборки demo-app), закрепление образов по digest, подпись и проверка (cosign), SBOM (`trivy sbom`/syft).
- [ ] AppArmor/seccomp-профили, userns-remap или rootless Docker, `auditd`.
- [ ] Трейсинг edge: `ngx_otel_module` в nginx (корневой спан, `traceparent` в upstream, `$otel_trace_id` в access-логе); tail sampling в Alloy (`otelcol.processor.tail_sampling`: все ошибки и медленные + доля остальных).
- [ ] Бэкап VictoriaLogs (партиции/снапшоты) при требованиях к хранению логов.

### 10.3. Эволюция до кластерного/production-окружения

| Шаг | Что меняется |
|-----|-------------|
| Ansible | `vm-bootstrap.sh` → роли (`common`, `docker`, `hardening`), inventory на N хостов, идемпотентность через модули |
| k3s / Kubernetes | Compose → Helm charts (`victoria-metrics-k8s-stack`, `victoria-logs-single/cluster`), VMOperator CRD (`VMRule`, `VMServiceScrape`), Alloy как DaemonSet |
| HA метрик | VictoriaMetrics Cluster (vminsert/vmselect/vmstorage, `-replicationFactor=2`), 2× vmagent с `-promscrape.cluster.*`, 2× vmalert, Alertmanager-кластер (gossip, 3 узла) |
| HA логов | VictoriaLogs Cluster, буферизация в vlagent/Alloy |
| Grafana | внешняя PostgreSQL вместо SQLite, несколько реплик, Grafana-as-code (Terraform provider `grafana/grafana`, Git Sync) |
| Секреты/PKI | Vault (PKI engine вместо локального CA, dynamic DB credentials), cert-manager |
| Бэкапы | удалённый S3 (с versioning/object lock), vmbackupmanager, PITR для PostgreSQL (pgBackRest/WAL-G) |
| CI/CD | деплой через GitLab environments/ArgoCD (GitOps), policy-as-code (OPA/Conftest), обязательные ревью правил алертинга |
| SLO | уже есть: SLI, бюджет, multi-window multi-burn-rate (v1.1); дальше — генерация правил из спецификаций (Sloth/Pyrra), SLO по трейсам (span metrics), политика бюджета (freeze релизов) в CI |
| Трейсы | VictoriaTraces cluster (vtinsert/vtselect/vtstorage) или Grafana Tempo; service graph и span metrics; сквозная пропагация `traceparent` от edge |

---

## 11. Обновление версий и полная очистка

### 11.1. Обновление версий (безопасный порядок)

1. **Прочитайте changelog** (особенно *Update notes* VictoriaMetrics/VictoriaLogs, breaking changes Grafana/Alertmanager).
2. **Бэкап:** `make backup && make backup-pull`.
3. **Измените теги** в `docker-compose*.yml` (все VictoriaMetrics-компоненты — одинаковый тег, `VMALERT_TOOL_IMAGE` в `ci/tool-versions.env` — тоже; `make lint` проверит), при необходимости — `.gitlab-ci.yml` и `ci/tool-versions.env` (тоже сверяются), `GF_PLUGINS_PREINSTALL`. OpenTelemetry Python обновляйте парой: ядро `1.N.x` ↔ contrib `0.(N+21)bx`.
4. **Проверки:** `make lint && make test` (конфиги валидируются бинарями новых версий, правила — unit-тестами).
5. **Выкатка:** `make sync && make pull && make up && make verify`.
6. **Откат:** верните теги, `make sync && make up`; данные несовместимы после мажорного апгрейда — `make restore BACKUP=<ts>`.

| Что | Где версия | Как проверить новую |
|-----|-----------|---------------------|
| Образы стека | `docker-compose.yml`, `docker-compose.minio.yml` | `docker buildx imagetools inspect <image>:<tag>`; GitHub Releases |
| Terraform-провайдеры | `terraform/versions.tf` + `.terraform.lock.hcl` | `terraform init -upgrade`, ревью diff lock-файла |
| Docker Engine на VM | apt (опционально `DOCKER_APT_VERSION` + `apt-mark hold`) | `apt-cache madison docker-ce` |
| Python-зависимости (вкл. OpenTelemetry) | `app/requirements.txt` | Renovate (группа «OpenTelemetry Python»), `make lint` → trivy fs |
| VictoriaTraces | `docker-compose.yml` (отдельная версионная линейка `v0.x`) | changelog VictoriaTraces: проект в активной разработке, читайте *Update notes* |
| Плагин VictoriaLogs | `GF_PLUGINS_PREINSTALL` | страница плагина на grafana.com |
| Community-дашборды | `configs/grafana/dashboards/Community/dashboards.lock` | `make dashboards ARGS=--update` |
| Инструменты CI | `ci/tool-versions.env` + `.gitlab-ci.yml` | `make lint` (job `versions`) |

Автоматизация: **`renovate.json` уже в репозитории** — подключите Renovate к GitLab-проекту (self-hosted runner или Mend Renovate). Он обновляет `image:` в compose, `*_IMAGE` в `ci/tool-versions.env`/`.gitlab-ci.yml`/`ARG` Dockerfile, провайдеры Terraform, `requirements.txt`, плагин VictoriaLogs и хуки pre-commit; VictoriaMetrics-компоненты и OpenTelemetry — одним MR; сканеры и мажорные версии — только после подтверждения в Dependency Dashboard. MR проходит тот же пайплайн (lint, тесты, trivy).

### 11.2. Полная очистка

```bash
# [HOST]
make down                       # остановить контейнеры (данные пока целы)
make destroy                    # terraform destroy: сети, ТОМА С ДАННЫМИ, локальные .generated/*
make clean                      # образы/кэш сборки на VM (если VM ещё нужна)
sudo sed -i.bak '/grafana\.lab\.local/d' /etc/hosts          # macOS: sudo sed -i '' '/grafana\.lab\.local/d' /etc/hosts
# доверие к CA:
sudo rm /usr/local/share/ca-certificates/obs-lab-ca.crt && sudo update-ca-certificates --fresh     # Ubuntu/Debian
certutil -d sql:$HOME/.pki/nssdb -D -n "Obs Lab Root CA"                                          # Chrome на Linux
sudo security delete-certificate -c "Observability Lab Root CA (obs)" /Library/Keychains/System.keychain   # macOS
ssh-keygen -R 192.168.56.10
rm -rf .generated terraform/.terraform terraform/terraform.tfstate* backups .ci-tmp .trivycache
```

```powershell
# Windows (PowerShell от администратора)
Get-ChildItem Cert:\LocalMachine\Root | Where-Object Subject -like '*Observability Lab Root CA*' | Remove-Item
(Get-Content "$env:SystemRoot\System32\drivers\etc\hosts") | Where-Object { $_ -notmatch 'lab\.local' } | Set-Content "$env:SystemRoot\System32\drivers\etc\hosts"
```

Удаление VM: `VBoxManage unregistervm obs-lab --delete` / `virsh destroy obs-lab && virsh undefine obs-lab --remove-all-storage` / `multipass delete --purge obs-lab`.

*Ожидаемый вывод `make destroy`:* `Plan: 0 to add, 0 to change, 43 to destroy.` → `Destroy complete! Resources: 43 destroyed.`

---

## 12. CI/CD и локальные проверки

`make lint`, `make test`, `.github/workflows/ci.yml` и `.gitlab-ci.yml` выполняют **один и тот же** `scripts/lint.sh`: локально и на GitHub (`LINT_MODE=docker`) каждый инструмент запускается в своём контейнере с закреплённой версией, в GitLab (`LINT_MODE=native`) — внутри образа нужного инструмента, без Docker-in-Docker. `make lint` = все проверки, `make test` = только тесты (`rules-test am-routes terraform-test`).

| Проверка | Инструмент | Что ловит |
|----------|-----------|-----------|
| `terraform` | `terraform fmt -check`, `init -backend=false`, `validate` | форматирование, синтаксис, типы, ссылки |
| `tflint` | tflint (preset recommended) | неиспользуемые переменные, версии провайдеров |
| `compose` | `docker compose config -q` ×4 (базовый, offline+tools, minio, debug) | синтаксис, интерполяция, ссылки на сети/тома/секреты |
| `env-keys` | diff ключей `.env.example` ↔ `stack.env.tftpl` + поиск использования | рассинхрон переменных |
| `versions` | grep/sed | одинаковый тег VictoriaMetrics, запрет `:latest`, согласованность CI ↔ compose |
| `yaml` | yamllint | YAML (compose, правила, provisioning, cloud-init, CI) |
| `shell` | shellcheck `-S warning` | ошибки в скриптах |
| `vmalert` | `vmalert -dryRun` ×2 (MetricsQL; LogsQL с `-rule.defaultRuleType=vlogs`) | синтаксис выражений и шаблоны аннотаций обоих наборов правил |
| `alertmanager` | `amtool check-config` (оба режима) | маршруты, receivers, шаблоны, `time_intervals` |
| `dashboards` | jq | валидный JSON, уникальные UID |
| `alloy` | `alloy fmt` + `alloy validate --stability.level=generally-available` | синтаксис, неизвестные/обязательные аргументы компонентов |
| `nginx` | `nginx -t` (тестовый сертификат, отрендеренный шаблон) | синтаксис nginx |
| `readme` | `scripts/readme-sync.sh --check` | `docs/LISTINGS.md` и генерируемые таблицы README совпадают с файлами |
| `coverage` | `scripts/alert-coverage.sh --check` | доля алертов с unit-тестом не ниже храповика `tests/alert-coverage.min` (раздел 2.9) |
| `model` | `scripts/detection-model.sh --check` | модель строгая: job каждого алерта разрешается транзитивно по обоим scrape-конфигам (иначе — явная запись в `ci/detection-jobs.txt`), флаги vmalert и `scrape_interval` заданы явно; бюджет каждого сценария ≥ граница «без окна» + накопление окна, накопление ≤ W |
| `labels` | `scripts/label-lint.sh` | нет меток с неограниченным доменом (id, path, ip, …) вне `ci/label-allowlist.txt`; новые измерения меток — только после ревью (`ci/label-baseline.txt`) |
| `rules-test` | `vmalert-tool unittest` (`tests/vmalert/*.test.yml`) | поведение правил: алерт горит/молчит на заданных данных, точные метки и аннотации, значения recording rules |
| `am-routes` | `amtool config routes test --verify.receivers` (`tests/alertmanager/routes.txt`) | куда уйдёт алерт с заданными метками в обоих режимах |
| `terraform-test` | `terraform test` (`terraform/tests/*.tftest.hcl`, plan + `mock_provider "docker"`) | логика locals/outputs (COMPOSE_FILE, профили, SAN), имена сетей/томов, права файлов, валидация переменных |
| `trivy` | `trivy config` (HIGH, CRITICAL) + `trivy fs --scanners vuln` (CRITICAL, с исправлением) | мисконфигурации Dockerfile/Terraform, уязвимые Python-пакеты |
| `secrets` | `gitleaks git` (в git-репозитории) / `gitleaks dir` | секреты в коде и истории (`.gitleaks.toml` — исключения с обоснованием) |

```bash
# [HOST] (нужен Docker) или на VM; без Docker на хосте — make lint-vm
make lint
make test                                   # только тесты
sh scripts/lint.sh vmalert alertmanager     # выборочно
```

*Ожидаемый вывод (при самостоятельном запуске пользователем):*

```text
==> terraform
Success! The configuration is valid.
PASS: terraform
...
==> nginx
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
PASS: nginx
...
==> rules-test
Unit Testing: /work/tests/vmalert/app.test.yml
  SUCCESS
...
Unit Testing: /work/tests/vmalert/slo.test.yml
  SUCCESS
PASS: rules-test

==> am-routes
ok   alertmanager.yml -> blackhole
ok   alertmanager.yml -> telegram-critical
...
PASS: am-routes

==> terraform-test
tests/plan.tftest.hcl... in progress
  run "defaults"... pass
  run "offline_minio_debug"... pass
  ...
tests/plan.tftest.hcl... pass

Success! 9 passed, 0 failed.
PASS: terraform-test
...
LINT OK
```

Пайплайн **GitHub Actions** (`.github/workflows/ci.yml`): те же четыре стадии и тот же состав проверок, 19 job'ов, матрица на стадию. Job'ы выполняются на обычном `ubuntu-latest` с `LINT_MODE=docker`, а не в `container:` — для job'а с `container:` раннер подкладывает внутрь собственный Node, слинкованный с glibc, и в alpine- и distroless-образах (shellcheck, nginx, alpine, vmalert, vmalert-tool, alloy) `actions/checkout` падает ещё до первой команды. Кэшируются провайдеры Terraform (по lock-файлу) и база уязвимостей Trivy; `gitleaks` получает полную историю (`fetch-depth: 0`). Отдельный job `CI` сводит стадии в один статус — его и ставьте required check в branch protection.

Пайплайн GitLab: стадии `static` (terraform, tflint, yamllint, shellcheck, versions, readme), `config` (compose, vmalert, alertmanager, dashboards, alloy, nginx), `test` (rules-test, am-routes, terraform-test) и `security` (trivy с кэшем базы, gitleaks по всей истории — `GIT_DEPTH: 0`); запускается для MR, веток и тегов, работает на любых shared/self-hosted runner'ах с docker executor (privileged не требуется). Деплой в CI намеренно не реализован: стенд локальный, выкатка — `make deploy` с хоста.

```mermaid
flowchart LR
  subgraph static
    tf[terraform] & tfl[tflint] & yl[yamllint] & sc[shellcheck] & ver[versions] & rd[readme]
  end
  subgraph config
    cmp[compose] & vma[vmalert ×2] & am[alertmanager] & db[dashboards] & al[alloy] & ng[nginx]
  end
  subgraph test
    rt[rules-test] & ar[am-routes] & tt[terraform-test]
  end
  subgraph security
    tr[trivy] & gl[gitleaks]
  end
  static --> config --> test --> security
```

Перед коммитом — `.pre-commit-config.yaml` (whitespace, YAML/JSON, shellcheck, yamllint, gitleaks, `terraform fmt`, `readme-sync --check`).

Изменили файлы — пересоберите листинги и таблицы: `./scripts/readme-sync.sh` (проверка актуальности: `./scripts/readme-sync.sh --check`).

#### Правки YAML: отступ — это смысл

В YAML отступ определяет, к какому сервису относится ключ, и при этом невидим в диффе: сдвиг на два пробела молча «перевешивает» флаг на соседний сервис, а `docker compose config` такой файл примет. Поэтому:

* один флаг или значение — правьте через [`yq`](https://github.com/mikefarah/yq) по пути, а не руками:
  ```bash
  # [HOST] добавить флаг vmagent — путь к ключу явный, сосед не пострадает
  yq -i '.services.vmagent.command += ["-promscrape.maxScrapeSize=32MiB"]' docker-compose.yml
  # [HOST] сменить лимит памяти одного сервиса
  yq -i '.services.vmalert.mem_limit = "192m"' docker-compose.yml
  ```
  `yq` сохраняет комментарии, но длинные строки в кавычках может переписать в одну строку — посмотрите `git diff` и запустите `make lint`;
* `make git-setup` (один раз) — заголовки ханков `git diff` по `*.yml` показывают ближайший сервис Compose, алерт, scrape job или receiver (`.gitattributes`, драйвер `diff=yaml`), так что в ревью видно, **чей** флаг поменялся;
* не делите `docker-compose.yml` на файл-на-сервис: при слиянии файлов одни списки дописываются, другие заменяются, и «длинный файл» превращается в «нелокальные рассуждения». Делить по назначению (как `docker-compose.minio.yml`, `docker-compose.debug.yml`) — правильно;
* ловушка якорей: `<<:` сливает только словари и **заменяет списки целиком** — добавить одну привилегию к унаследованному `cap_drop`/`cap_add` нельзя (поэтому `init-volumes` и `postgres` берут `*base` и повторяют `cap_drop`; комментарий у `x-common`).

---

## 13. Статическая самопроверка перекрёстных ссылок

Выполнена **чтением кода** (без запуска инструментов). Сверено:

| Что | Результат сверки |
|-----|------------------|
| Имена сервисов Compose ↔ upstream-ы nginx ↔ scrape targets ↔ healthcheck-URL в `verify.sh` | `grafana:3000`, `demo-app:8000`, `alertmanager:9093`, `victoriametrics:8428`, `victorialogs:9428`, `victoriatraces:10428`, `mailpit:8025`, `vmagent:8429`, `vmalert:8880`, `vmalert-logs:8880`, `alloy:12345` (+ OTLP `alloy:4318`), `cadvisor:8080`, `blackbox-exporter:9115`, `postgres-exporter:9187`, `host.docker.internal:9100` — совпадают |
| Сети: каждый клиент в общей сети с сервером | nginx↔UI (edge); vmagent↔экспортеры/приложение (monitoring/app); blackbox↔nginx-алиасы/postgres (edge/app); alloy↔socket-proxy (dockerapi), alloy↔victorialogs/victoriatraces (monitoring), demo-app↔alloy:4318 (app); vmalert/vmalert-logs↔VM/VL/AM (monitoring); grafana↔victoriatraces (monitoring) |
| Terraform `docker_networks`/`docker_volumes` ↔ `external`-объекты Compose | ключи `edge, monitoring, app, dockerapi` и 9 томов (в т.ч. `vt_data`; валидация переменной требует все) ↔ `${STACK_PREFIX}_<имя>` — совпадают |
| Ключи `.env.example` ↔ `terraform/templates/stack.env.tftpl` | 25 ключей, наборы идентичны (дополнительно проверяет `make lint` → `env-keys`) |
| Секреты: `secrets.tf` (`secret_names`) ↔ `secrets:` в Compose ↔ пути `/run/secrets/*` в конфигах | 8 Docker secrets совпадают; `bot_token_file`/`chat_id_file`, `DATA_SOURCE_PASS_FILE`, `POSTGRES_PASSWORD_FILE`, `GF_*__FILE`, `MINIO_ROOT_PASSWORD_FILE`, `initdb/10-roles.sh`. Девятый файл — `deadman_url` — не Docker secret: его читает `scripts/deadman-ping.sh` на VM (ADR-0012) |
| TLS: SAN сертификата ↔ `server_name` nginx ↔ алиасы в сети edge ↔ цели blackbox | `grafana|app|alerts|vm|logs.${LAB_DOMAIN}` + IP VM; пути `/etc/nginx/tls/lab.{crt,key}` ↔ `.generated/vm/tls/` |
| nginx: `include`-файлы ↔ монтирования | `/etc/nginx/lab/{allowlist.conf,htpasswd}`, `/etc/nginx/snippets/*`, шаблон → `/etc/nginx/conf.d/lab.conf`; `proxy_read_timeout` не дублируется |
| PromQL/MetricsQL правил ↔ реально собираемые метрики и метки | job-ы правил существуют в `vmagent.yml`/`scrape.yml`; recording rules, используемые в алертах и дашбордах, определены в `recording.yml`; метки `service`/`scope` задаются в scrape-конфигах и targets |
| UID дашбордов ↔ `dashboard_uid` в аннотациях правил ↔ ссылки между дашбордами | `obs-lab-overview`, `obs-demo-red`, `obs-demo-slo`, `obs-logs-explorer` |
| Datasource UID в дашбордах ↔ provisioning ↔ `fetch-dashboards.sh` ↔ derived fields / tracesToLogs | `victoriametrics`, `victorialogs`, `victoriatraces`, `alertmanager`; `derivedFields.datasourceUid: victoriatraces`, `tracesToLogsV2.datasourceUid: victorialogs` |
| Алерты ↔ runbooks ↔ `runbook_url` | <!--n:alerts-->85<!--/n--> уникальных алертов (<!--n:alert_rules-->90<!--/n--> правил с учётом пар warning/critical) ↔ <!--n:runbooks-->85<!--/n--> файлов `docs/runbooks/<Алерт>.md` ↔ аннотация у каждого правила; сверка — таблица в разделе 15 (генерирует `readme-sync.sh`) |
| Тесты ↔ правила и маршруты | аннотации в `tests/vmalert/*.test.yml` дословно совпадают с правилами (`$externalURL` = `-external.url` из `lint.sh`); группы/имена алертов существуют; получатели в `tests/alertmanager/routes.txt` объявлены в обоих конфигах |
| Правила по логам ↔ поля VictoriaLogs | метки потоков Alloy (`job`, `service`, `unit`, `detected_level`) и поля JSON (`status`, `http_host`, `trace_id`) — совпадают с LogsQL-выражениями и панелями |
| Пути provisioning Grafana ↔ монтирования | `/etc/grafana/provisioning/{datasources,dashboards,alerting}`, дашборды `/var/lib/grafana-dashboards/<папка>` |
| Модель обнаружения ↔ бюджеты ↔ сценарии | `scripts/detection-model.sh --check`: job-ы всех <!--n:alert_rules-->90<!--/n--> правил разрешены (<!--n:jobmap-->5<!--/n--> явно — `ci/detection-jobs.txt`), модель + накопление ≤ бюджет для всех <!--n:scenarios-->10<!--/n--> сценариев; имена сценариев в `tests/e2e/scenarios.txt` = действия `chaos-test.sh`; длительности по умолчанию ≥ бюджета |
| Покрытие правил ↔ тесты ↔ храповик | `scripts/alert-coverage.sh --check`: <!--n:unit_alerts-->70<!--/n--> из <!--n:alerts-->85<!--/n--> алертов с unit-тестом (<!--n:unit_pct-->82<!--/n--> %), не ниже порога; аннотации всех <!--n:expected_alerts-->71<!--/n--> ожидаемых алертов в тестах совпадают с шаблонами правил (рендер `humanizeDuration`/`humanizePercentage`/`printf` сверен); у всех <!--n:critical_alerts-->16<!--/n--> алертов со старшей severity critical есть позитивный unit-тест |
| Метки ↔ baseline ↔ allowlist | `scripts/label-lint.sh`: <!--n:label_dims-->60<!--/n--> измерений = `ci/label-baseline.txt`; неограниченная метка одна (`series_id`) — в allowlist с обоснованием |
| Цели Makefile ↔ упоминания в README/runbook/аннотациях | `chaos-status`, `chaos-slo`, `chaos-ssh`, `chaos-cardinality`, `chaos-basic-auth`, `deadman-install`, `deadman-check`, `deadman-test`, `backup-offsite`, `backup-offsite-schedule`, `detection-report`, `detection-model`, `coverage`, `alert-graveyard`, `git-setup`, `psql`, `passwords`, `tunnel-minio`, `grafana-reset-admin`, `repush`, `rotate-certs`, `reload`, `backup-verify`, `silence`, `maintenance-on/off`, `doctor`, `test` существуют |
| Владельцы томов ↔ UID процессов | 65534 (VM/VL/VT/vmagent/AM/MinIO/vmbackup/vmrestore), 472 (Grafana) — `init-volumes` |

Известные ограничения/допущения (проверьте при первом запуске): точная схема JSON-ответов некоторых API (`docker compose ps --format json`, Mailpit search) обработана защитно; наличие метрики `pg_stat_activity_max_tx_duration` зависит от набора встроенных метрик postgres_exporter; первый старт Grafana требует интернета для установки плагина. **Новое в v1.1:** путь бинаря для `-healthcheck` distroless-образов (`/victoria-logs-prod`, `/victoria-traces-prod`, Troubleshooting 9.17); имена метрик otelcol в Alloy (`otelcol_exporter_send_failed_spans_total`, `otelcol_receiver_refused_spans_total`); ключи `traceQuery` источника Jaeger (неизвестные Grafana игнорирует); исход `trivy`/`gitleaks` на конкретной версии баз правил; VictoriaTraces upstream помечен как «не готов к production» (ADR-0004). **Новое в v1.2:** имена метрик лимитеров vmagent (`scrape_series_*`, `vmagent_{hourly,daily}_series_limit_*`) взяты из документации vmagent; сброс лимитера target перезапуском vmagent — следствие хранения в памяти. **Новое в v1.3:** модель считает, что каждый слой recording rules добавляет свой `-rule.evalDelay` (если vmalert пишет результаты с уже сдвинутой меткой времени, модель завышает R на 30 с на слой — граница остаётся верхней); формат поля `Created` в API Mailpit и аргументы `start`/`end` у запросов VictoriaLogs (замер этапа «сигнал» для `chaos-ssh`). **Новое в v1.4:** время, за которое Alertmanager забывает пропавший `Watchdog` (vmalert ставит `endsAt` ≈ 4 интервала группы — от этого зависит, как быстро dead man's switch заметит смерть vmalert); `wget` в образе Alertmanager (на нём же держится healthcheck) и `jq` ≥ 1.6 на VM (`IN()`); семантика `/fail` и тела запроса у healthchecks.io и Better Stack — по их документации; LogsQL-фильтр `ipv4_range("CIDR")`, поле `remote_addr` access-лога nginx и `syslog_identifier="sudo"` у строк pam_unix; `exported_<метка>` у vmalert при конфликте меток правила и ряда (на этом стоят два теста, README 9.18); `assert` по чувствительному `content` в `terraform test`; `systemd --user`/launchd на хосте и `shasum --quiet` на macOS. Все допущения, которые проверяются только запуском, собраны в [`docs/first-run.md`](docs/first-run.md), а метрики, от которых зависят правила, проверяет `make verify` (раздел 9).

---

## 14. Полные листинги всех файлов проекта

Листинги всех файлов (байт-в-байт, в `<details>`) — в [`docs/LISTINGS.md`](docs/LISTINGS.md). До v1.2 они были встроены сюда, и README весил больше 800 КБ: правка одной строки в compose переписывала ещё и кусок README, дифф раздувался до сотен строк. Теперь файлы лежат там, где им место, — в репозитории, а единый документ со всеми листингами (для чтения без git или печати) генерирует `./scripts/readme-sync.sh`. В `.gitattributes` он помечен как сгенерированный: в ревью GitHub/GitLab свёрнут, `git diff` показывает только факт изменения.

Таблицы, которые нужны для сверки (файлы, сервисы, scrape jobs, алерты и runbooks, тесты, цели Makefile, переменные), остались в README — раздел 15 — и тоже генерируются из файлов.

---

## 15. Финальный чеклист полноты

<!-- BEGIN:CHECKLIST -->

> Сгенерировано `scripts/readme-sync.sh`. ✅ = файл есть в репозитории и его листинг — в [`docs/LISTINGS.md`](docs/LISTINGS.md) (`<details>`).

#### Файлы проекта

| # | Файл | Листинг в docs/LISTINGS.md |
|---|------|----------------------------|
| 1 | `.env.example` | ✅ |
| 2 | `.gitattributes` | ✅ |
| 3 | `.github/ISSUE_TEMPLATE/alert_or_check.yml` | ✅ |
| 4 | `.github/ISSUE_TEMPLATE/bug_report.yml` | ✅ |
| 5 | `.github/ISSUE_TEMPLATE/config.yml` | ✅ |
| 6 | `.github/PULL_REQUEST_TEMPLATE.md` | ✅ |
| 7 | `.github/workflows/ci.yml` | ✅ |
| 8 | `.gitignore` | ✅ |
| 9 | `.gitlab-ci.yml` | ✅ |
| 10 | `.gitleaks.toml` | ✅ |
| 11 | `.gitleaksignore` | ✅ |
| 12 | `.pre-commit-config.yaml` | ✅ |
| 13 | `.yamllint.yml` | ✅ |
| 14 | `CHANGELOG.md` | ✅ |
| 15 | `CONTRIBUTING.md` | ✅ |
| 16 | `LICENSE` | ✅ |
| 17 | `Makefile` | ✅ |
| 18 | `SECURITY.md` | ✅ |
| 19 | `app/.dockerignore` | ✅ |
| 20 | `app/Dockerfile` | ✅ |
| 21 | `app/init.sql` | ✅ |
| 22 | `app/initdb/10-roles.sh` | ✅ |
| 23 | `app/main.py` | ✅ |
| 24 | `app/requirements.txt` | ✅ |
| 25 | `ci/detection-jobs.txt` | ✅ |
| 26 | `ci/label-allowlist.txt` | ✅ |
| 27 | `ci/label-baseline.txt` | ✅ |
| 28 | `ci/tool-versions.env` | ✅ |
| 29 | `cloud-init/meta-data` | ✅ |
| 30 | `cloud-init/network-config.example` | ✅ |
| 31 | `cloud-init/user-data.example` | ✅ |
| 32 | `configs/alertmanager/alertmanager.offline.yml` | ✅ |
| 33 | `configs/alertmanager/alertmanager.yml` | ✅ |
| 34 | `configs/alertmanager/templates/email.tmpl` | ✅ |
| 35 | `configs/alertmanager/templates/telegram.tmpl` | ✅ |
| 36 | `configs/alloy/config.alloy` | ✅ |
| 37 | `configs/blackbox/blackbox.yml` | ✅ |
| 38 | `configs/grafana/dashboards/Applications/demo-app-red.json` | ✅ |
| 39 | `configs/grafana/dashboards/Applications/demo-app-slo.json` | ✅ |
| 40 | `configs/grafana/dashboards/Community/README.md` | ✅ |
| 41 | `configs/grafana/dashboards/Logs/logs-explorer.json` | ✅ |
| 42 | `configs/grafana/dashboards/Overview/lab-overview.json` | ✅ |
| 43 | `configs/grafana/provisioning/alerting/contact-points.yml` | ✅ |
| 44 | `configs/grafana/provisioning/dashboards/dashboards.yml` | ✅ |
| 45 | `configs/grafana/provisioning/datasources/datasources.yml` | ✅ |
| 46 | `configs/nginx/nginx.conf` | ✅ |
| 47 | `configs/nginx/snippets/proxy-common.conf` | ✅ |
| 48 | `configs/nginx/snippets/security-headers.conf` | ✅ |
| 49 | `configs/nginx/snippets/tls.conf` | ✅ |
| 50 | `configs/nginx/templates/lab.conf.template` | ✅ |
| 51 | `configs/victoriametrics/scrape.yml` | ✅ |
| 52 | `configs/vmagent/targets/blackbox-dns.yml` | ✅ |
| 53 | `configs/vmagent/targets/blackbox-icmp.yml` | ✅ |
| 54 | `configs/vmagent/targets/blackbox-tcp.yml` | ✅ |
| 55 | `configs/vmagent/vmagent.yml` | ✅ |
| 56 | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ |
| 57 | `configs/vmalert/rules/alerts-app.yml` | ✅ |
| 58 | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ |
| 59 | `configs/vmalert/rules/alerts-chaos.yml` | ✅ |
| 60 | `configs/vmalert/rules/alerts-containers.yml` | ✅ |
| 61 | `configs/vmalert/rules/alerts-host.yml` | ✅ |
| 62 | `configs/vmalert/rules/alerts-postgres.yml` | ✅ |
| 63 | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ |
| 64 | `configs/vmalert/rules/recording.yml` | ✅ |
| 65 | `configs/vmalert/rules/slo-demo-app.yml` | ✅ |
| 66 | `docker-compose.debug.yml` | ✅ |
| 67 | `docker-compose.minio.yml` | ✅ |
| 68 | `docker-compose.yml` | ✅ |
| 69 | `docker/minio/Dockerfile` | ✅ |
| 70 | `docs/adr/0001-victoriametrics-stack.md` | ✅ |
| 71 | `docs/adr/0002-terraform-foundation-compose-runtime.md` | ✅ |
| 72 | `docs/adr/0003-logs-victorialogs-alloy.md` | ✅ |
| 73 | `docs/adr/0004-traces-victoriatraces.md` | ✅ |
| 74 | `docs/adr/0005-backup-scope-and-verification.md` | ✅ |
| 75 | `docs/adr/0006-slo-multiwindow-burn-rate.md` | ✅ |
| 76 | `docs/adr/0007-log-based-alerting.md` | ✅ |
| 77 | `docs/adr/0008-config-testing-without-deploy.md` | ✅ |
| 78 | `docs/adr/0009-runbooks-and-notification-links.md` | ✅ |
| 79 | `docs/adr/0010-measurable-observability.md` | ✅ |
| 80 | `docs/adr/0011-generated-docs-outside-readme.md` | ✅ |
| 81 | `docs/adr/0012-external-dead-mans-switch.md` | ✅ |
| 82 | `docs/adr/README.md` | ✅ |
| 83 | `docs/blind-spots.md` | ✅ |
| 84 | `docs/first-run-log-2026-12-29.md` | ✅ |
| 85 | `docs/first-run.md` | ✅ |
| 86 | `docs/github-setup.md` | ✅ |
| 87 | `docs/runbooks/AlertCoverageBelowThreshold.md` | ✅ |
| 88 | `docs/runbooks/AlertmanagerConfigReloadFailed.md` | ✅ |
| 89 | `docs/runbooks/AlertmanagerNotificationsFailing.md` | ✅ |
| 90 | `docs/runbooks/AlloyLogsDropped.md` | ✅ |
| 91 | `docs/runbooks/AlloyTracesExportFailing.md` | ✅ |
| 92 | `docs/runbooks/AlloyTracesRefused.md` | ✅ |
| 93 | `docs/runbooks/BackupFailed.md` | ✅ |
| 94 | `docs/runbooks/BackupOffsiteTooOld.md` | ✅ |
| 95 | `docs/runbooks/BackupTooOld.md` | ✅ |
| 96 | `docs/runbooks/BackupVerifyFailed.md` | ✅ |
| 97 | `docs/runbooks/BackupVerifyNotRunning.md` | ✅ |
| 98 | `docs/runbooks/ChaosE2ETest.md` | ✅ |
| 99 | `docs/runbooks/ContainerCpuThrottlingHigh.md` | ✅ |
| 100 | `docs/runbooks/ContainerFatalLogs.md` | ✅ |
| 101 | `docs/runbooks/ContainerMemoryNearLimit.md` | ✅ |
| 102 | `docs/runbooks/ContainerOomKilled.md` | ✅ |
| 103 | `docs/runbooks/ContainerRestartLoop.md` | ✅ |
| 104 | `docs/runbooks/DeadManSwitchPingFailing.md` | ✅ |
| 105 | `docs/runbooks/DeadManSwitchTimerStalled.md` | ✅ |
| 106 | `docs/runbooks/DemoAppDbUnhealthy.md` | ✅ |
| 107 | `docs/runbooks/DemoAppDown.md` | ✅ |
| 108 | `docs/runbooks/DemoAppErrorLogBurst.md` | ✅ |
| 109 | `docs/runbooks/DemoAppHigh5xxRate.md` | ✅ |
| 110 | `docs/runbooks/DemoAppHighLatencyP95.md` | ✅ |
| 111 | `docs/runbooks/DemoAppNoTraffic.md` | ✅ |
| 112 | `docs/runbooks/DetectionLatencyBudgetExceeded.md` | ✅ |
| 113 | `docs/runbooks/DetectionScenarioMissed.md` | ✅ |
| 114 | `docs/runbooks/DnsProbeFailed.md` | ✅ |
| 115 | `docs/runbooks/EdgeBasicAuthBruteForce.md` | ✅ |
| 116 | `docs/runbooks/EdgeHttp5xxLogBurst.md` | ✅ |
| 117 | `docs/runbooks/EndpointDown.md` | ✅ |
| 118 | `docs/runbooks/ExporterDown.md` | ✅ |
| 119 | `docs/runbooks/ExternalDnsProbeFailed.md` | ✅ |
| 120 | `docs/runbooks/ExternalEndpointUnreachable.md` | ✅ |
| 121 | `docs/runbooks/HostClockNotSynchronising.md` | ✅ |
| 122 | `docs/runbooks/HostClockSkew.md` | ✅ |
| 123 | `docs/runbooks/HostDiskIOSaturation.md` | ✅ |
| 124 | `docs/runbooks/HostDiskSpaceLow.md` | ✅ |
| 125 | `docs/runbooks/HostDiskWillFillIn24h.md` | ✅ |
| 126 | `docs/runbooks/HostExporterDown.md` | ✅ |
| 127 | `docs/runbooks/HostHighCpuUsage.md` | ✅ |
| 128 | `docs/runbooks/HostHighLoad.md` | ✅ |
| 129 | `docs/runbooks/HostInodesLow.md` | ✅ |
| 130 | `docs/runbooks/HostMemoryHigh.md` | ✅ |
| 131 | `docs/runbooks/HostOomKillDetected.md` | ✅ |
| 132 | `docs/runbooks/HostRebooted.md` | ✅ |
| 133 | `docs/runbooks/HostRootFilesystemReadOnly.md` | ✅ |
| 134 | `docs/runbooks/HostSwapHigh.md` | ✅ |
| 135 | `docs/runbooks/HostSystemdUnitFailed.md` | ✅ |
| 136 | `docs/runbooks/IcmpUnreachable.md` | ✅ |
| 137 | `docs/runbooks/InternetEgressDown.md` | ✅ |
| 138 | `docs/runbooks/LogsWatchdog.md` | ✅ |
| 139 | `docs/runbooks/MonitoringComponentDown.md` | ✅ |
| 140 | `docs/runbooks/PostgresDeadlocksDetected.md` | ✅ |
| 141 | `docs/runbooks/PostgresDown.md` | ✅ |
| 142 | `docs/runbooks/PostgresExporterDown.md` | ✅ |
| 143 | `docs/runbooks/PostgresHighRollbackRatio.md` | ✅ |
| 144 | `docs/runbooks/PostgresLongRunningTransaction.md` | ✅ |
| 145 | `docs/runbooks/PostgresLowCacheHitRatio.md` | ✅ |
| 146 | `docs/runbooks/PostgresTooManyConnections.md` | ✅ |
| 147 | `docs/runbooks/ProbeSlow.md` | ✅ |
| 148 | `docs/runbooks/README.md` | ✅ |
| 149 | `docs/runbooks/SLOErrorBudgetBurnPage.md` | ✅ |
| 150 | `docs/runbooks/SLOErrorBudgetBurnTicket.md` | ✅ |
| 151 | `docs/runbooks/SSHBruteForceDetected.md` | ✅ |
| 152 | `docs/runbooks/SSHLoginFromPublicAddress.md` | ✅ |
| 153 | `docs/runbooks/ScrapeTargetSeriesLimitExceeded.md` | ✅ |
| 154 | `docs/runbooks/ScrapeTargetSeriesNearLimit.md` | ✅ |
| 155 | `docs/runbooks/SudoAuthFailure.md` | ✅ |
| 156 | `docs/runbooks/TcpPortUnreachable.md` | ✅ |
| 157 | `docs/runbooks/TlsCertExpiringSoon.md` | ✅ |
| 158 | `docs/runbooks/VMAgentDown.md` | ✅ |
| 159 | `docs/runbooks/VMAgentPersistentQueueDropping.md` | ✅ |
| 160 | `docs/runbooks/VMAgentRemoteWriteBacklog.md` | ✅ |
| 161 | `docs/runbooks/VMAgentScrapeErrors.md` | ✅ |
| 162 | `docs/runbooks/VMAgentSeriesLimitDropping.md` | ✅ |
| 163 | `docs/runbooks/VMAgentSeriesLimitNearlyReached.md` | ✅ |
| 164 | `docs/runbooks/VMAlertConfigReloadFailed.md` | ✅ |
| 165 | `docs/runbooks/VMAlertNotifierErrors.md` | ✅ |
| 166 | `docs/runbooks/VMAlertRuleEvaluationErrors.md` | ✅ |
| 167 | `docs/runbooks/VMComponentErrorLogs.md` | ✅ |
| 168 | `docs/runbooks/VictoriaLogsIngestionStalled.md` | ✅ |
| 169 | `docs/runbooks/VictoriaMetricsDiskLow.md` | ✅ |
| 170 | `docs/runbooks/VictoriaMetricsHighChurn.md` | ✅ |
| 171 | `docs/runbooks/VictoriaMetricsRowsIgnored.md` | ✅ |
| 172 | `docs/runbooks/Watchdog.md` | ✅ |
| 173 | `make.env.example` | ✅ |
| 174 | `renovate.json` | ✅ |
| 175 | `scripts/alert-coverage.sh` | ✅ |
| 176 | `scripts/annotate.sh` | ✅ |
| 177 | `scripts/backup-offsite-schedule.sh` | ✅ |
| 178 | `scripts/backup-offsite.sh` | ✅ |
| 179 | `scripts/backup-verify.sh` | ✅ |
| 180 | `scripts/backup.sh` | ✅ |
| 181 | `scripts/chaos-test.sh` | ✅ |
| 182 | `scripts/deadman-ping.sh` | ✅ |
| 183 | `scripts/detection-model.sh` | ✅ |
| 184 | `scripts/doctor.sh` | ✅ |
| 185 | `scripts/fetch-dashboards.sh` | ✅ |
| 186 | `scripts/grafana-rbac.sh` | ✅ |
| 187 | `scripts/label-lint.sh` | ✅ |
| 188 | `scripts/lib/common.sh` | ✅ |
| 189 | `scripts/lib/detection.sh` | ✅ |
| 190 | `scripts/lint.sh` | ✅ |
| 191 | `scripts/readme-sync.sh` | ✅ |
| 192 | `scripts/restore.sh` | ✅ |
| 193 | `scripts/silence.sh` | ✅ |
| 194 | `scripts/traffic-gen.sh` | ✅ |
| 195 | `scripts/verify.sh` | ✅ |
| 196 | `scripts/vm-bootstrap.sh` | ✅ |
| 197 | `systemd/obs-backup.service` | ✅ |
| 198 | `systemd/obs-backup.timer` | ✅ |
| 199 | `systemd/obs-deadman.service` | ✅ |
| 200 | `systemd/obs-deadman.timer` | ✅ |
| 201 | `terraform/.terraform.lock.hcl` | ✅ |
| 202 | `terraform/.tflint.hcl` | ✅ |
| 203 | `terraform/backend.tf` | ✅ |
| 204 | `terraform/docker_foundation.tf` | ✅ |
| 205 | `terraform/main.tf` | ✅ |
| 206 | `terraform/outputs.tf` | ✅ |
| 207 | `terraform/providers.tf` | ✅ |
| 208 | `terraform/secrets.tf` | ✅ |
| 209 | `terraform/templates/allowlist.conf.tftpl` | ✅ |
| 210 | `terraform/templates/stack.env.tftpl` | ✅ |
| 211 | `terraform/terraform.tfvars.example` | ✅ |
| 212 | `terraform/tests/plan.tftest.hcl` | ✅ |
| 213 | `terraform/tls.tf` | ✅ |
| 214 | `terraform/variables.tf` | ✅ |
| 215 | `terraform/versions.tf` | ✅ |
| 216 | `tests/alert-coverage.min` | ✅ |
| 217 | `tests/alertmanager/routes.txt` | ✅ |
| 218 | `tests/e2e/scenarios.txt` | ✅ |
| 219 | `tests/vmalert/app.test.yml` | ✅ |
| 220 | `tests/vmalert/blackbox.test.yml` | ✅ |
| 221 | `tests/vmalert/containers.test.yml` | ✅ |
| 222 | `tests/vmalert/host.test.yml` | ✅ |
| 223 | `tests/vmalert/measurement.test.yml` | ✅ |
| 224 | `tests/vmalert/postgres.test.yml` | ✅ |
| 225 | `tests/vmalert/selfmon.test.yml` | ✅ |
| 226 | `tests/vmalert/slo.test.yml` | ✅ |

#### Сервисы Docker Compose

| Файл | Сервис | Образ | Профиль |
|------|--------|-------|---------|
| `docker-compose.yml` | `init-volumes` | `alpine:3.22.2` | default |
| `docker-compose.yml` | `victoriametrics` | `victoriametrics/victoria-metrics:v1.158.0` | default |
| `docker-compose.yml` | `vmagent` | `victoriametrics/vmagent:v1.158.0` | default |
| `docker-compose.yml` | `vmalert` | `victoriametrics/vmalert:v1.158.0` | default |
| `docker-compose.yml` | `vmalert-logs` | `victoriametrics/vmalert:v1.158.0` | default |
| `docker-compose.yml` | `alertmanager` | `prom/alertmanager:v0.35.1` | default |
| `docker-compose.yml` | `victorialogs` | `victoriametrics/victoria-logs:v1.55.0` | default |
| `docker-compose.yml` | `victoriatraces` | `victoriametrics/victoria-traces:v0.13.0` | default |
| `docker-compose.yml` | `docker-socket-proxy` | `tecnativa/docker-socket-proxy:v0.4.1` | default |
| `docker-compose.yml` | `alloy` | `grafana/alloy:v1.22.0` | default |
| `docker-compose.yml` | `grafana` | `grafana/grafana:12.4.3` | default |
| `docker-compose.yml` | `node-exporter` | `prom/node-exporter:v1.13.1` | default |
| `docker-compose.yml` | `cadvisor` | `ghcr.io/google/cadvisor:0.55.1` | default |
| `docker-compose.yml` | `blackbox-exporter` | `prom/blackbox-exporter:v0.30.0` | default |
| `docker-compose.yml` | `postgres-exporter` | `quay.io/prometheuscommunity/postgres-exporter:v0.19.0` | default |
| `docker-compose.yml` | `postgres` | `postgres:17.9-alpine` | default |
| `docker-compose.yml` | `demo-app` | `${STACK_PREFIX}-demo-app:${DEMO_APP_VERSION:-1.0.0}` | default |
| `docker-compose.yml` | `traffic-gen` | `curlimages/curl:8.14.1` | default |
| `docker-compose.yml` | `nginx` | `nginxinc/nginx-unprivileged:1.30.6-alpine` | default |
| `docker-compose.yml` | `mailpit` | `axllent/mailpit:v1.30.0` | ["offline"] |
| `docker-compose.yml` | `vmbackup` | `victoriametrics/vmbackup:v1.158.0` | ["tools"] |
| `docker-compose.yml` | `vmrestore` | `victoriametrics/vmrestore:v1.158.0` | ["tools"] |
| `docker-compose.yml` | `toolbox` | `curlimages/curl:8.14.1` | ["tools"] |
| `docker-compose.yml` | `voltool` | `alpine:3.22.2` | ["tools"] |
| `docker-compose.minio.yml` | `minio` | `${STACK_PREFIX}-minio:RELEASE.2025-10-15T17-29-55Z` | ["backup-s3"] |
| `docker-compose.minio.yml` | `minio-init` | `rclone/rclone:1.69.1` | ["backup-s3"] |
| `docker-compose.minio.yml` | `rclone` | `rclone/rclone:1.69.1` | ["tools"] |

#### Scrape jobs (vmagent + встроенный scraper VictoriaMetrics)

| Job | Файл |
|-----|------|
| `vmagent` | `configs/vmagent/vmagent.yml` |
| `victoriametrics` | `configs/vmagent/vmagent.yml` |
| `vmalert` | `configs/vmagent/vmagent.yml` |
| `vmalert-logs` | `configs/vmagent/vmagent.yml` |
| `alertmanager` | `configs/vmagent/vmagent.yml` |
| `victorialogs` | `configs/vmagent/vmagent.yml` |
| `victoriatraces` | `configs/vmagent/vmagent.yml` |
| `grafana` | `configs/vmagent/vmagent.yml` |
| `alloy` | `configs/vmagent/vmagent.yml` |
| `blackbox-exporter` | `configs/vmagent/vmagent.yml` |
| `node` | `configs/vmagent/vmagent.yml` |
| `cadvisor` | `configs/vmagent/vmagent.yml` |
| `postgres` | `configs/vmagent/vmagent.yml` |
| `demo-app` | `configs/vmagent/vmagent.yml` |
| `blackbox-http` | `configs/vmagent/vmagent.yml` |
| `blackbox-http-auth` | `configs/vmagent/vmagent.yml` |
| `blackbox-http-external` | `configs/vmagent/vmagent.yml` |
| `blackbox-tcp` | `configs/vmagent/vmagent.yml` |
| `blackbox-icmp` | `configs/vmagent/vmagent.yml` |
| `blackbox-dns` | `configs/vmagent/vmagent.yml` |
| `vmagent-watchdog` | `configs/victoriametrics/scrape.yml` |

#### Алерты vmalert / vmalert-logs: runbooks, тесты, модель обнаружения

Unit — vmalert-tool доказывает firing; E2E — chaos-сценарий доводит алерт до уведомления; граница —
верхняя оценка времени от сбоя до уведомления без окна выражения (раздел 2.9).

| Алерт | Severity | Файл | Runbook | Unit | E2E | Граница, с |
|-------|----------|------|---------|------|-----|------------|
| `DemoAppDown` | critical | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppDown.md` | ✅ | `app-down` | 145 |
| `DemoAppHigh5xxRate` | warning | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppHigh5xxRate.md` | ✅ | `errors` | 285 |
| `DemoAppHigh5xxRate` | critical | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppHigh5xxRate.md` | ✅ | `errors` | 265 |
| `DemoAppHighLatencyP95` | warning | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppHighLatencyP95.md` | ✅ | `latency` | 465 |
| `DemoAppHighLatencyP95` | critical | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppHighLatencyP95.md` | ✅ | `latency` | 445 |
| `DemoAppNoTraffic` | info | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppNoTraffic.md` | ✅ | — | 765 |
| `DemoAppDbUnhealthy` | critical | `configs/vmalert/rules/alerts-app.yml` | ✅ `docs/runbooks/DemoAppDbUnhealthy.md` | ✅ | — | 145 |
| `EndpointDown` | critical | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/EndpointDown.md` | ✅ | — | 205 |
| `ExternalEndpointUnreachable` | warning | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/ExternalEndpointUnreachable.md` | ✅ | — | 750 |
| `TcpPortUnreachable` | warning | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/TcpPortUnreachable.md` | ✅ | — | 225 |
| `IcmpUnreachable` | warning | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/IcmpUnreachable.md` | ✅ | — | 225 |
| `InternetEgressDown` | info | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/InternetEgressDown.md` | ✅ | — | 705 |
| `DnsProbeFailed` | warning | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/DnsProbeFailed.md` | ✅ | — | 405 |
| `ExternalDnsProbeFailed` | info | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/ExternalDnsProbeFailed.md` | ✅ | — | 705 |
| `TlsCertExpiringSoon` | warning | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/TlsCertExpiringSoon.md` | ✅ | — | 795 |
| `TlsCertExpiringSoon` | critical | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/TlsCertExpiringSoon.md` | ✅ | — | 775 |
| `ProbeSlow` | info | `configs/vmalert/rules/alerts-blackbox.yml` | ✅ `docs/runbooks/ProbeSlow.md` | ✅ | — | 705 |
| `ChaosE2ETest` | warning | `configs/vmalert/rules/alerts-chaos.yml` | ✅ `docs/runbooks/ChaosE2ETest.md` | ✅ | `alert-e2e` | 50 |
| `ContainerMemoryNearLimit` | warning | `configs/vmalert/rules/alerts-containers.yml` | ✅ `docs/runbooks/ContainerMemoryNearLimit.md` | ✅ | — | 480 |
| `ContainerCpuThrottlingHigh` | warning | `configs/vmalert/rules/alerts-containers.yml` | ✅ `docs/runbooks/ContainerCpuThrottlingHigh.md` | ✅ | — | 1020 |
| `ContainerOomKilled` | warning | `configs/vmalert/rules/alerts-containers.yml` | ✅ `docs/runbooks/ContainerOomKilled.md` | ✅ | — | 120 |
| `ContainerRestartLoop` | warning | `configs/vmalert/rules/alerts-containers.yml` | ✅ `docs/runbooks/ContainerRestartLoop.md` | ✅ | — | 120 |
| `HostExporterDown` | critical | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostExporterDown.md` | ✅ | — | 205 |
| `HostHighCpuUsage` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostHighCpuUsage.md` | ✅ | `cpu` | 465 |
| `HostHighLoad` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostHighLoad.md` | ✅ | — | 705 |
| `HostMemoryHigh` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostMemoryHigh.md` | ✅ | — | 465 |
| `HostMemoryHigh` | critical | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostMemoryHigh.md` | ✅ | — | 265 |
| `HostOomKillDetected` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostOomKillDetected.md` | ✅ | — | 105 |
| `HostDiskSpaceLow` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostDiskSpaceLow.md` | ✅ | `disk` | 465 |
| `HostDiskSpaceLow` | critical | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostDiskSpaceLow.md` | ✅ | `disk` | 265 |
| `HostInodesLow` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostInodesLow.md` | ✅ | — | 405 |
| `HostRootFilesystemReadOnly` | critical | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostRootFilesystemReadOnly.md` | ✅ | — | 145 |
| `HostDiskWillFillIn24h` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostDiskWillFillIn24h.md` | — | — | 1965 |
| `HostDiskIOSaturation` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostDiskIOSaturation.md` | ✅ | — | 1005 |
| `HostClockSkew` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostClockSkew.md` | ✅ | — | 705 |
| `HostClockNotSynchronising` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostClockNotSynchronising.md` | ✅ | — | 705 |
| `HostSystemdUnitFailed` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostSystemdUnitFailed.md` | ✅ | — | 405 |
| `HostSwapHigh` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostSwapHigh.md` | ✅ | — | 1005 |
| `HostRebooted` | info | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/HostRebooted.md` | — | — | 105 |
| `BackupFailed` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/BackupFailed.md` | ✅ | — | 195 |
| `BackupVerifyFailed` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/BackupVerifyFailed.md` | ✅ | — | 195 |
| `BackupVerifyNotRunning` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/BackupVerifyNotRunning.md` | ✅ | — | 735 |
| `BackupTooOld` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/BackupTooOld.md` | — | — | 735 |
| `BackupOffsiteTooOld` | warning | `configs/vmalert/rules/alerts-host.yml` | ✅ `docs/runbooks/BackupOffsiteTooOld.md` | — | — | 3735 |
| `PostgresExporterDown` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresExporterDown.md` | ✅ | — | 225 |
| `PostgresDown` | critical | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresDown.md` | ✅ | — | 145 |
| `PostgresTooManyConnections` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresTooManyConnections.md` | ✅ | — | 465 |
| `PostgresLowCacheHitRatio` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresLowCacheHitRatio.md` | ✅ | — | 1065 |
| `PostgresDeadlocksDetected` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresDeadlocksDetected.md` | ✅ | — | 105 |
| `PostgresLongRunningTransaction` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresLongRunningTransaction.md` | ✅ | — | 225 |
| `PostgresHighRollbackRatio` | warning | `configs/vmalert/rules/alerts-postgres.yml` | ✅ `docs/runbooks/PostgresHighRollbackRatio.md` | ✅ | — | 705 |
| `VMAgentDown` | critical | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentDown.md` | ✅ | — | 220 |
| `MonitoringComponentDown` | critical | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/MonitoringComponentDown.md` | ✅ | — | 205 |
| `ExporterDown` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/ExporterDown.md` | ✅ | — | 300 |
| `VMAgentRemoteWriteBacklog` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentRemoteWriteBacklog.md` | — | — | 705 |
| `VMAgentPersistentQueueDropping` | critical | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentPersistentQueueDropping.md` | ✅ | — | 85 |
| `VMAgentScrapeErrors` | info | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentScrapeErrors.md` | ✅ | — | 705 |
| `VictoriaMetricsDiskLow` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VictoriaMetricsDiskLow.md` | — | — | 405 |
| `VictoriaMetricsHighChurn` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VictoriaMetricsHighChurn.md` | ✅ | — | 1005 |
| `VictoriaMetricsRowsIgnored` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VictoriaMetricsRowsIgnored.md` | ✅ | — | 405 |
| `VMComponentErrorLogs` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMComponentErrorLogs.md` | — | — | 405 |
| `ScrapeTargetSeriesLimitExceeded` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/ScrapeTargetSeriesLimitExceeded.md` | ✅ | `cardinality` | 210 |
| `ScrapeTargetSeriesNearLimit` | info | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/ScrapeTargetSeriesNearLimit.md` | ✅ | — | 1050 |
| `VMAgentSeriesLimitDropping` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentSeriesLimitDropping.md` | ✅ | — | 105 |
| `VMAgentSeriesLimitNearlyReached` | info | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAgentSeriesLimitNearlyReached.md` | ✅ | — | 1005 |
| `DetectionLatencyBudgetExceeded` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/DetectionLatencyBudgetExceeded.md` | ✅ | — | 135 |
| `DetectionScenarioMissed` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/DetectionScenarioMissed.md` | ✅ | — | 135 |
| `AlertCoverageBelowThreshold` | info | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlertCoverageBelowThreshold.md` | ✅ | — | 135 |
| `VMAlertRuleEvaluationErrors` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAlertRuleEvaluationErrors.md` | ✅ | — | 405 |
| `VMAlertNotifierErrors` | critical | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAlertNotifierErrors.md` | ✅ | — | 385 |
| `VMAlertConfigReloadFailed` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VMAlertConfigReloadFailed.md` | ✅ | — | 165 |
| `AlertmanagerConfigReloadFailed` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlertmanagerConfigReloadFailed.md` | ✅ | — | 165 |
| `AlertmanagerNotificationsFailing` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlertmanagerNotificationsFailing.md` | ✅ | — | 405 |
| `VictoriaLogsIngestionStalled` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/VictoriaLogsIngestionStalled.md` | ✅ | — | 735 |
| `AlloyTracesExportFailing` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlloyTracesExportFailing.md` | ✅ | — | 735 |
| `AlloyTracesRefused` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlloyTracesRefused.md` | ✅ | — | 735 |
| `AlloyLogsDropped` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/AlloyLogsDropped.md` | ✅ | — | 435 |
| `Watchdog` | none | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/Watchdog.md` | ✅ | — | — |
| `DeadManSwitchPingFailing` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/DeadManSwitchPingFailing.md` | ✅ | — | 735 |
| `DeadManSwitchTimerStalled` | warning | `configs/vmalert/rules/alerts-selfmon.yml` | ✅ `docs/runbooks/DeadManSwitchTimerStalled.md` | ✅ | — | 435 |
| `SLOErrorBudgetBurnPage` | critical | `configs/vmalert/rules/slo-demo-app.yml` | ✅ `docs/runbooks/SLOErrorBudgetBurnPage.md` | ✅ | `slo` | 295 |
| `SLOErrorBudgetBurnTicket` | warning | `configs/vmalert/rules/slo-demo-app.yml` | ✅ `docs/runbooks/SLOErrorBudgetBurnTicket.md` | ✅ | — | 1335 |
| `LogsWatchdog` | none | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/LogsWatchdog.md` | — | — | — |
| `SSHBruteForceDetected` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/SSHBruteForceDetected.md` | — | `ssh` | 165 |
| `SSHLoginFromPublicAddress` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/SSHLoginFromPublicAddress.md` | — | — | 165 |
| `SudoAuthFailure` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/SudoAuthFailure.md` | — | — | 165 |
| `EdgeBasicAuthBruteForce` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/EdgeBasicAuthBruteForce.md` | — | `basic-auth` | 165 |
| `DemoAppErrorLogBurst` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/DemoAppErrorLogBurst.md` | — | — | 225 |
| `EdgeHttp5xxLogBurst` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/EdgeHttp5xxLogBurst.md` | — | — | 225 |
| `ContainerFatalLogs` | warning | `configs/vmalert/rules-logs/logs-alerts.yml` | ✅ `docs/runbooks/ContainerFatalLogs.md` | — | — | 105 |

#### Recording rules

| Правило | Файл |
|---------|------|
| `obs:detection_objective:ratio` | `configs/vmalert/rules/alerts-selfmon.yml` |
| `obs:detection_runs_within_budget:ratio_30d` | `configs/vmalert/rules/alerts-selfmon.yml` |
| `datname:pg_cache_hit:ratio_rate5m` | `configs/vmalert/rules/recording.yml` |
| `instance:node_cpu_utilisation:ratio` | `configs/vmalert/rules/recording.yml` |
| `instance:node_filesystem_avail:ratio` | `configs/vmalert/rules/recording.yml` |
| `instance:node_memory_utilisation:ratio` | `configs/vmalert/rules/recording.yml` |
| `instance:pg_connections_used:ratio` | `configs/vmalert/rules/recording.yml` |
| `instance:probe_ssl_cert_expiry:days` | `configs/vmalert/rules/recording.yml` |
| `job:http_request_duration_seconds:p50_5m` | `configs/vmalert/rules/recording.yml` |
| `job:http_request_duration_seconds:p95_5m` | `configs/vmalert/rules/recording.yml` |
| `job:http_request_duration_seconds:p99_5m` | `configs/vmalert/rules/recording.yml` |
| `job:http_requests:rate5m` | `configs/vmalert/rules/recording.yml` |
| `job:http_requests_5xx:ratio_rate5m` | `configs/vmalert/rules/recording.yml` |
| `job_route:http_requests:rate5m` | `configs/vmalert/rules/recording.yml` |
| `service:container_cpu_usage_cores:rate5m` | `configs/vmalert/rules/recording.yml` |
| `service:container_memory_limit:ratio` | `configs/vmalert/rules/recording.yml` |
| `service:container_memory_working_set:bytes` | `configs/vmalert/rules/recording.yml` |
| `slo:burn_rate:ratio_rate1h` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:burn_rate:ratio_rate3d` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:burn_rate:ratio_rate6h` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:error_budget_remaining:ratio` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:objective:ratio` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate1d` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate1h` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate2h` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate30d` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate30m` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate3d` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate5m` | `configs/vmalert/rules/slo-demo-app.yml` |
| `slo:sli_error:ratio_rate6h` | `configs/vmalert/rules/slo-demo-app.yml` |
| `logs:edge_requests_by_status:count1m` | `configs/vmalert/rules-logs/logs-alerts.yml` |
| `logs:entries_by_level:count1m` | `configs/vmalert/rules-logs/logs-alerts.yml` |
| `logs:ssh_auth_failures:count1m` | `configs/vmalert/rules-logs/logs-alerts.yml` |

#### Тесты

| Набор | Файл | Кейсов |
|-------|------|--------|
| vmalert-tool unittest | `tests/vmalert/app.test.yml` | 5 |
| vmalert-tool unittest | `tests/vmalert/blackbox.test.yml` | 9 |
| vmalert-tool unittest | `tests/vmalert/containers.test.yml` | 4 |
| vmalert-tool unittest | `tests/vmalert/host.test.yml` | 18 |
| vmalert-tool unittest | `tests/vmalert/measurement.test.yml` | 3 |
| vmalert-tool unittest | `tests/vmalert/postgres.test.yml` | 7 |
| vmalert-tool unittest | `tests/vmalert/selfmon.test.yml` | 25 |
| vmalert-tool unittest | `tests/vmalert/slo.test.yml` | 3 |
| amtool routes test | `tests/alertmanager/routes.txt` | 16 |
| terraform test (plan, mock docker) | `terraform/tests/plan.tftest.hcl` | 11 |

#### Цели Makefile

| Цель | Где | Описание |
|------|-----|----------|
| `make help` | - | Показать список целей |
| `make git-setup` | [HOST] | Локальный git: заголовки ханков YAML-диффов по сервису/алерту/job (.gitattributes) |
| `make doctor` | [HOST] | Предполётная проверка хоста: инструменты, ключ, SSH до VM, /etc/hosts, доверие к CA |
| `make bootstrap` | [HOST] | Первичная настройка VM: scp + sudo vm-bootstrap.sh (BOOTSTRAP_USER) |
| `make ssh` | [HOST] | SSH-сессия на VM в каталоге стенда |
| `make init` | [HOST] | terraform init (провайдеры, backend) |
| `make plan` | [HOST] | terraform plan |
| `make apply` | [HOST] | terraform apply: CA/TLS, секреты, .env, сети и тома Docker, передача на VM |
| `make repush` | [HOST] | Пересоздана VM: заново проверить её и передать .env/секреты/TLS (apply -replace) |
| `make rotate-certs` | [HOST] | Перевыпустить ключ и сертификат edge (CA прежний), передать на VM, перезапустить nginx |
| `make destroy` | [HOST] | Остановить стек и terraform destroy (УДАЛЯЕТ тома с данными!) |
| `make output` | [HOST] | terraform output |
| `make passwords` | [HOST] | Показать логины/пароли Grafana и Basic Auth |
| `make hosts-line` | [HOST] | Строка для /etc/hosts хост-машины |
| `make sync` | [HOST] | rsync проекта на VM (без .git, state, tfvars, .generated, .env) |
| `make deploy` | [HOST] | Полный цикл: apply -> sync -> up -> verify |
| `make up` | [VM] | docker compose up -d --build (файлы и профили — из .env) + аннотация deploy + метрики покрытия правил |
| `make down` | [VM] | Остановить стек (данные в external-томах сохраняются) |
| `make restart` | [VM] | Перезапуск всего стека или SERVICE=<имя> |
| `make reload` | [VM] | Hot reload: vmagent, vmalert, vmalert-logs, Alertmanager, VictoriaMetrics; рестарт nginx |
| `make status` | [VM] | Состояние контейнеров, потребление ресурсов, диск |
| `make logs` | [VM] | Логи контейнеров (SERVICE=<имя>), Ctrl+C — выход |
| `make pull` | [VM] | Заранее скачать все образы (включая профиль tools) |
| `make verify` | [VM] | Проверка работоспособности (scripts/verify.sh) |
| `make validate` | [HOST] | Быстрая валидация: terraform fmt/validate + docker compose config на VM |
| `make lint` | [HOST\|VM] | Все статические проверки в контейнерах (как в CI; нужен Docker) |
| `make lint-vm` | [HOST] | make sync + все проверки на VM (если на хосте нет Docker) |
| `make test` | [HOST\|VM] | Тесты: unit-тесты правил vmalert, маршрутизация Alertmanager, terraform test (Docker) |
| `make annotate` | [VM] | Аннотация в Grafana с тегом deploy: TEXT="..." (видна на дашбордах) |
| `make silence` | [VM] | Заглушить алерт: ALERT=<имя> [DURATION=2h] [COMMENT="текст"] |
| `make silences` | [VM] | Активные silence в Alertmanager |
| `make unsilence` | [VM] | Снять silence: ID=<id> (см. make silences) |
| `make maintenance-on` | [VM] | Режим обслуживания: тишина для всех алертов, кроме heartbeat [DURATION=1h] [COMMENT="..."] |
| `make maintenance-off` | [VM] | Досрочно выключить режим обслуживания |
| `make backup` | [VM] | Бэкап: VictoriaMetrics, PostgreSQL, Grafana, Alertmanager, конфиги/CA (+MinIO) |
| `make backup-verify` | [VM] | Проверить бэкап восстановлением (временный PostgreSQL, SHA256): [BACKUP=<timestamp>] |
| `make backup-list` | [VM] | Список локальных бэкапов на VM |
| `make backup-pull` | [HOST] | Выгрузить бэкапы с VM в ./backups/vm/ |
| `make backup-push` | [HOST] | Вернуть бэкап с хоста на VM для DR (BACKUP=<timestamp>) |
| `make backup-host-secrets` | [HOST] | Архив CA, terraform state и tfvars в ./backups/host (зашифруйте!) |
| `make backup-timer-install` | [VM] | Установить systemd timer ежедневного бэкапа (sudo) |
| `make backup-offsite` | [HOST] | Копия бэкапов вне VM: pull + SHA256 последнего + ротация + отметка на VM |
| `make backup-offsite-schedule` | [HOST] | Расписание make backup-offsite на хосте (systemd --user / launchd / cron) [ARGS=--print] |
| `make deadman-install` | [VM] | Установить таймер внешнего dead man's switch (sudo; URL — переменная Terraform deadman_url) |
| `make deadman-check` | [VM] | Решение dead man's switch прямо сейчас, без запросов наружу |
| `make deadman-test` | [VM] | Учебный /fail во внешний сервис: проверить, что он будит (минуту спустя — снова up) |
| `make restore` | [VM] | Восстановление: BACKUP=<timestamp> [ARGS="--only pg --yes"] |
| `make dashboards` | [HOST] | Скачать community-дашборды grafana.com (ARGS=--update), затем make sync |
| `make grafana-rbac` | [VM] | Пример ролей/прав Grafana: команды SRE/Developers, пользователи sre/dev |
| `make grafana-reset-admin` | [VM] | Сбросить пароль admin Grafana на значение из секрета Terraform |
| `make psql` | [VM] | psql в БД demo (суперпользователь postgres) |
| `make chaos-health` | [VM] | Chaos 1: все /health и scrape targets (up == 1) |
| `make chaos-cpu` | [VM] | Chaos 2a: нагрузка CPU (ARGS="секунды", по умолчанию 840 — модель обнаружения) |
| `make chaos-disk` | [VM] | Chaos 2b: временный файл до N% диска (ARGS="процент секунды") |
| `make chaos-app-down` | [VM] | Chaos 3a: остановка контейнера demo-app (ARGS="секунды") |
| `make chaos-errors` | [VM] | Chaos 3b: всплеск 5xx (ARGS="секунды доля") |
| `make chaos-latency` | [VM] | Chaos 3c: рост задержки (ARGS="секунды мс") |
| `make chaos-slo` | [VM] | Chaos 3d: длительные 5xx -> SLO burn rate page-алерт (ARGS="секунды доля") |
| `make chaos-ssh` | [VM] | Chaos 6: попытки SSH несуществующим юзером -> алерт по логам (ARGS="число попыток") |
| `make chaos-cardinality` | [VM] | Chaos 7: взрыв кардинальности demo-app -> series_limit vmagent (ARGS="секунды рядов") |
| `make chaos-basic-auth` | [VM] | Chaos 8: перебор пароля Basic Auth на edge -> алерт по логам nginx (ARGS="число запросов") |
| `make chaos-alert` | [VM] | Chaos 4: vmalert -> Alertmanager -> Telegram/Mailpit + resolved |
| `make chaos-correlation` | [VM] | Chaos 5: запрос с request_id через nginx и поиск его логов |
| `make detection-report` | [VM] | Журнал замеров времени обнаружения: этапы, бюджеты, медианы |
| `make detection-model` | [HOST\|VM] | Модель времени обнаружения по всем алертам (ручка на каждую задержку) |
| `make coverage` | [HOST\|VM] | Покрытие правил алертинга unit-тестами и e2e-сценариями (таблица по алертам) |
| `make alert-graveyard` | [VM] | «Кладбище алертов»: не срабатывали DAYS дней (30) и ничем не проверены |
| `make chaos-status` | [VM] | Текущее состояние chaos-режима demo-app |
| `make chaos-reset` | [VM] | Сбросить chaos-режим demo-app |
| `make tunnel` | [HOST] | SSH-туннель к отладочным портам (нужно enable_debug_ports=true) |
| `make tunnel-minio` | [HOST] | SSH-туннель к MinIO: S3 API :9000, обозреватель объектов :9001 (enable_minio=true) |
| `make clean` | [HOST\|VM] | Остановить стек, удалить неиспользуемые образы/кэш сборки, временные файлы |

#### Переменные .env.example

| Переменная | Значение по умолчанию | Где используется |
|------------|----------------------|------------------|
| `STACK_PREFIX` | `obs` | `configs/alloy/config.alloy`, `configs/vmagent/vmagent.yml`, `docker-compose.minio.yml`, `docker-compose.yml` |
| `COMPOSE_FILE` | `docker-compose.yml` | Docker Compose CLI, `docker-compose.minio.yml`, `scripts/lib/common.sh`, `scripts/lint.sh`, `terraform/templates/stack.env.tftpl` |
| `COMPOSE_PROFILES` | `<пусто>` | Docker Compose CLI, `docker-compose.minio.yml`, `scripts/backup.sh`, `scripts/lib/common.sh`, `scripts/lint.sh` |
| `TZ` | `UTC` | `configs/alertmanager/alertmanager.offline.yml`, `configs/alertmanager/alertmanager.yml`, `docker-compose.minio.yml`, `docker-compose.yml` |
| `LAB_DOMAIN` | `lab.local` | `configs/alertmanager/alertmanager.offline.yml`, `configs/nginx/templates/lab.conf.template`, `configs/vmagent/vmagent.yml`, `docker-compose.yml` |
| `VM_IP` | `192.168.56.10` | `scripts/backup-offsite.sh`, `scripts/chaos-test.sh`, `scripts/doctor.sh`, `scripts/grafana-rbac.sh` |
| `EDGE_BIND_IP` | `192.168.56.10` | `docker-compose.yml`, `scripts/chaos-test.sh`, `scripts/verify.sh`, `terraform/templates/stack.env.tftpl` |
| `DOCKER_HOST_GATEWAY_IP` | `172.17.0.1` | `docker-compose.yml`, `scripts/vm-bootstrap.sh`, `terraform/templates/stack.env.tftpl` |
| `VM_RETENTION` | `30d` | `configs/vmalert/rules/alerts-host.yml`, `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VL_RETENTION` | `14d` | `configs/vmalert/rules/alerts-host.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VL_MAX_DISK_USAGE` | `8GiB` | `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VMAGENT_MAX_DISK_USAGE` | `1GB` | `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VT_RETENTION` | `7d` | `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VT_MAX_DISK_USAGE` | `4GiB` | `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VMAGENT_MAX_HOURLY_SERIES` | `200000` | `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VMAGENT_MAX_DAILY_SERIES` | `500000` | `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `VMAGENT_SERIES_LIMIT_PER_TARGET` | `20000` | `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `OTEL_TRACES_SAMPLE_RATIO` | `1` | `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `ALERTMANAGER_CONFIG` | `alertmanager.yml` | `configs/alertmanager/alertmanager.offline.yml`, `configs/alertmanager/alertmanager.yml`, `docker-compose.yml`, `scripts/chaos-test.sh` |
| `ALERT_ENV` | `lab` | `configs/vmagent/vmagent.yml`, `docker-compose.yml`, `terraform/templates/stack.env.tftpl` |
| `GRAFANA_ADMIN_USER` | `admin` | `docker-compose.yml`, `scripts/annotate.sh`, `scripts/grafana-rbac.sh`, `scripts/verify.sh` |
| `NGINX_RATE_LIMIT_RPS` | `20` | `configs/nginx/templates/lab.conf.template`, `docker-compose.yml`, `scripts/lint.sh`, `terraform/templates/stack.env.tftpl` |
| `TRAFFIC_RPS` | `5` | `configs/vmalert/rules/alerts-containers.yml`, `configs/vmalert/rules/alerts-selfmon.yml`, `docker-compose.yml`, `scripts/traffic-gen.sh` |
| `DEMO_APP_VERSION` | `1.0.0` | `docker-compose.yml`, `scripts/annotate.sh`, `terraform/templates/stack.env.tftpl` |
| `BACKUP_ROOT` | `/var/backups/obs-lab` | `configs/vmalert/rules/alerts-host.yml`, `docker-compose.minio.yml`, `docker-compose.yml`, `scripts/backup-offsite.sh` |
| `BACKUP_RETENTION_DAYS` | `7` | `scripts/backup-offsite.sh`, `scripts/backup.sh`, `terraform/templates/stack.env.tftpl` |
| `MINIO_ROOT_USER` | `obs-minio` | `docker-compose.minio.yml`, `terraform/templates/stack.env.tftpl` |
| `MINIO_BUCKET` | `obs-backups` | `docker-compose.minio.yml`, `scripts/backup.sh`, `scripts/restore.sh`, `terraform/templates/stack.env.tftpl` |

#### Переменные Terraform

| Переменная | Есть в terraform.tfvars.example |
|------------|---------------------------------|
| `vm_host` | ✅ |
| `vm_ssh_port` | ✅ |
| `vm_user` | ✅ |
| `ssh_private_key_path` | ✅ |
| `ssh_use_agent` | ✅ |
| `remote_dir` | ✅ |
| `host_min_cpus` | ✅ |
| `host_min_memory_mb` | ✅ |
| `host_min_free_disk_gb` | ✅ |
| `stack_prefix` | ✅ |
| `lab_domain` | ✅ |
| `extra_san_dns_names` | ✅ |
| `edge_bind_ip` | ✅ |
| `allowed_cidrs` | ✅ |
| `docker_host_gateway_ip` | ✅ |
| `docker_networks` | ✅ |
| `docker_volumes` | ✅ |
| `timezone` | ✅ |
| `vm_retention` | ✅ |
| `vl_retention` | ✅ |
| `vl_max_disk_usage` | ✅ |
| `vmagent_max_disk_usage` | ✅ |
| `vt_retention` | ✅ |
| `vt_max_disk_usage` | ✅ |
| `vmagent_max_hourly_series` | ✅ |
| `vmagent_max_daily_series` | ✅ |
| `vmagent_series_limit_per_target` | ✅ |
| `otel_traces_sample_ratio` | ✅ |
| `alerting_mode` | ✅ |
| `alert_env` | ✅ |
| `telegram_bot_token` | ✅ |
| `telegram_chat_id` | ✅ |
| `deadman_url` | ✅ закомментирована (секрет — лучше TF_VAR_deadman_url) |
| `grafana_admin_user` | ✅ |
| `basic_auth_user` | ✅ |
| `nginx_rate_limit_rps` | ✅ |
| `traffic_rps` | ✅ |
| `demo_app_version` | ✅ |
| `enable_minio` | ✅ |
| `minio_root_user` | ✅ |
| `minio_bucket` | ✅ |
| `enable_debug_ports` | ✅ |
| `backup_root` | ✅ |
| `backup_retention_days` | ✅ |
| `ca_validity_days` | ✅ |
| `server_cert_validity_days` | ✅ |
| `cert_early_renewal_days` | ✅ |

#### Docker secrets

| Secret | Источник |
|--------|----------|
| `grafana_admin_password` | Terraform `local_sensitive_file.secret["grafana_admin_password"]` |
| `grafana_secret_key` | Terraform `local_sensitive_file.secret["grafana_secret_key"]` |
| `postgres_superuser_password` | Terraform `local_sensitive_file.secret["postgres_superuser_password"]` |
| `app_db_password` | Terraform `local_sensitive_file.secret["app_db_password"]` |
| `pg_exporter_password` | Terraform `local_sensitive_file.secret["pg_exporter_password"]` |
| `telegram_bot_token` | Terraform `local_sensitive_file.secret["telegram_bot_token"]` |
| `telegram_chat_id` | Terraform `local_sensitive_file.secret["telegram_chat_id"]` |
| `minio_root_password` | Terraform `local_sensitive_file.secret["minio_root_password"]` |

<!-- END:CHECKLIST -->
