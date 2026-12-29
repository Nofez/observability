#!/usr/bin/env bash
# =============================================================================
# scripts/deadman-ping.sh — внешний dead man's switch (ADR-0012). Где: [VM].
#
# Раз в минуту (systemd: obs-deadman.timer) спрашивает Alertmanager, жива ли
# цепочка алертинга, и сообщает об этом внешнему heartbeat-сервису
# (healthchecks.io, Better Stack Heartbeats и аналоги):
#   цепочка жива           -> GET  <url>       «всё хорошо»;
#   цепочка рвётся 2 такта -> POST <url>/fail  с причиной в теле: инцидент сразу;
#   VM, Docker или таймер мертвы -> запросов нет — сервис поднимет инцидент
#                            по ПРОПАЖЕ пинга (period 1 min + grace 5 min).
#
# «Цепочка жива» означает, что в Alertmanager одновременно:
#   * есть Watchdog      — vmalert вычисляет правила в VictoriaMetrics и доставляет
#                          алерты в Alertmanager;
#   * есть LogsWatchdog  — то же для vmalert-logs и VictoriaLogs;
#   * НЕТ активного (не заглушённого) AlertmanagerNotificationsFailing — иначе
#     Alertmanager не может доставить уведомление и о беде не узнает никто.
# Пропавший Watchdog Alertmanager держит до endsAt (≈ 4 интервала группы, 4 мин),
# поэтому смерть vmalert видна внешнему сервису за ~4–6 мин.
#
# URL — секрет (кто его знает, может «пинговать» за стенд):
# .generated/secrets/deadman_url, его кладёт Terraform (переменная deadman_url).
# Пусто — switch выключен: скрипт пишет obs_deadman_configured 0 и выходит с 0,
# make verify / make doctor об этом предупреждают.
#
# Использование:
#   ./scripts/deadman-ping.sh              # проверка + пинг (так зовёт systemd)
#   ./scripts/deadman-ping.sh --dry-run    # только решение, без запросов наружу (make deadman-check)
#   ./scripts/deadman-ping.sh --test-fail  # учебный /fail: убедиться, что внешний канал будит
#                                          # (следующий плановый пинг через минуту снимет инцидент)
# Переменные окружения:
#   DEADMAN_FAIL_MODE=suffix|none   none — при беде просто молчать (сервисы без /fail)
#   DEADMAN_FAIL_AFTER=2            сколько тактов подряд беда, прежде чем слать /fail
#                                   (рестарт Alertmanager на make deploy не должен будить)
#   DEADMAN_BLOCKING_ALERTS="AlertmanagerNotificationsFailing"  через пробел
# Метрики (node_exporter textfile, obs_deadman.prom): obs_deadman_configured,
#   obs_deadman_healthy, obs_deadman_unhealthy_streak, obs_deadman_ping_ok,
#   obs_deadman_last_run_timestamp_seconds, obs_deadman_last_ping_timestamp_seconds.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd curl jq docker

MODE="${1:-run}"
URL_FILE="${STACK_DIR}/.generated/secrets/deadman_url"
FAIL_MODE="${DEADMAN_FAIL_MODE:-suffix}"
FAIL_AFTER="${DEADMAN_FAIL_AFTER:-2}"
BLOCKING="${DEADMAN_BLOCKING_ALERTS:-AlertmanagerNotificationsFailing}"
PROM="${TEXTFILE_DIR}/obs_deadman.prom"

case "${MODE}" in
  run | --dry-run | --test-fail) ;;
  *) echo "использование: $0 [--dry-run|--test-fail]" >&2; exit 2 ;;
esac
[[ "${FAIL_MODE}" == suffix || "${FAIL_MODE}" == none ]] || die "DEADMAN_FAIL_MODE: suffix или none"
[[ "${FAIL_AFTER}" =~ ^[1-9][0-9]*$ ]] || die "DEADMAN_FAIL_AFTER: целое ≥ 1"

url=""
[[ -r "${URL_FILE}" ]] && url="$(tr -d '[:space:]' <"${URL_FILE}")"

