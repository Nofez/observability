# Первый живой запуск: порядок, приёмка и журнал

Весь код стенда написан и сверен **чтением** — ни одна часть никогда не запускалась. Внешнее ревью 1.1.0 показало, чем это опасно: текст внутренне непротиворечив и расходится не с собой, а с реальностью (блокер `make lint` нашёлся только при реальном запуске shellcheck). Этот документ превращает первый запуск в эксперимент с заранее записанными ожиданиями: каждая строка ниже либо подтверждается, либо даёт находку.

## 1. Порядок

Порядок выбран так, чтобы дешёвые проверки шли первыми, а самый длинный сквозной путь — когда всё остальное уже подтверждено. `make lint` и `make test` идут **до** `make bootstrap` намеренно: они не трогают VM, и любая их ошибка — ошибка конфигурации, а не развёртывания. Если начать с развёртывания, первая же красная строка будет неоднозначной: сломан конфиг, сеть VM или образ — уже не понять.

| # | Шаг `[HOST]` | Что подтверждает | Ожидаемо | Если нет |
|---|--------------|------------------|----------|----------|
| 1 | `make doctor` | инструменты хоста, ключ, SSH до VM | 0 FAIL (до bootstrap — FAIL у SSH и CA ожидаемы) | README 6.1 |
| 2 | `make lint` | <!--n:lint_checks-->21<!--/n--> статическая проверка, в том числе 11, которые никогда не исполнялись: `terraform`, `tflint`, `vmalert`, `alertmanager`, `alloy`, `nginx`, `trivy`, `secrets`, `rules-test`, `am-routes`, `terraform-test`. Нужен интернет: `terraform init -backend=false` тянет провайдеры, каждая проверка — свой образ | все PASS | Ошибку проверки — в журнал (раздел 4), исправление — в отдельный коммит |
| 3 | `make test` | unit-тесты правил (<!--n:expected_alerts-->71<!--/n--> ожидаемых алертов), маршруты Alertmanager, `terraform test` | все PASS | Расхождение значения или аннотации — сначала проверьте модель в тесте, потом правило |
| 4 | `make bootstrap`, `make apply`, `make sync`, `make up` | развёртывание | 44 ресурса Terraform (v1.4: плюс файл `deadman_url`), все контейнеры `healthy` | README 9 |
| 5 | `make verify` | 9 разделов, включая **допущения** (раздел 9/9: нужные правилам метрики существуют) | ~85 PASS, 0 FAIL, 0 WARN | WARN в разделе 9 — правило молча мертво: в журнал и в `docs/blind-spots.md` |
| 6 | `make chaos-alert` | чистая задержка конвейера алертинга: триггер → vmalert → Alertmanager → канал | уведомление ≤ 120 с (бюджет) | Этап с «!» в выводе — ручка, которую смотреть |
| 7 | `make chaos-app-down` | первый сценарий с реальным сбоем — **самая дешёвая проверка всей цепочки целиком**: сбой → scrape → правило → Alertmanager → канал за три минуты, без окон и recording rules | `DemoAppDown` ≤ 180 с | README 7.2 |
| 8 | `make chaos-slo` | самый длинный сквозной путь: инъекция → SLI → burn rate → page → доставка | ≤ 900 с (модель: порог 1h-окна ~518 с + `for: 2m`) | README 7.6 |
| 9 | `make backup`, затем `make backup-verify` и `make backup-offsite` | бэкап, восстановление дампа во временный PostgreSQL и проверенная копия на хосте | `obs_backup_verify_last_status 1`, на VM есть `obs_backup_offsite_newest_backup_timestamp_seconds` | README 8.5, 8.6 |
| 9a | `make deadman-install`, `make deadman-check`, `make deadman-test` (если задан `deadman_url`) | внешний dead man's switch: решение «цепочка жива» и канал внешнего сервиса | `deadman-check` — «цепочка жива»; после `deadman-test` пришло уведомление «down», через минуту — «up» | README 10.2, ADR-0012 |
| 10 | остальные `make chaos-*` | e2e-покрытие и бюджеты | все в бюджете | `make detection-report` |
| 11 | `make coverage`, через 30 дней — `make alert-graveyard` | покрытие правил и мёртвые правила | unit ≥ <!--n:unit_pct-->82<!--/n--> %, critical — все | README 2.9 |

## 2. Что проверить руками

Автоматически это не проверяется, но в 1.1.0–1.4.0 построено на допущениях:

