#!/usr/bin/env bash
# =============================================================================
# scripts/chaos-test.sh — безопасные chaos-сценарии и сквозные проверки. [VM]
#
#   health                         все /health и scrape targets (= verify.sh)
#   cpu [сек=840]                  нагрузка на все vCPU      -> HostHighCpuUsage (warning; окно 5m + for 5m)
#   disk [процент=90] [сек=540]    временный файл до N% диска -> HostDiskSpaceLow (warning, for 5m)
#   app-down [сек=180]             остановка demo-app         -> DemoAppDown (critical, 1m)
#   errors [сек=420] [доля=0.5]    chaos-режим 5xx            -> DemoAppHigh5xxRate (warning/critical, 2m)
#   latency [сек=600] [мс=800]     доп. задержка              -> DemoAppHighLatencyP95 (warning, 5m)
#   slo [сек=900] [доля=0.5]       длительные 5xx на Items API -> SLOErrorBudgetBurnPage (critical, ~10-15 мин)
#   ssh [попыток=15]               входы несуществующим юзером -> SSHBruteForceDetected (алерт по ЛОГАМ)
#   basic-auth [запросов=30]       неверный пароль Basic Auth на edge -> EdgeBasicAuthBruteForce (по ЛОГАМ nginx)
#   cardinality [сек=300] [рядов=5000]  взрыв кардинальности demo-app -> ScrapeTargetSeriesLimitExceeded (warning, 1m)
#   status | reset                 состояние / сброс chaos-режима demo-app
#   alert-e2e [таймаут=180]        vmalert -> Alertmanager -> Telegram/Mailpit + resolved
#   correlation                    запрос с request_id через nginx и поиск его логов
#   report                         журнал замеров времени обнаружения (make detection-report)
#
# Сценарии с алертом замеряют время обнаружения по этапам (scripts/lib/detection.sh):
# сигнал в TSDB -> pending -> firing -> уведомление, против модели и бюджета
# tests/e2e/scenarios.txt; результат — в выводе, журнале и метриках obs_detection_*.
#
# Все нагрузки ограничены по времени и снимаются по Ctrl+C (trap).
# Длительности по умолчанию не меньше бюджета из tests/e2e/scenarios.txt (модель:
# окно выражения + слои записи + evalDelay + for + group_wait), иначе алерт не успеет.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
# shellcheck source=scripts/lib/detection.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/detection.sh"
load_env
require_cmd docker jq curl

CHAOS_DIR="${CHAOS_DIR:-/var/tmp/obs-chaos}"
EDGE_IP="${EDGE_BIND_IP}"
[[ "${EDGE_IP}" == "0.0.0.0" ]] && EDGE_IP="${VM_IP}"
CA_FILE="${STACK_DIR}/.generated/tls/ca.crt"

# Справка — шапка файла до закрывающей линии "# ===" (не зависит от числа строк).
usage() { awk 'NR > 1 { print } NR > 2 && /^# =+$/ { exit }' "$0"; exit 1; }

# Глобальные (trap выполняется уже после выхода из функций, local там недоступны).
CPU_PIDS=()
CHAOS_FILE=""
E2E_PUSHER_PID=""
E2E_ID=""

alert_state() {
  # alert_state ALERTNAME -> "firing", "pending" или "" (по данным vmalert)
  incurl http://vmalert:8880/api/v1/alerts \
    | jq -r --arg a "$1" '[.data.alerts[] | select(.name == $a) | .state] | if length == 0 then "" else (if index("firing") then "firing" else .[0] end) end'
}

watch_progress() {
  # watch_progress СЕКУНДЫ АЛЕРТ PROMQL — печатает метрику и состояние алерта каждые 30 с
  local seconds="$1" alert="$2" expr="$3" end
  end=$(( $(date +%s) + seconds ))
  while (( $(date +%s) < end )); do
    sleep 30
    printf '    %s  метрика=%s  %s=%s\n' "$(date +%H:%M:%S)" \
      "$(vm_scalar "${expr}" | awk '{ printf "%.3f", $1 }')" "${alert}" "$(alert_state "${alert}" || true)"
  done
}