# Значение метрики из прошлого запуска (состояние живёт в том же textfile).
prev() { awk -v m="$1" '$1 == m { print $2; exit }' "${PROM}" 2>/dev/null || true; }

# Причины «цепочка не жива», по одной на строку; пусто — всё хорошо.
assess() {
  local alerts
  # wget внутри контейнера Alertmanager: порт наружу не опубликован, а одноразовый
  # toolbox каждую минуту плодил бы новые контейнеры (и ряды cAdvisor).
  if ! alerts="$(dc exec -T alertmanager wget -qO- -T 10 \
      'http://127.0.0.1:9093/api/v2/alerts?active=true&silenced=true&inhibited=true' 2>/dev/null)"; then
    echo "Alertmanager API не отвечает (контейнер alertmanager или сам Docker)"
    return 0
  fi
  jq -r --arg blocking "${BLOCKING}" '
    ([.[].labels.alertname] | unique) as $names
    | (["Watchdog", "LogsWatchdog"] - $names
       | .[] | "нет \(.) в Alertmanager: цепочка правил -> Alertmanager разорвана")
    , (.[] | select(.status.state == "active")
       | select(.labels.alertname | IN($blocking | split(" ") | .[]))
       | "активен \(.labels.alertname)\(if .labels.integration then " (" + .labels.integration + ")" else "" end): уведомления не доставляются")
  ' <<<"${alerts}" 2>/dev/null || echo "ответ Alertmanager API не разобран (jq)"
}

# Запрос к сервису. URL — через конфиг curl (-K), чтобы секрет не светился в ps.
# stderr копим и показываем только при окончательной неудаче: с -S curl печатает строку
# и про переходную ошибку, поэтому успешный ретрай оставлял в журнале obs-deadman
# «curl: (22) ... 503», хотя запрос в итоге прошёл, — а runbook отправляет туда смотреть.
ping_service() {  # ping_service SUFFIX [ТЕЛО]
  local target="${url}$1" err rc=0
  err="$(
    if [[ $# -ge 2 ]]; then
      curl -fsS -m 10 --retry 2 --retry-max-time 30 -o /dev/null \
        -K <(printf 'url = "%s"\n' "${target}") --data-binary @- <<<"$2" 2>&1
    else
      curl -fsS -m 10 --retry 2 --retry-max-time 30 -o /dev/null \
        -K <(printf 'url = "%s"\n' "${target}") 2>&1
    fi
  )" || rc=$?
  (( rc == 0 )) || printf '%s\n' "${err}" >&2
  return "${rc}"
}

write_metrics() {  # write_metrics CONFIGURED [HEALTHY STREAK PING_OK LAST_PING]
  local body now
  now="$(date +%s)"
  body="# HELP obs_deadman_configured 1 if the external dead man's switch URL is set (ADR-0012).
# TYPE obs_deadman_configured gauge
obs_deadman_configured $1
# HELP obs_deadman_last_run_timestamp_seconds Unix time of the last deadman-ping.sh run.
# TYPE obs_deadman_last_run_timestamp_seconds gauge
obs_deadman_last_run_timestamp_seconds ${now}"
  if [[ "$1" == 1 ]]; then
    body+="
# HELP obs_deadman_healthy 1 if Watchdog and LogsWatchdog are in Alertmanager and no blocking alert is active.
# TYPE obs_deadman_healthy gauge
obs_deadman_healthy $2
# HELP obs_deadman_unhealthy_streak Consecutive runs with a broken alerting chain.
# TYPE obs_deadman_unhealthy_streak gauge
obs_deadman_unhealthy_streak $3
# HELP obs_deadman_ping_ok 1 if the last request to the external service succeeded (or none was due).
# TYPE obs_deadman_ping_ok gauge
obs_deadman_ping_ok $4
# HELP obs_deadman_last_ping_timestamp_seconds Unix time of the last request accepted by the external service.
# TYPE obs_deadman_last_ping_timestamp_seconds gauge
obs_deadman_last_ping_timestamp_seconds $5"
  fi
  write_textfile_metrics obs_deadman "${body}"
}

# ----------------------------- не настроен -----------------------------------
if [[ -z "${url}" ]]; then
  case "${MODE}" in
    run) write_metrics 0; exit 0 ;;
    --dry-run) warn "dead man's switch выключен: задайте deadman_url (terraform.tfvars или TF_VAR_deadman_url) и make apply — ADR-0012"; exit 0 ;;
    --test-fail) die "dead man's switch выключен: нечего проверять (deadman_url пуст)" ;;
  esac