- [ ] **Сервисный граф VictoriaTraces** (`-servicegraph.enableTask=true`): Grafana → Explore → VictoriaTraces → вкладка Service Graph показывает связь `demo-app → postgres`.
- [ ] **Jaeger API как источник данных и `tracesToLogsV2`**: откройте трейс из панели «Последние трейсы» (Demo App — RED) → у спана есть кнопка «Logs for this span», она открывает логи с тем же `trace_id`.
- [ ] **Derived field «лог → трейс»**: Logs Explorer → строка лога demo-app → поле `trace_id` → ссылка «Открыть трейс» открывает трейс.
- [ ] **База часовых поясов в Alertmanager**: `make verify`, раздел 4, строка «зона … найдена»; при `timezone` ≠ UTC проверьте, что info-алерт ночью не пришёл.
- [ ] **`-rule.defaultRuleType=vlogs` против реального LogsQL**: `make verify`, раздел 4 — `vmalert-logs: правил N; ошибки: нет`; затем `make chaos-ssh`.
- [ ] **Формат `docker compose ps --format json`**: `make verify`, раздел 1 перечисляет контейнеры со статусами (а не одну строку ошибки разбора).
- [ ] **API поиска Mailpit** (офлайн-режим): `make verify`, раздел 9 — строка про Mailpit; `make chaos-alert` находит письмо.
- [ ] **Метрики лимитеров vmagent** (`scrape_series_*`, `vmagent_*_series_limit_*`): `make verify`, раздел 9; затем `make chaos-cardinality`.
- [ ] **Пути бинарей для `-healthcheck` в distroless-образах** (`/victoria-logs-prod`, `/victoria-traces-prod`): `docker compose ps` — VictoriaLogs и VictoriaTraces `healthy`, а не `unhealthy` при рабочем UI (Troubleshooting 9.17). Неверный путь не ломает сервис, но держит контейнер «нездоровым» — и `depends_on: service_healthy` ждёт вечно.
- [ ] **`exported_`-метки vmalert**: при конфликте метки правила с меткой ряда (разные значения) исходная сохраняется как `exported_<имя>` — на этом стоят тесты `VMAlertRuleEvaluationErrors` (`exported_alertname`) и `VMAlertConfigReloadFailed` для vmalert-logs (`exported_service`). Если в `make test` упали только они — vmalert-tool ведёт себя не так, как описано: уточните ожидания и строку в README 9.18.
- [ ] **Как быстро Alertmanager забывает `Watchdog`** (dead man's switch): `docker compose stop vmalert`, затем раз в минуту `make deadman-check` — через сколько минут появилась строка «нет Watchdog» (ожидание: ≈ 4 мин, `endsAt` ≈ 4 интервала группы). Затем `docker compose start vmalert`.
- [ ] **Временные метки ALERTS и `evalDelay`**: модель считает, что каждый слой recording rules добавляет свой `evalDelay`. Сравните этап «pending» у `chaos-errors` (правило поверх recording rule) с моделью: если факт стабильно меньше модели на ~30 с, слой записи `evalDelay` не добавляет — уточните R в `scripts/detection-model.sh`.

## 3. Модель против замера

Модель (`make detection-model`) — опровержимое предсказание. Для каждого сценария запишите факт и сравните. Числа модели в таблице пересчитывает `readme-sync.sh` из `scripts/detection-model.sh --check` — они не устаревают вместе с конфигом:

| Сценарий | Алерт | Модель «без окна», с | Накопление окна, с | Бюджет, с | Факт (итого), с | Этап с «!» | Вывод |
|----------|-------|---------------------:|-------------------:|----------:|----------------:|------------|-------|
| alert-e2e | ChaosE2ETest | <!--n:model_alert_e2e-->50<!--/n--> | <!--n:acc_alert_e2e-->0<!--/n--> | <!--n:budget_alert_e2e-->120<!--/n--> | | | |
| app-down | DemoAppDown | <!--n:model_app_down-->145<!--/n--> | <!--n:acc_app_down-->0<!--/n--> | <!--n:budget_app_down-->180<!--/n--> | | | |
| errors | DemoAppHigh5xxRate | <!--n:model_errors-->285<!--/n--> | <!--n:acc_errors-->30<!--/n--> | <!--n:budget_errors-->360<!--/n--> | | | |
| latency | DemoAppHighLatencyP95 | <!--n:model_latency-->465<!--/n--> | <!--n:acc_latency-->15<!--/n--> | <!--n:budget_latency-->540<!--/n--> | | | |
| disk | HostDiskSpaceLow | <!--n:model_disk-->465<!--/n--> | <!--n:acc_disk-->0<!--/n--> | <!--n:budget_disk-->510<!--/n--> | | | |
| cpu | HostHighCpuUsage | <!--n:model_cpu-->465<!--/n--> | <!--n:acc_cpu-->255<!--/n--> | <!--n:budget_cpu-->780<!--/n--> | | | |
| slo | SLOErrorBudgetBurnPage | <!--n:model_slo-->295<!--/n--> | <!--n:acc_slo-->518<!--/n--> | <!--n:budget_slo-->900<!--/n--> | | | |
| ssh | SSHBruteForceDetected | <!--n:model_ssh-->165<!--/n--> | <!--n:acc_ssh-->120<!--/n--> | <!--n:budget_ssh-->300<!--/n--> | | | |
| basic-auth | EdgeBasicAuthBruteForce | <!--n:model_basic_auth-->165<!--/n--> | <!--n:acc_basic_auth-->0<!--/n--> | <!--n:budget_basic_auth-->240<!--/n--> | | | |
| cardinality | ScrapeTargetSeriesLimitExceeded | <!--n:model_cardinality-->210<!--/n--> | <!--n:acc_cardinality-->0<!--/n--> | <!--n:budget_cardinality-->240<!--/n--> | | | |

Если факт систематически меньше модели — модель слишком осторожна (это нормально, она — граница сверху). Если факт **больше** модели на каком-то этапе — модель неверна или на стенде есть неучтённая задержка: это находка.

## 4. Журнал первого запуска

Заполните и закоммитьте как `docs/first-run-log-<дата>.md` — это первая реальная точка отсчёта стенда.

```text
Дата / автор:
Хост (ОС, Docker, Terraform), VM (ОС, vCPU/RAM/диск):
Версия стенда (git rev):

Шаг | Результат (PASS/FAIL/WARN) | Находка | Исправление (коммит)
----|----------------------------|---------|---------------------
1 make doctor   |  |  |
2 make lint     |  |  |
3 make test     |  |  |
4 развёртывание |  |  |
5 make verify   |  |  |
...

Ручные проверки (раздел 2): отмечено N из M; не подтвердилось:
Модель против замера (раздел 3): сценариев в бюджете N из M; расхождения:
Изменения в docs/blind-spots.md:
```

Находки, которые меняют поведение стенда, — в `CHANGELOG.md`; новые слепые зоны — в [`docs/blind-spots.md`](blind-spots.md).