chaos_api() {
  # chaos_api METHOD [JSON] -> вызов /admin/chaos demo-app изнутри сети app
  if [[ -n "${2:-}" ]]; then
    incurl -X "$1" -H 'Content-Type: application/json' -d "$2" http://demo-app:8000/admin/chaos
  else
    incurl -X "$1" http://demo-app:8000/admin/chaos
  fi
  echo
}

alert_not_firing() { [[ "$(alert_state "$1")" != "firing" ]]; }

cardinality_api() {
  # cardinality_api METHOD [JSON] -> /admin/chaos/cardinality demo-app
  if [[ -n "${2:-}" ]]; then
    incurl -X "$1" -H 'Content-Type: application/json' -d "$2" http://demo-app:8000/admin/chaos/cardinality
  else
    incurl -X "$1" http://demo-app:8000/admin/chaos/cardinality
  fi
  echo
}

cardinality_cleanup() {
  cardinality_api DELETE >/dev/null 2>&1 || true
  log "Синтетические ряды убраны из /metrics demo-app."
  # Лимитер target помнит принятые ряды до суточного сброса: без перезапуска
  # ~1600 синтетических рядов занимали бы квоту demo-app ещё до 24 часов.
  if dc restart vmagent >/dev/null 2>&1; then
    log "vmagent перезапущен: счётчики series_limit сброшены (дисковый буфер сохранён)."
  else
    warn "Не удалось перезапустить vmagent — выполните: docker compose restart vmagent"
  fi
}

cmd_cardinality() {
  local dur="${1:-300}" series="${2:-5000}"
  [[ "${dur}" =~ ^[0-9]+$ && "${dur}" -ge 120 && "${dur}" -le 3600 ]] || die "длительность: 120..3600 секунд"
  [[ "${series}" =~ ^[0-9]+$ && "${series}" -ge 2500 && "${series}" -le 20000 ]] \
    || die "число рядов: 2500..20000 (series_limit job demo-app = 2000, иначе лимит не будет превышен)"
  log "Взрыв кардинальности: demo-app отдаст ${series} синтетических рядов app_chaos_cardinality_series{series_id} на ${dur}s."
  log "vmagent примет ряды только до series_limit=2000 для target, остальные отбросит."
  log "Ожидается ScrapeTargetSeriesLimitExceeded (warning) через ~1-2 минуты; TSDB при этом не раздувается."
  trap cardinality_cleanup EXIT INT TERM
  det_begin cardinality
  cardinality_api POST "{\"series\": ${series}, \"duration_s\": ${dur}}"
  watch_progress "${dur}" ScrapeTargetSeriesLimitExceeded 'max(scrape_series_limit_samples_dropped{job="demo-app"})'
  det_finish
  log "Принято рядов app_chaos_cardinality_series: $(vm_scalar 'count(last_over_time(app_chaos_cardinality_series[10m]))' || echo '?') из ${series}."
}

cmd_cpu() {
  # 840 с по умолчанию: rate[5m] доходит до 85 % за ~255 с, затем for 5m, слой записи и
  # evalDelay — модель (scripts/detection-model.sh) даёт ~12 минут до уведомления.
  local dur="${1:-840}" cores
  cores="$(nproc)"
  log "CPU: ${cores} busy-loop на ${dur}s. Ожидается HostHighCpuUsage (>85% по окну 5m, for 5m)."
  det_begin cpu
  for _ in $(seq "${cores}"); do
    timeout "${dur}" sh -c 'while :; do :; done' &
    CPU_PIDS+=("$!")
  done
  trap 'kill "${CPU_PIDS[@]}" 2>/dev/null || true; log "CPU-нагрузка снята"' EXIT INT TERM
  watch_progress "${dur}" HostHighCpuUsage 'instance:node_cpu_utilisation:ratio'
  det_finish
  wait "${CPU_PIDS[@]}" 2>/dev/null || true
}