fi
[[ "${url}" == https://* ]] || die "${URL_FILE}: ожидается https://-URL"

# ----------------------------- учебный /fail ---------------------------------
if [[ "${MODE}" == --test-fail ]]; then
  [[ "${FAIL_MODE}" == suffix ]] || die "DEADMAN_FAIL_MODE=none: сервис без /fail. Проверка: sudo systemctl stop obs-deadman.timer на grace-период, затем start"
  ping_service /fail "obs-lab: учебная проверка внешнего канала (make deadman-test), $(date -u +%FT%TZ)" \
    || die "внешний сервис не принял /fail: проверьте URL и исходящий HTTPS с VM"
  log "Отправлен учебный /fail. Внешний сервис должен прислать уведомление «down» по своему каналу;"
  log "следующий плановый пинг таймера (≤ 1 мин) переведёт проверку обратно в «up»."
  exit 0
fi

# ----------------------------- оценка и пинг ---------------------------------
reasons="$(assess)"
prev_healthy="$(prev obs_deadman_healthy)"
prev_streak="$(prev obs_deadman_unhealthy_streak)"
last_ping="$(prev obs_deadman_last_ping_timestamp_seconds)"
[[ "${prev_streak}" =~ ^[0-9]+$ ]] || prev_streak=0
if [[ -z "${reasons}" ]]; then
  healthy=1 streak=0
else
  healthy=0 streak=$(( prev_streak + 1 ))
fi

if [[ "${MODE}" == --dry-run ]]; then
  if (( healthy )); then
    ok "цепочка алертинга жива: таймер отправил бы «всё хорошо»"
  else
    warn "цепочка алертинга рвётся (такт ${streak} из ${FAIL_AFTER} до /fail):"
    sed 's/^/        /' <<<"${reasons}" >&2
  fi
  when="никогда"
  [[ "${last_ping:-0}" =~ ^[1-9][0-9]*$ ]] && when="$(date -d "@${last_ping}" '+%F %T %Z' 2>/dev/null || echo "${last_ping}")"
  log "Пинг не отправлялся (--dry-run). Последний запрос, принятый сервисом: ${when}"
  exit 0
fi

# Первые такты беды (streak < FAIL_AFTER) и режим none — молчим: сервис ждёт grace.
ping_ok=1 sent=0 rc=0
if (( healthy )); then
  sent=1
  ping_service "" || ping_ok=0
elif (( streak >= FAIL_AFTER )) && [[ "${FAIL_MODE}" == suffix ]]; then
  sent=1
  ping_service /fail "obs-lab: цепочка алертинга рвётся ${streak} такт(а) подряд:
${reasons}" || ping_ok=0
fi
if (( sent && ping_ok )); then last_ping="$(date +%s)"; fi

# Журнал — только смены состояния и ошибки: строка в минуту никому не нужна.
if [[ "${healthy}" != "${prev_healthy:-1}" ]]; then
  if (( healthy )); then log "цепочка алертинга снова жива"; else log "цепочка алертинга рвётся: ${reasons//$'\n'/; }"; fi
fi
if (( ! ping_ok )); then
  fail "внешний сервис не принял запрос (сеть, DNS или URL): пинги не доходят — DeadManSwitchPingFailing"
  rc=1
fi
write_metrics 1 "${healthy}" "${streak}" "${ping_ok}" "${last_ping:-0}"
exit "${rc}"
