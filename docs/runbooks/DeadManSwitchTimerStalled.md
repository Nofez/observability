# DeadManSwitchTimerStalled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `changes(obs_deadman_last_run_timestamp_seconds[10m]) == 0` 5 минут (отметку пишет `scripts/deadman-ping.sh`) |
| **Граница обнаружения** | 7m15s без окна, 17m15s с окном (`make detection-model --alert DeadManSwitchTimerStalled`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

`obs-deadman.timer` не отработал ни разу за десять минут, хотя должен раз в минуту: отметка последнего запуска перестала двигаться. Причины — таймер остановлен или замаскирован, юнит удалён, скрипт падает до записи метрик (нет `jq`/`curl`, каталог textfile недоступен, диск полон, корневая ФС перемонтирована read-only).

Правило смотрит не на возраст отметки, а на то, что она **перестала расти**. Так сделано намеренно: коллектор textfile отдаёт `.prom`-файл сколь угодно долго, независимо от его возраста, поэтому `obs_deadman_healthy` и `obs_deadman_ping_ok` застывают в последнем хорошем значении — и [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) молчит, хотя пинги наружу давно не уходят.

## Влияние

- Страховка «умер весь стенд» не работает: пинги не отправляются.
- Внешний heartbeat-сервис это **заметит сам** — по пропаже пингов, через `grace` (рекомендуется 5 мин), и поднимет инцидент. Опасность не в пропущенном отказе, а в расхождении: снаружи инцидент, а изнутри `make verify` и дашборды показывают, что всё хорошо.
- Если `deadman_url` ещё не задан, пинги и так не уходят — но алерт всё равно полезен: он ловит остановку таймера до того, как switch включат.

## Диагностика

1. Таймер и последние запуски:

```bash
# [VM]
systemctl list-timers obs-deadman.timer --no-pager
systemctl status obs-deadman.timer obs-deadman.service --no-pager
journalctl -u obs-deadman.service -n 20 --no-pager
```

2. Решение скрипта вручную — здесь же видно, если не хватает зависимостей:

```bash
# [VM]
make deadman-check
```

3. Сам файл метрик: есть ли он и обновляется ли (`mtime` должен быть моложе минуты):

```bash
# [VM]
ls -l --time-style=full-iso /var/lib/node_exporter/textfile_collector/obs_deadman.prom
grep obs_deadman_last_run /var/lib/node_exporter/textfile_collector/obs_deadman.prom
```

4. Если файла нет вовсе — таймер не установлен: рядов нет, и это правило молчит (см. «Что пропустит» в [реестре слепых зон](../blind-spots.md)).

## Устранение

- Таймер остановлен — `sudo systemctl enable --now obs-deadman.timer`, или заново `make deadman-install`.
- Скрипт падает — прочитайте причину в журнале: чаще всего нет `jq` (`sudo apt-get install -y jq`) или каталог textfile не доступен на запись пользователю `ops`.
- Каталог недоступен из-за read-only ФС или полного диска — это корень поважнее: [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md), [HostDiskSpaceLow](HostDiskSpaceLow.md).
- После починки убедитесь, что канал жив целиком: `make deadman-test` — учебный `/fail`, внешний сервис должен разбудить, а через минуту плановый пинг снимет инцидент.

## Связанные алерты

- [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) — таймер идёт, но запросы наружу не проходят.
- [Watchdog](Watchdog.md), [LogsWatchdog](LogsWatchdog.md) — heartbeat самих цепочек правил.
- [HostSystemdUnitFailed](HostSystemdUnitFailed.md) — падение юнита как таковое.

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
