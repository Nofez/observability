# Runbooks — индекс

Один файл на алерт: `docs/runbooks/<ИмяАлерта>.md`. Каждое правило vmalert/vmalert-logs
содержит аннотацию `runbook_url: "{{ $externalURL }}/runbooks/<ИмяАлерта>.md"`;
`-external.url` обоих vmalert — `https://grafana.<LAB_DOMAIN>`, а nginx отдаёт этот каталог
по адресу `https://grafana.<LAB_DOMAIN>/runbooks/` (как текст, без рендера; тот же IP allowlist, что
у Grafana). Ссылка «Runbook» есть в сообщениях Telegram и письмах Mailpit.

Соответствие «алерт ↔ runbook» проверяет `scripts/readme-sync.sh` (таблица в чеклисте README):
новый алерт без runbook получит отметку ⚠️.

**Структура каждого runbook:** severity и условие → что это значит → влияние →
диагностика (команды с пометкой `[VM]`/`[HOST]`) → устранение → связанные алерты.

## Хост VM и бэкапы

Правила: `configs/vmalert/rules/alerts-host.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [BackupFailed](BackupFailed.md) | warning | `obs_backup_last_status == 0` (textfile collector) |
| [BackupOffsiteTooOld](BackupOffsiteTooOld.md) | warning | `time() - obs_backup_offsite_newest_backup_timestamp_seconds > 50 * 3600` 1 час (отметку ставит `scripts/backup-offsite.sh`) |
| [BackupTooOld](BackupTooOld.md) | warning | последний успешный бэкап старше 26 часов |
| [BackupVerifyFailed](BackupVerifyFailed.md) | warning | `obs_backup_verify_last_status == 0` (пишет `scripts/backup-verify.sh`) |
| [HostClockNotSynchronising](HostClockNotSynchronising.md) | warning | `node_timex_sync_status == 0` и `maxerror >= 16 s`, 10 минут |
| [HostClockSkew](HostClockSkew.md) | warning | \|смещение NTP\| > 50 мс и не уменьшается, 10 минут |
| [HostDiskIOSaturation](HostDiskIOSaturation.md) | warning | `rate(node_disk_io_time_seconds_total[5m]) > 0.9` 15 минут |
| [HostDiskSpaceLow](HostDiskSpaceLow.md) | warning, critical | свободно меньше 15% (warning, 5m) или 5% (critical, 2m) на записываемой ФС |
| [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md) | warning | `predict_linear(avail[6h], 24h) < 0` при свободных < 40%, 30 минут |
| [HostExporterDown](HostExporterDown.md) | critical | `up{job="node"} == 0` 2 минуты |
| [HostHighCpuUsage](HostHighCpuUsage.md) | warning | `instance:node_cpu_utilisation:ratio > 0.85` 5 минут |
| [HostHighLoad](HostHighLoad.md) | warning | `node_load5 / число vCPU > 2` 10 минут |
| [HostInodesLow](HostInodesLow.md) | warning | свободных inodes < 10% 5 минут (кроме tmpfs/overlay/squashfs и read-only ФС) |
| [HostMemoryHigh](HostMemoryHigh.md) | warning, critical | доступной памяти меньше 10% (warning, 5m) или 3% (critical, 2m) |
| [HostOomKillDetected](HostOomKillDetected.md) | warning | `increase(node_vmstat_oom_kill[10m]) > 0` |
| [HostRebooted](HostRebooted.md) | info | uptime VM меньше 10 минут (info) |
| [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md) | critical | `node_filesystem_readonly{mountpoint="/"} == 1` 1 минуту |
| [HostSwapHigh](HostSwapHigh.md) | warning | swap занят > 50% 15 минут |
| [HostSystemdUnitFailed](HostSystemdUnitFailed.md) | warning | `node_systemd_unit_state{state="failed"} == 1` 5 минут (юниты из `--collector.systemd.unit-include`) |

## Контейнеры

Правила: `configs/vmalert/rules/alerts-containers.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md) | warning | доля периодов CFS с троттлингом > 50% 15 минут |
| [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md) | warning | `service:container_memory_limit:ratio > 0.90` 5 минут |
| [ContainerOomKilled](ContainerOomKilled.md) | warning | `increase(container_oom_events_total[10m]) > 0` |
| [ContainerRestartLoop](ContainerRestartLoop.md) | warning | `changes(container_start_time_seconds[15m]) > 2` |

## PostgreSQL

