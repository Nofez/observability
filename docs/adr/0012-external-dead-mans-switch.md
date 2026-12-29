# ADR-0012. Внешний dead man's switch — таймер на VM, а не маршрут Watchdog в Alertmanager

* **Статус:** принят (v1.4)
* **Дата:** 2026-12-20

## Контекст

Весь стек — VictoriaMetrics, vmalert, Alertmanager — живёт на одной VM. Реестр слепых зон (v1.3) показал главную
дыру: смерть VM, Docker, VictoriaMetrics, vmalert или Alertmanager не приводит **ни к одному** уведомлению. Heartbeat
`Watchdog` горит всегда, но уходит в `blackhole`: его пропажу некому заметить. То же с `LogsWatchdog` и с отказом
доставки — об ошибке Telegram `AlertmanagerNotificationsFailing` сообщает… в тот же Telegram.

Закрыть это изнутри VM нельзя по определению: нужен наблюдатель снаружи, который поднимает тревогу по **пропаже**
сигнала (dead man's switch). Внешние сервисы этого типа — healthchecks.io, Better Stack Heartbeats и аналоги — ждут
периодический HTTP-запрос и будят по своему каналу, если он не пришёл за период + grace; `/fail` поднимает инцидент
сразу.

Каноничный вариант для Prometheus-экосистемы — маршрут `Watchdog` в `webhook_configs` Alertmanager с коротким
`repeat_interval`. Его рассмотрели первым (так же предлагало ревью 1.3).

## Решение

Systemd-таймер на VM `obs-deadman.timer` раз в минуту запускает `scripts/deadman-ping.sh`. Скрипт спрашивает
API Alertmanager (`wget` внутри его контейнера — порт наружу не опубликован) и решает, жива ли цепочка:

* есть `Watchdog` — vmalert вычисляет правила в VictoriaMetrics и доставляет алерты в Alertmanager;
* есть `LogsWatchdog` — то же для vmalert-logs и VictoriaLogs;
* нет активного (не заглушённого) `AlertmanagerNotificationsFailing` — Alertmanager может доставить уведомление.

Жива — `GET <url>`. Рвётся два такта подряд (`DEADMAN_FAIL_AFTER`: рестарт Alertmanager на `make deploy` не должен
будить) — `POST <url>/fail` с причиной в теле. VM, Docker или таймер мертвы — запросов нет, и сервис будит по
пропаже. URL — секрет (кто его знает, может «пинговать» за стенд): переменная Terraform `deadman_url` (sensitive,
пусто — выключено) → `.generated/secrets/deadman_url`; curl получает его через `-K`, чтобы URL не светился в `ps`.

Собственное здоровье switch видно на стенде: textfile-метрики `obs_deadman_*` и алерт `DeadManSwitchPingFailing`
(URL отозван, нет исходящего HTTPS). Выключенный switch — WARN в `make verify` и `make doctor`, а не тишина.

## Почему не маршрут в Alertmanager

* **Opt-in без шаблонизации.** `alertmanager.yml` — статический файл, проверяемый `amtool` в CI. Webhook с
  `url_file` на пустом секрете ломал бы доставку (`AlertmanagerNotificationsFailing` горел бы у всех, кто switch не
  включил), а условный маршрут требует рендерить конфиг Alertmanager из шаблона — ещё один слой и ещё две комбинации
  с офлайн-режимом.
* **Отказ доставки — тоже сигнал.** Маршрут `Watchdog → webhook` проверяет, что Alertmanager умеет слать webhook, но
  молчит, когда сломан именно Telegram: webhook доходит, а люди уведомлений не получают. Скрипт превращает
  `AlertmanagerNotificationsFailing` в `/fail` — внешний сервис будит своим каналом.
* **Причина в инциденте.** `/fail` несёт текст («нет LogsWatchdog в Alertmanager…», «Alertmanager API не отвечает»);
  пропавший webhook причины не сообщает.

## Последствия

* (+) Закрыты шесть строк реестра слепых зон: VM, Docker, VictoriaMetrics, vmalert, Alertmanager, отказ доставки;
  `vmalert-logs` — сверх уже имевшегося `MonitoringComponentDown`. Всё — «✅ opt-in»: без `deadman_url` они остаются
  слепыми, и реестр это говорит прямо.
* (+) Время обнаружения: смерть VM — period + grace (1 + 5 мин); Alertmanager или Docker — ~2 мин (два такта);
  vmalert или VictoriaMetrics — ~6 мин: Alertmanager держит пропавший `Watchdog` до `endsAt` (≈ 4 интервала группы),
  затем два такта.
* (−) Внешняя зависимость и учётная запись в стороннем сервисе; уведомление о смерти стенда приходит не тем каналом,
  что остальные (это и нужно: канал не должен зависеть от стенда).
* (−) Таймер проверяет Alertmanager, но не отправку им конкретного письма или сообщения: обрыв, который Alertmanager
  не считает ошибкой (сообщение ушло не в тот чат), switch не заметит — это зона `make chaos-alert`.
* (−) Перезагрузка VM даёт пару «down → up»: это честный простой мониторинга.

## Альтернативы

* Маршрут `Watchdog` → webhook (см. выше) — остаётся рабочим вариантом для тех, кто готов держать отдельный
  `alertmanager.yml` с URL; на стенде не выбран из-за opt-in и слепоты к отказу Telegram.
* Второй Alertmanager или Prometheus вне VM, который скрейпит стенд, — честнее (видит и метрики), но это ещё одна
  машина, а стенд — одна VM по условию.
* Проба с хоста (cron на ноутбуке) — хост спит и уезжает; наблюдатель должен быть доступнее наблюдаемого.
