# Changelog

Формат — [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/), версии — [SemVer](https://semver.org/lang/ru/).
Все версии написаны и сверены статически, **без запуска** (см. README, раздел 13).

## [1.4.0] — 2026-12-20

Ответ на ревью 1.3.0: стенд, который умер целиком, теперь может об этом рассказать, а модель времени обнаружения
больше не берёт ни одного умолчания молча. Исправлялись классы ошибок, а не отдельные случаи.

### Исправлено

- **Модель обнаружения занижала S двум алертам**: `ContainerMemoryNearLimit` читает cAdvisor (30 с) через recording
  rule — граница 8 мин, а не 7m45s; `VMAgentDown` живёт на независимом scrape `configs/victoriametrics/scrape.yml` с
  глобальными 30 с — 3m40s. Причина — молчаливые умолчания; исправлен класс (см. «Изменено»).
- `scripts/vm-bootstrap.sh`: проверка swap `swapon --show | grep -q .` под `pipefail` могла вернуть 141 (SIGPIPE) на
  включённом swap — теперь `[[ -n "$(swapon --show --noheadings)" ]]`. Тот же класс — ранний выход читателя в
  конвейере — убран в `backup-verify.sh`, `grafana-rbac.sh`, `lint.sh` и `readme-sync.sh` (`awk … exit` по файлу,
  `$(…)` вместо `| head`/`| grep -q`).
- README, раздел 1: «≈ 65 alerting rules» устарело — числа в прозе README, `docs/blind-spots.md` и
  `docs/first-run.md` теперь считает `readme-sync.sh` (`<!--n:ключ-->`), `--check` ловит расхождение.
- `vmalert`: `-rule.evalDelay=30s` задан явно, а не берётся из апстрима — на нём стоит модель.
- README обещал, что токен Telegram можно задать через `TF_VAR_telegram_bot_token` вместо строки в tfvars, но строка,
  скопированная из примера, **перекрывает** переменную окружения (порядок приоритетов Terraform) — токен молча
  оставался `CHANGE_ME`. Текст исправлен, `make doctor` предупреждает о конфликте для `telegram_*` и `deadman_url`,
  а пример `deadman_url` в `terraform.tfvars.example` закомментирован.

### Добавлено

- **Внешний dead man's switch** (opt-in, ADR-0012, README 10.2): `scripts/deadman-ping.sh` по таймеру
  `systemd/obs-deadman.{service,timer}` раз в минуту проверяет в Alertmanager `Watchdog`, `LogsWatchdog` и отсутствие
  `AlertmanagerNotificationsFailing`, пингует внешний сервис (healthchecks.io, Better Stack), при беде шлёт `/fail` с
  причиной. Переменная Terraform `deadman_url` (sensitive, пусто — выключено), цели `make deadman-install`,
  `deadman-check`, `deadman-test`, textfile-метрики `obs_deadman_*`, алерт `DeadManSwitchPingFailing`, WARN в
  `make verify` и `make doctor`. Закрывает шесть строк реестра слепых зон.
- **Копии бэкапов вне VM** (README 8.6): `make backup-offsite` — pull, проверка `SHA256SUMS` уже на хосте, ротация
  (`OFFSITE_KEEP`), отметка на VM (`obs_backup_offsite_*`) только после успешной проверки; `make
  backup-offsite-schedule` — systemd --user, launchd или строка cron; алерт `BackupOffsiteTooOld` (RPO при потере VM
  > 50 ч).
- **Четыре дешёвых алерта из реестра слепых зон**: `HostInodesLow`, `HostRootFilesystemReadOnly` (critical),
  по логам — `SSHLoginFromPublicAddress`, `SudoAuthFailure`; пятый — `EdgeBasicAuthBruteForce` (401 по `remote_addr`)
  с chaos-сценарием `make chaos-basic-auth` и строкой в `tests/e2e/scenarios.txt`.
- **Unit-тесты**: последний critical без теста (`VMAlertNotifierErrors`) и три партии warning/info — 30 новых кейсов
  (ожидаемых алертов в тестах — 69 вместо 40), покрытие unit-тестами с 51 % до 81 % при 83 алертах вместо 76;
  храповик `tests/alert-coverage.min` поднят до 81. Без unit-теста остались 13 алертов: по логам (vmalert-tool не
  умеет VictoriaLogs) и на `time()`.
- **Инвариант critical** в `scripts/alert-coverage.sh --check`: у каждого алерта со старшей severity critical
  (включая двухуровневые warning/critical) должен быть позитивный unit-тест — первый же critical без теста роняет
  `make lint`. Severity алерта в отчётах покрытия — старшая из его правил, а не первая встреченная.
- `ci/detection-jobs.txt` — явные job для правил, где модель не выводит его из выражения, с причиной.
- `terraform test`: `rejects_plain_http_deadman_url`, проверка, что switch по умолчанию выключен.
- ADR-0012 (внешний dead man's switch).
- README 9.18: метка `exported_<имя>` в алерте — конфликт метки правила с меткой ряда при разных значениях (так
  vmalert сохраняет исходное значение); тест `VMAlertConfigReloadFailed` для vmalert-logs ожидает её явно, а
  `DeadManSwitchPingFailing` своей метки `service` не задаёт.

### Изменено

- **Строгий режим модели обнаружения** (`scripts/detection-model.sh`, проверка `model` в `make lint` вместо
  `budgets`): S — транзитивно через recording rules по обоим scrape-конфигам; отсутствие `-rule.evalDelay`,
  `-evaluationInterval` или `global.scrape_interval` — ошибка; правило без выводимого job — ошибка, пока оно не
  описано в `ci/detection-jobs.txt`; в `or` — самая быстрая ветвь, в ветви — самая медленная, правая часть `unless`
  не участвует.
- **Бюджет сценария — потолок, а не пол**: `tests/e2e/scenarios.txt` получил поле «накопление окна» при силе
  инъекции сценария; проверка требует «граница без окна + накопление ≤ бюджет» и «накопление ≤ W» (формат —
  пять полей через `;`, сигнал — пятое).
- `docs/first-run.md`: `make lint`/`make test` до развёртывания — чтобы отделить ошибки конфигурации от ошибок
  развёртывания; `chaos-app-down` — самая дешёвая проверка всей цепочки; ручные проверки путей `-healthcheck` и
  того, как быстро Alertmanager забывает `Watchdog`; таблица «модель против замера» генерируется.
- `docs/blind-spots.md`: сводка считается по таблице; новые и переведённые строки (см. «Добавлено»); граница
  `ContainerMemoryNearLimit` — 8 мин; строка `vmagent`.
- `make doctor` — раздел 6 «Страховки вне VM»; `make verify` — статус dead man's switch и допущения для новых правил.

### Обновление с 1.3.0

1. `[HOST]` `make lint` и `make test` — проверка называется `model` (была `budgets`), формат `tests/e2e/scenarios.txt`
   — пять полей; свои сценарии допишите полем накопления (0, если порог пересекается сразу).
2. `[HOST]` `make apply` (новый файл секрета `deadman_url`, пустой по умолчанию), `make sync && make up` — новые
   правила и `-rule.evalDelay=30s` у vmalert.
3. `[HOST]` Dead man's switch (по желанию): проверка во внешнем сервисе (period 1 min, grace 5 min, канал — не тот же
   Telegram), `export TF_VAR_deadman_url=…`, `make apply`, `make deadman-install`, `make deadman-test`.
4. `[HOST]` `make backup-offsite`, затем `make backup-offsite-schedule`.

## [1.3.0] — 2026-12-20

Наблюдаемость, которая измеряет себя: стенд выдаёт числа, которые можно опровергнуть (README 2.9, ADR-0010).

### Добавлено

- **Модель времени обнаружения** `scripts/detection-model.sh` (`make detection-model`): для каждого алерта — верхняя
  граница задержки от сбоя до уведомления, разложенная по ручкам: scrape_interval (S), слои recording rules (R),
  `-rule.evalDelay` (D), такт группы (G), окно выражения (W), `for` (F), `group_wait` (N). Таблица генерируется в
  README 2.9; граница по каждому правилу — в таблице алертов раздела 15.
- **Замер времени обнаружения** `scripts/lib/detection.sh`: каждый chaos-сценарий фиксирует момент инъекции и
  отметки «сигнал в TSDB → pending → firing → уведомление» по часам VM, сравнивает этапы с моделью и итог — с
  бюджетом из `tests/e2e/scenarios.txt`; журнал на VM, `make detection-report`, textfile-метрики
  `obs_detection_*`, алерты `DetectionLatencyBudgetExceeded` и `DetectionScenarioMissed`, SLI
  `obs:detection_runs_within_budget:ratio_30d` против цели 90 %.
- **Покрытие правил алертинга** `scripts/alert-coverage.sh` (`make coverage`): уровни none / unit / e2e, порог-храповик
  `tests/alert-coverage.min` (проверка `coverage` в `make lint` и CI), метрики `obs_alert_coverage*` (пишет `make up`),
  алерт `AlertCoverageBelowThreshold`, отчёт «кладбище алертов» `make alert-graveyard`.
- **24 новых unit-теста правил** (`tests/vmalert/{app,host,selfmon}.test.yml`, новые `postgres`, `containers`,
  `blackbox`, `measurement`): покрытие unit-тестами с 16 % до 51 % алертов.
- Проверка `budgets` в `make lint`: бюджет сценария не может быть меньше модели — изменение ручки становится
  регрессионным тестом.
- `make verify`, раздел 9 «Допущения»: метрики, без которых правила молча мертвы (`pg_stat_activity_max_tx_duration`,
  `scrape_series_*`, `otelcol_exporter_*`, `node_filesystem_readonly`, …), и формат API Mailpit — WARN вместо догадки.
- `docs/blind-spots.md` — реестр слепых зон: 55 режимов отказа, чем и за сколько обнаруживается каждый и что стенд
  не видит (главное — цепочка доставки алертов без внешнего dead man's switch).
- `docs/first-run.md` — протокол первого живого запуска: порядок, ручные проверки допущений, «модель против замера»,
  шаблон журнала.
- **Статический бюджет кардинальности** `scripts/label-lint.sh` (проверка `labels` в `make lint` и CI): метки с
  неограниченным доменом (`id`, `path`, `ip`, `request_id`, `trace_id`, …) в метриках приложения, целях vmagent,
  правилах и потоках Alloy запрещены вне `ci/label-allowlist.txt`; каждое новое измерение (источник + метка) против
  `ci/label-baseline.txt` попадает в дифф и требует ревью домена значений.
- CI-job `measurement` (стадия `static`): `coverage`, `budgets`, `labels`.
- ADR-0010 (измеряемая наблюдаемость), ADR-0011 (листинги вне README).

### Обновление с 1.2.0

1. `[HOST]` `make sync && make up` — новые правила (`obs-selfmon-measurement`), метрики покрытия в textfile.
2. `[HOST]` `make lint` (новые проверки `coverage`, `budgets`, `labels`), `make test` (8 файлов тестов).
3. `[HOST]` `make chaos-alert`, затем остальные сценарии — первые замеры; `make detection-report`.

### Изменено

- **Длительности chaos-сценариев выведены из модели**: модель показала, что `HostHighCpuUsage` при 100 % CPU
  срабатывает через ~12 минут (rate по окну 5m + `for: 5m` + слой записи + evalDelay), а `chaos-cpu` держал нагрузку
  7 минут — алерт не мог успеть. По умолчанию теперь: cpu 840 с, disk 540 с, errors 420 с, latency 600 с.
- В метриках замеров метка алерта — `alert`, а не `alertname`: её vmalert перезаписывает именем правила.

## [1.2.0] — 2026-12-20

### Добавлено

- **Защита от взрыва кардинальности** (README 2.8): лимиты vmagent `-remoteWrite.maxHourlySeries`,
  `-remoteWrite.maxDailySeries`, `-promscrape.seriesLimitPerTarget` и `series_limit: 2000` для demo-app;
  переменные `vmagent_max_hourly_series`, `vmagent_max_daily_series`, `vmagent_series_limit_per_target`
  (Terraform, `.env`); алерты `ScrapeTargetSeriesLimitExceeded`, `ScrapeTargetSeriesNearLimit`,
  `VMAgentSeriesLimitDropping`, `VMAgentSeriesLimitNearlyReached` с runbooks и unit-тестами.
- Сценарий `make chaos-cardinality` (Chaos 7): режим demo-app `POST /admin/chaos/cardinality` отдаёт N синтетических
  рядов `app_chaos_cardinality_series{series_id}` на время; после сценария vmagent перезапускается (сброс лимитера).
- terraform test `rejects_tiny_series_limit`.
- `.gitattributes`: `docs/LISTINGS.md` помечен как сгенерированный (свёрнут в ревью, `-diff`), драйвер `diff=yaml`
  для `*.yml`; `make git-setup` настраивает заголовки ханков (ближайший сервис / алерт / job).
- `make verify`: проверка, что файл зоны `TZ` виден внутри Alertmanager (иначе тихие часы молча считаются в UTC).

### Изменено

- **Листинги файлов вынесены из README в `docs/LISTINGS.md`** (генерирует `readme-sync.sh`): README — с 873 КБ до
  ~180 КБ, правка кода больше не раздувает его дифф. Генерируемые таблицы (файлы, сервисы, алерты и runbooks, тесты,
  цели, переменные) остались в README; разделы README собираются по общему механизму маркеров `BEGIN/END:<ИМЯ>`.
- CI: shellcheck 0.10.0 → 0.11.0 — та же версия, что в pre-commit (`shellcheck-py v0.11.0.1`).
- Офлайн-адреса Alertmanager (`smtp_from`, `smtp_hello`, `oncall-*`) больше не зависят от домена стенда:
  зарезервированная зона `obs-lab.invalid` (RFC 2606) — Mailpit принимает, наружу не уйдёт.
- cloud-init: без `fqdn` (имя VM не зависит от `lab_domain`), без `systemctl enable --now ssh` (на Ubuntu 24.04 SSH
  активируется сокетом; порт и харденинг — в `vm-bootstrap.sh`).
- README: раздел «Правки YAML» (yq вместо ручных сдвигов, `make git-setup`, ловушка `<<:` со списками);
  комментарий о ловушке у якоря `x-common` в `docker-compose.yml`; веб-консоль MinIO описана как обозреватель
  объектов (Community Edition), администрирование — `mc admin`.
- `scripts/chaos-test.sh`: справка печатает ровно шапку файла (не зависит от числа строк).

### Исправлено

Находки внешнего ревью 1.1.0 (часть проверок там была реально выполнена):

- **Блокер `make lint`:** `scripts/readme-sync.sh` — шаблон `*.env.example` перекрывал литералы `.env.example`
  и `make.env.example` (shellcheck SC2221/SC2222 под `-S warning` валил проверку `shell` и весь lint/CI).
- **`docs/` не попадал в бэкап:** `config.tar.gz` собирался из явного списка без `./docs` — после восстановления без
  git все ссылки `runbook_url` отдавали бы 404 ровно тогда, когда runbooks нужнее всего. `backup-verify.sh`
  теперь проверяет `./docs/runbooks/README.md` в архиве.
- **Тихие часы молча уезжали в UTC:** без базы зон в образе Alertmanager Go берёт UTC (для Киева 22:00–08:00
  превращалось в 00:00–10:00). База зон хоста смонтирована в контейнер, `tzdata` ставит `vm-bootstrap.sh`.
- **`doctor.sh`:** в ветке `tcp_open` без `timeout`/`nc` конвейер `ssh … | grep -q` под `pipefail` давал статус 141
  (SIGPIPE) — «порт закрыт» на открытом порту. Теперь here-string без конвейера.
- Дубль заголовка `X-Request-ID` (nginx + demo-app): `proxy_hide_header X-Request-ID`.
- Хардкод `lab.local` в runbook-аннотации `alerts-blackbox.yml` → `<домен>`.
- yamllint: строки длиннее 220 символов (regex cAdvisor в `vmagent.yml`, `-external.alert.source` в Compose)
  разбиты экранированными переводами строк в двойных кавычках — значение не меняется.
- `scripts/chaos-test.sh`, `scripts/silence.sh`: справка захватывала строки кода после шапки.

### Обновление с 1.1.0

1. `[VM]` На уже развёрнутой VM: `sudo apt-get install -y tzdata` (новые VM получают пакет из `vm-bootstrap.sh`).
2. `[HOST]` `make apply` — добавит в `.env` ключи `VMAGENT_MAX_HOURLY_SERIES`, `VMAGENT_MAX_DAILY_SERIES`,
   `VMAGENT_SERIES_LIMIT_PER_TARGET`.
3. `[HOST]` `make sync && make up` — пересоберёт demo-app (режим cardinality), перезапустит vmagent с лимитами,
   Alertmanager с базой зон и nginx без дубля `X-Request-ID`.
4. `[HOST]` `make git-setup` (один раз), `make lint`, `make test`, `make verify`, `make chaos-cardinality`.

## [1.1.0] — 2026-12-20

### Добавлено

- **Трейсинг** (ADR-0004): OpenTelemetry SDK в demo-app (серверные спаны FastAPI, клиентские спаны PostgreSQL,
  `trace_id`/`span_id` в JSON-логах, заголовок `X-Trace-ID`), приём OTLP в Alloy (`memory_limiter` → `batch` →
  OTLP/HTTP), хранилище **VictoriaTraces v0.13.0** (том `vt_data`, `VT_RETENTION`, `VT_MAX_DISK_USAGE`,
  `OTEL_TRACES_SAMPLE_RATIO`), источник Grafana `VictoriaTraces` (Jaeger API) с переходами «лог → трейс»
  (derived field) и «спан → логи» (tracesToLogsV2); панели трейсов на Demo App RED.
- **SLO** (ADR-0006): `configs/vmalert/rules/slo-demo-app.yml` — SLI доступности и задержки Items API на окнах
  5m…30d, цели, остаток error budget, burn rate; алерты `SLOErrorBudgetBurnPage` (critical) и
  `SLOErrorBudgetBurnTicket` (warning) по схеме multi-window multi-burn-rate; дашборд **Demo App — SLO & error
  budget** (`obs-demo-slo`); сценарий `make chaos-slo`.
- **Алерты по логам** (ADR-0007): сервис `vmalert-logs` (LogsQL, `configs/vmalert/rules-logs/`):
  `SSHBruteForceDetected`, `DemoAppErrorLogBurst`, `EdgeHttp5xxLogBurst`, `ContainerFatalLogs`, heartbeat
  `LogsWatchdog`, recording-правила «метрики из логов»; сценарий `make chaos-ssh`; панели на Logs Explorer.
- **Runbooks** (ADR-0009): `docs/runbooks/` — 69 файлов (по одному на алерт) + индекс; аннотация
  `runbook_url` у каждого правила; раздача `https://grafana.<домен>/runbooks/`; ссылка Runbook в Telegram и
  письмах; сверка покрытия в `scripts/readme-sync.sh`.
- **Тесты** (ADR-0008): unit-тесты правил `tests/vmalert/*.test.yml` (vmalert-tool), тесты маршрутизации
  `tests/alertmanager/routes.txt` (amtool), `terraform/tests/plan.tftest.hcl` (terraform test, plan +
  `mock_provider`); `make test`; CI-стадия `test`.
- **Безопасность цепочки поставок:** Trivy (Dockerfile/Terraform, уязвимости pip), gitleaks (`.gitleaks.toml`),
  `.pre-commit-config.yaml`, `renovate.json`; CI-стадия `security`.
- **Эксплуатация:** `make doctor` (предполётная проверка хоста), `make silence|silences|unsilence`,
  `make maintenance-on|off`, `make rotate-certs`, `make backup-verify` (восстановление дампа во временный
  PostgreSQL) + запуск после каждого бэкапа и алерт `BackupVerifyFailed`, аннотации деплоя в Grafana
  (`make up`, `make annotate`), тихие часы для info-алертов в Alertmanager.
- Алерты пайплайна трейсов `AlloyTracesExportFailing`, `AlloyTracesRefused`; self-monitoring vmalert-logs и
  VictoriaTraces.
- Документация: `docs/adr/` (9 ADR), разделы README 2.6, 2.7, 6 (`make doctor`), 7.6–7.9, 8.5, 9.0, 9.16–9.21.

### Изменено

- vmalert: `-external.url=https://grafana.<домен>`, ссылка «Source» → Grafana Explore с выражением правила
  (`-external.alert.source`).
- Шаблон Telegram: не больше 10 алертов в сообщении (лимит 4096 символов), ссылки Runbook.
- Alloy: уровни journald нормализуются к тем же значениям, что у Docker-логов (`error`, `warn`, `fatal`, `info`);
  Alloy подключён к сети `app` (приём OTLP).
- nginx: поле access-лога `host` переименовано в `http_host` (конфликт с меткой потока `host`).
- VictoriaLogs: Docker healthcheck через `-healthcheck` (v1.54+); docker-socket-proxy: `DISABLE_IPV6=1`.
- `make verify`: 8 разделов (трейсы, оба heartbeat, runbooks), ≈ 77 проверок.
- `scripts/lint.sh`: `alloy validate`, dryRun правил по логам, новые проверки `readme`, `rules-test`,
  `am-routes`, `terraform-test`, `trivy`, `secrets`; `ci/tool-versions.env`: vmalert-tool, trivy, gitleaks.
- Terraform: `required_version` — ≥ 1.7 (нужен `terraform test` с `mock_provider`); валидация `docker_volumes`
  (все тома Compose) и `otel_traces_sample_ratio`.

### Исправлено

- Описания self-monitoring алертов ссылались на несуществующую страницу целей vmagent через `vm.<домен>`.
- Runbook-аннотация `VMAlertRuleEvaluationErrors` указывала на `alerts.<домен>/vmalert/groups`; UI vmalert доступен
  через `vm.<домен>/vmalert/` (прокси VictoriaMetrics).
- Alloy: уровни journald переименовываются через `stage.match` по метке + `stage.static_labels`; записи без
  PRIORITY получают `info`.
- `scripts/doctor.sh`, `verify.sh`, `backup-verify.sh`: подстановки команд не обрывают скрипт под `pipefail`.

### Обновление с 1.0.0

1. `[HOST]` Если в `terraform.tfvars` переопределён `docker_volumes` — добавьте `"vt_data"` (иначе валидация остановит plan).
2. `[HOST]` `make apply` — создаст том `obs_vt_data`, добавит в `.env` ключи `VT_RETENTION`, `VT_MAX_DISK_USAGE`,
   `OTEL_TRACES_SAMPLE_RATIO` и передаст их на VM.
3. `[HOST]` `make sync && make up` — пересоберёт demo-app (OpenTelemetry), поднимет `victoriatraces` и `vmalert-logs`.
4. `[HOST]` `make backup-timer-install` — обновит unit с проверкой бэкапа (`ExecStartPost`).
5. `[HOST]` `make verify` и `make test`.

## [1.0.0] — 2026-12-19

### Добавлено

- Первая версия стенда: cloud-init и `vm-bootstrap.sh`; Terraform (CA/SAN, секреты, `.env`, сети и тома по
  `ssh://`, проверка готовности VM, передача артефактов); Docker Compose со стеком VictoriaMetrics, vmagent,
  vmalert, Alertmanager (Telegram / Mailpit), VictoriaLogs + Alloy, node_exporter, cAdvisor, blackbox,
  postgres_exporter, Grafana, nginx (TLS, Basic Auth, allowlist), демо-приложение FastAPI + PostgreSQL;
  бэкап/восстановление/DR, chaos-сценарии, `make verify`, `make lint` и GitLab CI; README с полными листингами.