cmd_disk() {
  local target="${1:-90}" dur="${2:-540}" size used avail need min_free
  [[ "${target}" =~ ^[0-9]+$ && "${target}" -ge 50 && "${target}" -le 95 ]] || die "процент должен быть 50..95"
  mkdir -p "${CHAOS_DIR}"
  read -r size used avail < <(df -B1 --output=size,used,avail "${CHAOS_DIR}" | tail -n1)
  need=$(( size * target / 100 - used ))
  min_free=$(( 2 * 1024 * 1024 * 1024 ))
  if (( need <= 0 )); then
    warn "Диск уже заполнен более чем на ${target}% — ничего не создаю"
    return 0
  fi
  if (( avail - need < min_free )); then
    need=$(( avail - min_free ))
    (( need > 0 )) || die "свободно меньше 2 ГиБ — тест небезопасен"
    warn "Ограничиваю размер, чтобы оставить 2 ГиБ свободными"
  fi
  CHAOS_FILE="${CHAOS_DIR}/fill-$(date +%s).bin"
  trap 'rm -f "${CHAOS_FILE}"; log "Временный файл ${CHAOS_FILE} удалён"' EXIT INT TERM
  det_begin disk
  fallocate -l "${need}" "${CHAOS_FILE}"
  log "Создан ${CHAOS_FILE} ($(numfmt --to=iec "${need}")), держу ${dur}s. Ожидается HostDiskSpaceLow (warning)."
  df -h "${CHAOS_DIR}" | tail -n1
  watch_progress "${dur}" HostDiskSpaceLow "1 - max(instance:node_filesystem_avail:ratio)"
  det_finish
}

cmd_app_down() {
  local dur="${1:-180}"
  log "Останавливаю demo-app на ${dur}s. Ожидается DemoAppDown (critical);"
  log "EndpointDown/5xx для service=demo-app будут подавлены inhibit_rules."
  trap 'dc start demo-app >/dev/null; log "demo-app запущено обратно"' EXIT INT TERM
  det_begin app-down
  dc stop demo-app
  watch_progress "${dur}" DemoAppDown '(sum(up{job="demo-app"}) or vector(0))'
  det_finish
  dc start demo-app
  trap - EXIT INT TERM
  wait_until 240 10 "DemoAppDown resolved" alert_not_firing DemoAppDown || true
}

cmd_errors() {
  local dur="${1:-420}" rate="${2:-0.5}"
  log "Chaos-режим demo-app: доля ошибок ${rate} на ${dur}s. Ожидается DemoAppHigh5xxRate (warning, затем critical)."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin errors
  chaos_api POST "{\"error_rate\": ${rate}, \"extra_latency_ms\": 0, \"duration_s\": ${dur}}"
  watch_progress "${dur}" DemoAppHigh5xxRate 'job:http_requests_5xx:ratio_rate5m{job="demo-app"}'
  det_finish
}

cmd_latency() {
  local dur="${1:-600}" ms="${2:-800}"
  log "Chaos-режим demo-app: +${ms}ms к /api/* на ${dur}s. Ожидается DemoAppHighLatencyP95 (p95 по 5m > 0.5 с, for 5m)."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin latency
  chaos_api POST "{\"error_rate\": 0, \"extra_latency_ms\": ${ms}, \"duration_s\": ${dur}}"
  watch_progress "${dur}" DemoAppHighLatencyP95 'job:http_request_duration_seconds:p95_5m{job="demo-app"}'
  det_finish
}