Правила: `configs/vmalert/rules/alerts-postgres.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [PostgresDeadlocksDetected](PostgresDeadlocksDetected.md) | warning | `increase(pg_stat_database_deadlocks[10m]) > 0` |
| [PostgresDown](PostgresDown.md) | critical | `pg_up == 0` 1 минуту |
| [PostgresExporterDown](PostgresExporterDown.md) | warning | `up{job="postgres"} == 0` 2 минуты |
| [PostgresHighRollbackRatio](PostgresHighRollbackRatio.md) | warning | доля откатов транзакций в БД `demo` > 10% 10 минут |
| [PostgresLongRunningTransaction](PostgresLongRunningTransaction.md) | warning | `pg_stat_activity_max_tx_duration > 300` 2 минуты |
| [PostgresLowCacheHitRatio](PostgresLowCacheHitRatio.md) | warning | cache hit ratio БД `demo` < 90% при заметной нагрузке, 15 минут |
| [PostgresTooManyConnections](PostgresTooManyConnections.md) | warning | подключений > 80% `max_connections` 5 минут |

## Демо-приложение (симптомы)

Правила: `configs/vmalert/rules/alerts-app.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md) | critical | `max(app_db_up) == 0` 1 минуту |
| [DemoAppDown](DemoAppDown.md) | critical | нет ни одной живой цели `job="demo-app"` 1 минуту (`or vector(0)` ловит пропажу из DNS SD) |
| [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md) | warning, critical | доля 5xx > 5% (warning) или > 20% (critical) за 5 минут, 2 минуты |
| [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md) | warning, critical | p95 задержки > 0.5 с (warning) или > 1.5 с (critical) 5 минут |
| [DemoAppNoTraffic](DemoAppNoTraffic.md) | info | `job:http_requests:rate5m == 0` 10 минут (info) |

## SLO и error budget

Правила: `configs/vmalert/rules/slo-demo-app.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md) | critical | burn rate > 14.4 в окнах 1h и 5m или > 6 в окнах 6h и 30m, 2 минуты |
| [SLOErrorBudgetBurnTicket](SLOErrorBudgetBurnTicket.md) | warning | burn rate > 3 в окнах 1d и 2h или > 1 в окнах 3d и 6h, 15 минут |

## Синтетика, edge, TLS

Правила: `configs/vmalert/rules/alerts-blackbox.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [DnsProbeFailed](DnsProbeFailed.md) | warning | DNS-проба встроенного DNS Docker (127.0.0.11) не проходит 5 минут |
| [EndpointDown](EndpointDown.md) | critical | HTTPS-проба blackbox через nginx (`https_2xx` / `https_401`) не проходит 2 минуты |
| [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md) | info | внешний DNS не резолвит `api.telegram.org` 10 минут (info) |
| [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md) | warning | проба `https://api.telegram.org` из VM не проходит 10 минут |
| [IcmpUnreachable](IcmpUnreachable.md) | warning | внутренняя ICMP-проба (`scope=internal`) не проходит 2 минуты |
| [InternetEgressDown](InternetEgressDown.md) | info | внешняя ICMP-проба (`scope=external`) не проходит 10 минут (info) |
| [ProbeSlow](ProbeSlow.md) | info | средняя длительность HTTPS-пробы > 1 с за 5 минут, 10 минут (info) |
| [TcpPortUnreachable](TcpPortUnreachable.md) | warning | TCP-проба `blackbox-tcp` не проходит 2 минуты (цели — `configs/vmagent/targets/blackbox-tcp.yml`) |
| [TlsCertExpiringSoon](TlsCertExpiringSoon.md) | warning, critical | до истечения серверного сертификата edge < 30 дней (warning) или < 7 дней (critical) |

## Self-monitoring стека (метрики, логи, трейсы, алертинг)

