# DeadManSwitchPingFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `obs_deadman_configured == 1 and obs_deadman_ping_ok == 0` 10 минут (пишет `scripts/deadman-ping.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внешний dead man's switch (ADR-0012) настроен, но запросы к внешнему heartbeat-сервису не проходят: URL отозван или опечатан, DNS, исходящий HTTPS с VM. Внешний сервис в это время уже поднял инцидент «нет пингов» — этот алерт объясняет причину со стороны стенда.

## Влияние

- Внешний сервис будит по ложной тревоге, хотя стенд, возможно, жив.
- Пока пинги не доходят, настоящая смерть VM неотличима от сломанного канала: страховка от «умер весь стенд» не работает.

## Диагностика

1. Решение скрипта прямо сейчас и последний принятый пинг:

```bash
# [VM]
make deadman-check
journalctl -u obs-deadman.service -n 20 --no-pager
```

2. Исходящий HTTPS и DNS с VM (адрес сервиса — без секретной части URL):

```bash
# [VM]
curl -sS -o /dev/null -w '%{http_code}\n' https://hc-ping.com
getent hosts hc-ping.com
```

3. Таймер жив и URL на месте (не печатайте его в общий чат: это секрет):

```bash
# [VM]
systemctl list-timers obs-deadman.timer --no-pager
test -s .generated/secrets/deadman_url && echo 'URL задан'
```

## Устранение

- URL сменился или проверка удалена в сервисе — новый URL в `deadman_url` (лучше `TF_VAR_deadman_url`), затем `make apply`.
- Нет исходящего HTTPS/DNS — тот же корень, что у [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md) и [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md).
- Проверить канал целиком: `make deadman-test` — учебный `/fail`, внешний сервис должен разбудить, а через минуту плановый пинг снимет инцидент.

## Связанные алерты

- [Watchdog](Watchdog.md)
- [LogsWatchdog](LogsWatchdog.md)
- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