cmd_slo() {
  local dur="${1:-900}" rate="${2:-0.5}"
  log "SLO burn: доля ошибок ${rate} на ${dur}s. Burn rate 1h доступности вырастет выше 14.4;"
  log "SLOErrorBudgetBurnPage (critical) ожидается примерно через 10-15 минут (окна 1h и 5m + for 2m)."
  log "Параллельно сработает симптомный DemoAppHigh5xxRate — сравните тайминги на дашборде Demo App SLO."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin slo
  chaos_api POST "{\"error_rate\": ${rate}, \"extra_latency_ms\": 0, \"duration_s\": ${dur}}"
  watch_progress "${dur}" SLOErrorBudgetBurnPage 'max(slo:burn_rate:ratio_rate1h{slo="demo-app-availability"})'
  det_finish
  log "Остаток бюджета (30d): $(vm_scalar 'slo:error_budget_remaining:ratio{slo="demo-app-availability"}' | awk '{ printf "%.1f%%", $1 * 100 }')"
}

logs_alert_firing() {
  # logs_alert_firing ALERTNAME — алерт firing в vmalert-logs (правила по логам)
  incurl http://vmalert-logs:8880/api/v1/alerts \
    | jq -e --arg a "$1" '[.data.alerts[] | select(.name == $a and .state == "firing")] | length > 0' >/dev/null
}

cmd_ssh() {
  local attempts="${1:-15}" port="${SSH_PORT:-22}" i n
  [[ "${attempts}" =~ ^[0-9]+$ && "${attempts}" -ge 10 && "${attempts}" -le 50 ]] || die "число попыток: 10..50"
  require_cmd ssh
  log "SSH: ${attempts} входов несуществующим пользователем на 127.0.0.1:${port}."
  log "Безопасно: fail2ban не банит 127.0.0.0/8 (ignoreip), ufw не ограничивает loopback."
  det_begin ssh
  for i in $(seq "${attempts}"); do
    ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
      -o ConnectTimeout=5 -o LogLevel=ERROR -p "${port}" "obs-chaos-invalid-${i}@127.0.0.1" true \
      >/dev/null 2>&1 || true
  done
  log "Попытки отправлены. Жду доставки journald -> Alloy -> VictoriaLogs..."
  sleep 20
  n="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode 'query=_time:5m {job="systemd-journal", unit="ssh.service"} "Invalid user" | stats count() as n' \
    | jq -r '.n // "0"' || echo 0)"
  log "VictoriaLogs: записей \"Invalid user\" за 5 минут: ${n}"
  wait_until 300 15 "vmalert-logs: SSHBruteForceDetected firing" logs_alert_firing SSHBruteForceDetected || true
  det_finish
  log "Запрос в Grafana Explore (VictoriaLogs): {unit=\"ssh.service\"} \"Invalid user\" | extract \"from <ip> port \""
}

cmd_basic_auth() {
  local n="${1:-30}" i code got
  [[ "${n}" =~ ^[0-9]+$ && "${n}" -ge 20 && "${n}" -le 100 ]] || die "число запросов: 20..100 (порог алерта — 20 за 2 минуты)"
  log "Basic Auth: ${n} запросов с неверным паролем к https://alerts.${LAB_DOMAIN}/ (через ${EDGE_IP})."
  log "Безопасно: пользователь выдуманный, fail2ban на nginx не настроен (только sshd), с VM адрес в allowlist."
  det_begin basic-auth
  # Один процесс-источник: все запросы с одного адреса (stats by remote_addr).
  for i in $(seq "${n}"); do
    creds="obs-chaos:wrong-${i}"  # gitleaks:allow — намеренно неверный пароль учебной атаки
    code="$(curl -sS -o /dev/null -m 5 -w '%{http_code}' --cacert "${CA_FILE}" -u "${creds}" \
      --resolve "alerts.${LAB_DOMAIN}:443:${EDGE_IP}" "https://alerts.${LAB_DOMAIN}/chaos-basic-auth" 2>/dev/null || echo 000)"
    [[ "${code}" == 401 ]] || { warn "ответ ${code} вместо 401 (403 — адрес вне allowlist; 000 — TLS/сеть)"; break; }
  done
  log "Запросы отправлены. Жду доставки docker -> Alloy -> VictoriaLogs..."
  sleep 15
  got="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode 'query=_time:5m {service="nginx"} status:=401 | stats count() as n' \
    | jq -r '.n // "0"' || echo 0)"
  log "VictoriaLogs: ответов 401 за 5 минут: ${got}"
  wait_until 300 15 "vmalert-logs: EdgeBasicAuthBruteForce firing" logs_alert_firing EdgeBasicAuthBruteForce || true
  det_finish
  log "Запрос в Grafana Explore (VictoriaLogs): {service=\"nginx\"} status:=401 | stats by (remote_addr) count()"
}