Правила: `configs/vmalert/rules/alerts-selfmon.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [AlertCoverageBelowThreshold](AlertCoverageBelowThreshold.md) | info | `obs_alert_coverage_ratio{level="unit"} < obs_alert_coverage_min_ratio` (textfile, пишет `make up`) |
| [AlertmanagerConfigReloadFailed](AlertmanagerConfigReloadFailed.md) | warning | `alertmanager_config_last_reload_successful == 0` 1 минуту |
| [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md) | warning | `rate(alertmanager_notifications_failed_total[5m]) > 0` 5 минут (метка `integration`) |
| [AlloyLogsDropped](AlloyLogsDropped.md) | warning | `rate(loki_write_dropped_entries_total[5m]) > 0` 5 минут |
| [AlloyTracesExportFailing](AlloyTracesExportFailing.md) | warning | `rate(otelcol_exporter_send_failed_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| [AlloyTracesRefused](AlloyTracesRefused.md) | warning | `rate(otelcol_receiver_refused_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) | warning | `obs_deadman_configured == 1 and obs_deadman_ping_ok == 0` 10 минут (пишет `scripts/deadman-ping.sh`) |
| [DetectionLatencyBudgetExceeded](DetectionLatencyBudgetExceeded.md) | warning | последний замер `obs_detection_latency_seconds{stage="notified"}` сценария больше `obs_detection_budget_seconds` (метки `scenario`, `alert`) |
| [DetectionScenarioMissed](DetectionScenarioMissed.md) | warning | `obs_detection_detected == 0` у последнего прогона сценария (метки `scenario`, `alert`) |
| [ExporterDown](ExporterDown.md) | warning | `up == 0` для cadvisor или blackbox-exporter, 3 минуты |
| [MonitoringComponentDown](MonitoringComponentDown.md) | critical | `up == 0` для victoriametrics, vmalert, vmalert-logs, alertmanager, victorialogs, victoriatraces, grafana или alloy, 2 минуты |
| [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md) | warning | `max_over_time(scrape_series_limit_samples_dropped[5m]) > 0` 1 минуту (метки `job`, `instance`, `service`) |
| [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md) | info | `scrape_series_current / scrape_series_limit > 0.8` 15 минут, если ряды ещё не отбрасываются |
| [VMAgentDown](VMAgentDown.md) | critical | `up{job="vmagent-watchdog"} == 0` 2 минуты (независимый scraper VictoriaMetrics) |
| [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md) | critical | `increase(vm_persistentqueue_bytes_dropped_total[5m]) > 0` |
| [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md) | warning | в дисковом буфере vmagent > 10 МБ неотправленных данных, 10 минут |
| [VMAgentScrapeErrors](VMAgentScrapeErrors.md) | info | ошибки scrape у vmagent 10 минут (info) |
| [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md) | warning | рост `vmagent_hourly_series_limit_rows_dropped_total` или `vmagent_daily_series_limit_rows_dropped_total` за 5 минут |
| [VMAgentSeriesLimitNearlyReached](VMAgentSeriesLimitNearlyReached.md) | info | занято больше 80% часового или суточного лимита уникальных рядов vmagent 15 минут (метка `window`: `1h` или `24h`) |
| [VMAlertConfigReloadFailed](VMAlertConfigReloadFailed.md) | warning | `vmalert_config_last_reload_successful != 1` 1 минуту |
| [VMAlertNotifierErrors](VMAlertNotifierErrors.md) | critical | ошибки отправки алертов vmalert/vmalert-logs в Alertmanager, 5 минут |
| [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md) | warning | ошибки вычисления правил vmalert или vmalert-logs за 5 минут, 5 минут |
| [VMComponentErrorLogs](VMComponentErrorLogs.md) | warning | `increase(vm_log_messages_total{level="error"}[5m]) > 0` 5 минут |
| [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md) | warning | `rate(vl_rows_ingested_total[10m]) == 0` 10 минут |
| [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md) | warning | `vm_free_disk_space_bytes < 2 GiB` 5 минут |
| [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md) | warning | доля новых рядов среди вставляемых строк > 10% 15 минут |
| [VictoriaMetricsRowsIgnored](VictoriaMetricsRowsIgnored.md) | warning | `increase(vm_rows_ignored_total[5m]) > 0` 5 минут (метка `reason`) |
| [Watchdog](Watchdog.md) | none | `vector(1)` — горит всегда (severity `none`, маршрут `blackhole`) |

## Алерты по логам (vmalert-logs, LogsQL)

Правила: `configs/vmalert/rules-logs/logs-alerts.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ContainerFatalLogs](ContainerFatalLogs.md) | warning | в логах контейнера есть записи уровня fatal/panic (за минуту) |
| [DemoAppErrorLogBurst](DemoAppErrorLogBurst.md) | warning | ≥ 30 записей уровня error от demo-app за минуту, 2 минуты |
| [EdgeBasicAuthBruteForce](EdgeBasicAuthBruteForce.md) | warning | ≥ 20 ответов nginx с кодом 401 для одного `remote_addr` за 2 минуты |
| [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md) | warning | ≥ 30 ответов nginx с кодом ≥ 500 за минуту для одного `http_host`, 2 минуты |
| [LogsWatchdog](LogsWatchdog.md) | none | `* \| stats count()` — горит всегда (severity `none`, маршрут `blackhole`) |
| [SSHBruteForceDetected](SSHBruteForceDetected.md) | warning | ≥ 10 сообщений `Invalid user` / `Failed password` / `Failed publickey` от одного IP за 2 минуты (журнал `ssh.service`) |
| [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md) | warning | успешный вход SSH (`Accepted`) с IPv4 вне 10/8, 172.16/12, 192.168/16, 127/8 и 100.64/10 (CGNAT, Tailscale) за 2 минуты |
| [SudoAuthFailure](SudoAuthFailure.md) | warning | хоть одна строка sudo с `incorrect password attempt`, `NOT in sudoers` или `authentication failure` за 2 минуты |

## Тестовые

Правила: `configs/vmalert/rules/alerts-chaos.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ChaosE2ETest](ChaosE2ETest.md) | warning | ряд `obs_chaos_e2e_trigger{test_id}` > 0 (записывает `scripts/chaos-test.sh alert-e2e`) |

## Как добавить runbook для нового алерта

1. Добавьте в правило аннотацию `runbook_url: "{{ $externalURL }}/runbooks/<ИмяАлерта>.md"`.
2. Создайте `docs/runbooks/<ИмяАлерта>.md` по структуре выше (любой существующий файл — образец).
3. Добавьте строку в этот индекс, выполните `./scripts/readme-sync.sh` и `make test`
   (если правило покрыто unit-тестом, ожидаемые аннотации в `tests/vmalert/` тоже обновите).