am_notifications() {
  # сумма alertmanager_notifications(_failed)_total для интеграции: am_notifications METRIC INTEGRATION
  incurl http://alertmanager:9093/metrics \
    | awk -v m="$1" -v i="integration=\"$2\"" '$1 ~ "^"m"\\{" && index($1, i) { s += $2 } END { printf "%d", s }'
}

mailpit_has() {
  # mailpit_has TEST_ID SUBJECT_PREFIX
  incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=$1" \
    | jq -e --arg p "$2" '[.messages[]? | select(.Subject | startswith($p))] | length > 0' >/dev/null
}

e2e_cleanup() {
  [[ -n "${E2E_PUSHER_PID}" ]] && kill "${E2E_PUSHER_PID}" 2>/dev/null
  [[ -n "${E2E_ID}" ]] && vm_import "obs_chaos_e2e_trigger{test_id=\"${E2E_ID}\"} 0" >/dev/null 2>&1
  return 0
}

cmd_alert_e2e() {
  local timeout="${1:-180}" id mode base_total=0 base_failed=0
  id="e2e-$(date +%s)"
  E2E_ID="${id}"
  mode="telegram"
  [[ "${ALERTMANAGER_CONFIG}" == "alertmanager.offline.yml" ]] && mode="mailpit"
  log "Сквозной тест доставки: test_id=${id}, канал=${mode}"
  if [[ "${mode}" == "telegram" ]]; then
    base_total="$(am_notifications alertmanager_notifications_total telegram)"
    base_failed="$(am_notifications alertmanager_notifications_failed_total telegram)"
  fi

  det_begin alert-e2e
  ( while :; do vm_import "obs_chaos_e2e_trigger{test_id=\"${id}\"} 1" >/dev/null 2>&1 || true; sleep 10; done ) &
  E2E_PUSHER_PID=$!
  trap e2e_cleanup EXIT INT TERM

  wait_until "${timeout}" 5 "vmalert: ChaosE2ETest firing" e2e_firing_in_vmalert "${id}"
  wait_until 90 5 "Alertmanager получил алерт" e2e_in_alertmanager "${id}"
  if [[ "${mode}" == "mailpit" ]]; then
    wait_until 90 5 "Mailpit: письмо [FIRING]" mailpit_has "${id}" "[FIRING"
  else
    wait_until 90 5 "Telegram: Alertmanager отправил уведомление (+1)" \
      e2e_telegram_sent "$(( base_total + 1 ))"
  fi

  det_finish
  log "Снимаю триггер -> ожидаем RESOLVED"
  e2e_cleanup
  E2E_PUSHER_PID=""
  wait_until "${timeout}" 5 "vmalert: алерт больше не firing" e2e_not_firing_in_vmalert "${id}"
  if [[ "${mode}" == "mailpit" ]]; then
    wait_until 120 5 "Mailpit: письмо [RESOLVED]" mailpit_has "${id}" "[RESOLVED"
    log "Письма: https://alerts.${LAB_DOMAIN}/mailpit/ (поиск: ${id})"
  else
    wait_until 120 5 "Telegram: отправлено уведомление RESOLVED (+2)" \
      e2e_telegram_sent "$(( base_total + 2 ))"
    local failed_now
    failed_now="$(am_notifications alertmanager_notifications_failed_total telegram)"
    if (( failed_now > base_failed )); then
      fail "есть ошибки отправки в Telegram (+$(( failed_now - base_failed ))) — см. README Troubleshooting #9"
      return 1
    fi
    log "Проверьте чат Telegram: два сообщения ChaosE2ETest (FIRING и RESOLVED) с test_id=${id}"
  fi
  trap - EXIT INT TERM
}

e2e_firing_in_vmalert() {
  incurl http://vmalert:8880/api/v1/alerts \
    | jq -e --arg id "$1" '[.data.alerts[] | select(.labels.test_id == $id and .state == "firing")] | length > 0' >/dev/null
}

e2e_not_firing_in_vmalert() { ! e2e_firing_in_vmalert "$1"; }

e2e_in_alertmanager() {
  incurl -G http://alertmanager:9093/api/v2/alerts --data-urlencode "filter=test_id=\"$1\"" \
    | jq -e 'length > 0' >/dev/null
}

e2e_telegram_sent() {
  (( $(am_notifications alertmanager_notifications_total telegram) >= $1 ))
}

cmd_correlation() {
  local rid code rows
  rid="corr-$(date +%s)-${RANDOM}"
  log "Запрос через nginx (TLS) с X-Request-ID: ${rid} -> /api/error?code=500"
  code="$(curl -sS -o /dev/null -w '%{http_code}' --cacert "${CA_FILE}" \
    --resolve "app.${LAB_DOMAIN}:443:${EDGE_IP}" -H "X-Request-ID: ${rid}" \
    "https://app.${LAB_DOMAIN}/api/error?code=500")"
  log "Ответ: HTTP ${code}. Жду доставки логов (Alloy -> VictoriaLogs)..."
  sleep 15
  rows="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode "query=_time:15m request_id:=\"${rid}\" | fields _time, service, detected_level, status, _msg" || true)"
  if [[ -z "${rows}" ]]; then
    fail "логи с request_id=${rid} не найдены (подождите ещё 30 с и повторите запрос из инструкции ниже)"
  else
    printf '%s\n' "${rows}" | jq -r '"    \(._time)  \(.service)  [\(.detected_level)]  status=\(.status // "-")  \(._msg)"'
    ok "найдено записей: $(printf '%s\n' "${rows}" | grep -c .) (ожидается >= 2: nginx и demo-app)"
  fi
  cat <<EOF

  Как найти этот запрос в Grafana:
    1) Дашборд Logs Explorer:
       https://grafana.${LAB_DOMAIN}/d/obs-logs-explorer?var-request_id=${rid}
    2) Или Explore -> источник VictoriaLogs -> запрос (LogsQL):
       request_id:="${rid}"
    3) Время запроса: $(date '+%F %T %Z') — сузьте диапазон до ±5 минут.
EOF
}

[[ $# -ge 1 ]] || usage
action="$1"
shift
case "${action}" in
  health) exec "${STACK_DIR}/scripts/verify.sh" ;;
  cpu) cmd_cpu "$@" ;;
  disk) cmd_disk "$@" ;;
  app-down) cmd_app_down "$@" ;;
  errors) cmd_errors "$@" ;;
  latency) cmd_latency "$@" ;;
  slo) cmd_slo "$@" ;;
  ssh) cmd_ssh "$@" ;;
  basic-auth) cmd_basic_auth "$@" ;;
  cardinality) cmd_cardinality "$@" ;;
  report) det_report ;;
  status) chaos_api GET ;;
  reset) chaos_api DELETE ;;
  alert-e2e) cmd_alert_e2e "$@" ;;
  correlation) cmd_correlation ;;
  *) usage ;;
esac
