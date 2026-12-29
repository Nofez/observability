# shellcheck shell=bash
# =============================================================================
# scripts/lib/detection.sh — замер времени обнаружения для chaos-сценариев
# (README 2.9, ADR-0010). Подключается из scripts/chaos-test.sh после common.sh.
#   det_begin СЦЕНАРИЙ   непосредственно перед инъекцией: t0 и фоновый опрос
#   det_finish           после сценария (сбой ещё активен): отметки, сравнение
#                        с моделью и бюджетом, textfile obs_detection_*, журнал
#   det_report           журнал замеров: прогоны, доля «в бюджете», медиана
# Отметки (секунды от t0 — момента инъекции):
#   t1 сигнал     сбой виден в хранилище: первый сэмпл, где сигнал сценария истинен
#                 (метка времени scrape; для logsql: — время записи лога)
#   t2 pending    алерт впервые активен в API vmalert / vmalert-logs  } опрос раз
#   t3 firing     алерт впервые firing                                } в ~5 с,
#   t4 уведомление  Mailpit: время письма [FIRING]; Telegram: рост      часы VM
#                 alertmanager_notifications_total (опрос Alertmanager)
# Каждый этап сравнивается со своей ручкой из scripts/detection-model.sh.
# =============================================================================

DET_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DET_SCENARIOS="${DET_SCENARIOS:-${DET_ROOT}/tests/e2e/scenarios.txt}"
DET_DIR="${DET_DIR:-${XDG_STATE_HOME:-${HOME}/.local/state}/obs-lab}"
DET_HISTORY="${DET_DIR}/detection-history.tsv"
DET_POLL_INTERVAL="${DET_POLL_INTERVAL:-4}"
DET_SCENARIO="" DET_ALERT="" DET_BUDGET="" DET_SIGNAL="" DET_T0="" DET_URL="" DET_MODE=""
DET_POLL_PID="" DET_POLL_FILE="" DET_DIRTY=0 DET_NOTIFY_BASE=0
declare -A DET_MODEL=()

det_field() {
  # det_field СЦЕНАРИЙ НОМЕР_ПОЛЯ — поле 5 (сигнал) берётся целиком, в нём бывают ";"
  awk -v s="$1" -v n="$2" '
    /^[[:space:]]*(#|$)/ { next }
    { i = index($0, ";"); if (substr($0, 1, i - 1) != s) next
      rest = $0
      for (k = 1; k < n; k++) { i = index(rest, ";"); if (i == 0) { rest = ""; break } rest = substr(rest, i + 1) }
      if (n < 5) { i = index(rest, ";"); if (i) rest = substr(rest, 1, i - 1) }
      print rest; exit }' "${DET_SCENARIOS}"
}

det_model_load() {
  local k v
  DET_MODEL=()
  while IFS='=' read -r k v; do
    [[ -n "${k}" ]] && DET_MODEL["${k}"]="${v}"
  done < <("${DET_ROOT}/scripts/detection-model.sh" --alert "$1" 2>/dev/null || true)
}

det_alert_state() {
  # "firing" | "pending" | "" — по API нужного vmalert
  incurl "${DET_URL}/api/v1/alerts" 2>/dev/null \
    | jq -r --arg a "${DET_ALERT}" '[.data.alerts[]? | select(.name == $a) | .state]
        | if index("firing") != null then "firing" elif length > 0 then .[0] else "" end' 2>/dev/null || true
}

det_notified_at() {
  # unix-время первого уведомления о firing после t0 (пусто — ещё нет)
  local n
  if [[ "${DET_MODE}" == "mailpit" ]]; then
    incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=subject:${DET_ALERT}" 2>/dev/null \
      | jq -r '.messages[]? | select(.Subject | startswith("[FIRING")) | .Created' 2>/dev/null \
      | while read -r c; do date -d "${c}" +%s 2>/dev/null || true; done \
      | awk -v t0="${DET_T0}" '$1 >= t0 && (m == "" || $1 < m) { m = $1 } END { if (m != "") print m }'
  else
    n="$(am_notifications alertmanager_notifications_total telegram 2>/dev/null || echo 0)"
    if (( n > DET_NOTIFY_BASE )); then date +%s; fi
  fi
}

det_poll() {
  # фон: первые моменты pending / firing / уведомления; сам завершается, если
  # родительский скрипт умер (Ctrl+C), и по жёсткому сроку
  local parent="$1" st p="" f="" n deadline
  deadline=$(( DET_T0 + DET_BUDGET * 2 + 300 ))
  while (( $(date +%s) < deadline )) && kill -0 "${parent}" 2>/dev/null; do
    if [[ -z "${f}" ]]; then
      st="$(det_alert_state)"
      if [[ -z "${p}" && ( "${st}" == "pending" || "${st}" == "firing" ) ]]; then
        p="$(date +%s)"; echo "pending ${p}" >>"${DET_POLL_FILE}"
      fi
      if [[ "${st}" == "firing" ]]; then f="$(date +%s)"; echo "firing ${f}" >>"${DET_POLL_FILE}"; fi
    else
      n="$(det_notified_at || true)"
      if [[ -n "${n}" ]]; then echo "notified ${n}" >>"${DET_POLL_FILE}"; break; fi
    fi
    sleep "${DET_POLL_INTERVAL}"
  done
}

det_signal_at() {
  # t1: первый момент >= t0, когда сигнал сценария истинен
  local end
  end="$(date +%s)"
  if [[ "${DET_SIGNAL}" == logsql:* ]]; then
    incurl -G http://victorialogs:9428/select/logsql/query \
      --data-urlencode "query=${DET_SIGNAL#logsql:} | sort by (_time) | limit 1 | fields _time" \
      --data-urlencode "start=${DET_T0}" --data-urlencode "end=${end}" 2>/dev/null \
      | jq -r '._time // empty' 2>/dev/null \
      | while read -r t; do date -d "${t}" +%s 2>/dev/null || true; done
  else
    # шаг 1 с: первая точка ряда = первый сэмпл, где условие истинно (округление вверх)
    incurl -G http://victoriametrics:8428/api/v1/query_range \
      --data-urlencode "query=${DET_SIGNAL}" --data-urlencode "start=${DET_T0}" \
      --data-urlencode "end=${end}" --data-urlencode "step=1s" --data-urlencode "nocache=1" 2>/dev/null \
      | jq -r '[.data.result[]?.values[0][0]] | min // empty' 2>/dev/null \
      | awk '{ printf "%d\n", $1 + 0.999 }'
  fi
}

det_begin() {
  DET_SCENARIO="$1"
  DET_ALERT="$(det_field "$1" 2)"
  DET_BUDGET="$(det_field "$1" 3)"
  DET_SIGNAL="$(det_field "$1" 5)"
  if [[ -z "${DET_ALERT}" || ! "${DET_BUDGET}" =~ ^[0-9]+$ ]]; then
    warn "сценарий $1 не описан в ${DET_SCENARIOS} — замер времени обнаружения пропущен"
    DET_ALERT=""
    return 0
  fi
  det_model_load "${DET_ALERT}"
  DET_URL="http://vmalert:8880"
  [[ "${DET_MODEL[JOB]:-}" == "логи" ]] && DET_URL="http://vmalert-logs:8880"
  DET_MODE="telegram"
  [[ "${ALERTMANAGER_CONFIG:-}" == "alertmanager.offline.yml" ]] && DET_MODE="mailpit"
  DET_DIRTY=0
  if [[ -n "$(det_alert_state)" ]]; then
    warn "${DET_ALERT} уже активен до инъекции — замер будет помечен как недостоверный и не попадёт в метрики"
    DET_DIRTY=1
  fi
  DET_NOTIFY_BASE=0
  if [[ "${DET_MODE}" == "telegram" ]]; then
    DET_NOTIFY_BASE="$(am_notifications alertmanager_notifications_total telegram 2>/dev/null || echo 0)"
  fi
  DET_POLL_FILE="$(mktemp)"
  log "Замер обнаружения: ${DET_ALERT}; бюджет ${DET_BUDGET} с; модель: ≤ ${DET_MODEL[BASE]:-?} с без окна, ≤ ${DET_MODEL[FULL]:-?} с с окном"
  DET_T0="$(date +%s)"
  det_poll "$$" &
  DET_POLL_PID=$!
}

det_row() {
  # det_row ЭТАП ОТ_T0 ДЛИТЕЛЬНОСТЬ МОДЕЛЬ РУЧКА — строка таблицы; "!" — этап дольше модели
  local mark=" "
  if [[ "$3" =~ ^[0-9]+$ && "$4" =~ ^[0-9]+$ ]] && (( $3 > $4 )); then mark="!"; fi
  printf '    %s %-13s %9s %9s %9s   %s\n' "${mark}" "$1" "$2" "$3" "≤ $4" "$5"
}

det_finish() {
  [[ -n "${DET_ALERT}" && -n "${DET_T0}" ]] || return 0
  local t1="" t2="" t3="" t4="" k v deadline detected=0 verdict total="" runs ok_runs lbl
  local S="${DET_MODEL[S]:-0}" R="${DET_MODEL[R]:-0}" D="${DET_MODEL[D]:-0}" G="${DET_MODEL[G]:-0}"
  local W="${DET_MODEL[W]:-0}" F="${DET_MODEL[F]:-0}" N="${DET_MODEL[N]:-0}"
  # алерт уже pending — даём дойти до firing (for + такт); firing — даём дойти уведомлению
  deadline=$(( $(date +%s) + F + G + N + 60 ))
  while kill -0 "${DET_POLL_PID}" 2>/dev/null && (( $(date +%s) < deadline )) \
    && grep -q '^pending ' "${DET_POLL_FILE}" && ! grep -q '^notified ' "${DET_POLL_FILE}"; do
    sleep 5
  done
  kill "${DET_POLL_PID}" 2>/dev/null || true
  wait "${DET_POLL_PID}" 2>/dev/null || true
  while read -r k v; do
    case "${k}" in pending) t2="${v}" ;; firing) t3="${v}" ;; notified) t4="${v}" ;; esac
  done <"${DET_POLL_FILE}"
  rm -f "${DET_POLL_FILE}"
  # VictoriaMetrics не отдаёт последние 30 с (-search.latencyOffset): сигнал ищем после паузы
  sleep 31
  t1="$(det_signal_at || true)"
  [[ -n "${t3}" ]] && detected=1
  [[ -n "${t4}" ]] && total=$(( t4 - DET_T0 ))

  log "Время обнаружения: ${DET_SCENARIO} -> ${DET_ALERT} (t0 = $(date -d "@${DET_T0}" +%H:%M:%S), канал ${DET_MODE})"
  printf '      %-13s %9s %9s %9s   %s\n' "этап" "от t0, с" "этап, с" "модель, с" "ручка конфигурации"
  local prev="${DET_T0}" sig_bound=$(( 2 * S ))
  [[ "${DET_MODEL[JOB]:-}" == "логи" ]] && sig_bound=10
  if [[ -n "${t1}" ]]; then
    det_row "сигнал" "$(( t1 - DET_T0 ))" "$(( t1 - DET_T0 ))" "${sig_bound}" "scrape_interval ${S}s job ${DET_MODEL[JOB]:-?} (rate/irate — 2 сэмпла)"
    prev="${t1}"
  else
    det_row "сигнал" "-" "-" "${sig_bound}" "сигнал не найден в хранилище (условие в tests/e2e/scenarios.txt)"
  fi
  if [[ -n "${t2}" ]]; then
    det_row "pending" "$(( t2 - DET_T0 ))" "$(( t2 - prev ))" "$(( R + D + G + W ))" "записи ${R}s + evalDelay ${D}s + такт ${G}s + окно ${W}s"
    prev="${t2}"
  else
    det_row "pending" "-" "-" "$(( R + D + G + W ))" "алерт так и не стал активным"
  fi
  if [[ -n "${t3}" ]]; then
    det_row "firing" "$(( t3 - DET_T0 ))" "$(( t3 - prev ))" "$(( F + DET_POLL_INTERVAL + 2 ))" "for ${F}s (с округлением до такта) + шаг опроса"
    prev="${t3}"
  else
    det_row "firing" "-" "-" "$(( F + DET_POLL_INTERVAL + 2 ))" "за время сценария алерт не дошёл до firing"
  fi
  if [[ -n "${t4}" ]]; then
    det_row "уведомление" "$(( t4 - DET_T0 ))" "$(( t4 - prev ))" "$(( N + 10 ))" "group_wait ${N}s (${DET_MODEL[ROUTE]:-?}) + отправка"
  else
    det_row "уведомление" "-" "-" "$(( N + 10 ))" "уведомление не замечено (${DET_MODE})"
  fi
  if [[ -n "${total}" ]] && (( total <= DET_BUDGET )); then
    verdict="ok"; ok "итого ${total} с из бюджета ${DET_BUDGET} с"
  elif [[ -n "${total}" ]]; then
    verdict="over"; fail "итого ${total} с — дольше бюджета ${DET_BUDGET} с: смотрите этап с «!» и его ручку"
  elif (( detected )); then
    verdict="no-notify"; fail "алерт firing, но уведомление не замечено — проверьте маршрут и канал (make verify)"
  else
    verdict="missed"; fail "алерт ${DET_ALERT} не сработал за время сценария — этот режим отказа стенд сейчас не видит"
  fi

  if (( DET_DIRTY )); then
    warn "замер недостоверен (алерт был активен до инъекции) — в журнал и метрики не записан"
    DET_ALERT=""
    return 0
  fi
  mkdir -p "${DET_DIR}"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -d "@${DET_T0}" +%Y-%m-%dT%H:%M:%S%z)" "${DET_SCENARIO}" "${DET_ALERT}" \
    "$( [[ -n "${t1}" ]] && echo $(( t1 - DET_T0 )) || echo -)" "$( [[ -n "${t2}" ]] && echo $(( t2 - DET_T0 )) || echo -)" \
    "$( [[ -n "${t3}" ]] && echo $(( t3 - DET_T0 )) || echo -)" "${total:--}" "${DET_BUDGET}" "${verdict}" "${DET_MODE}" >>"${DET_HISTORY}"
  read -r runs ok_runs < <(awk -F'\t' -v s="${DET_SCENARIO}" '$2 == s { r++; if ($9 == "ok") o++ } END { print r + 0, o + 0 }' "${DET_HISTORY}")
  # метка alert, а не alertname: alertname в алерте vmalert всегда = имя правила
  lbl="scenario=\"${DET_SCENARIO}\",alert=\"${DET_ALERT}\""
  write_textfile_metrics "obs_detection_${DET_SCENARIO//-/_}" "$(
    echo '# HELP obs_detection_latency_seconds Seconds from fault injection to the stage (last chaos run).'
    echo '# TYPE obs_detection_latency_seconds gauge'
    if [[ -n "${t1}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"signal\"} $(( t1 - DET_T0 ))"; fi
    if [[ -n "${t2}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"pending\"} $(( t2 - DET_T0 ))"; fi
    if [[ -n "${t3}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"firing\"} $(( t3 - DET_T0 ))"; fi
    if [[ -n "${t4}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"notified\"} ${total}"; fi
    echo '# HELP obs_detection_budget_seconds Notification budget of the scenario (tests/e2e/scenarios.txt).'
    echo '# TYPE obs_detection_budget_seconds gauge'
    echo "obs_detection_budget_seconds{${lbl}} ${DET_BUDGET}"
    echo '# HELP obs_detection_detected 1 if the expected alert reached firing during the last run.'
    echo '# TYPE obs_detection_detected gauge'
    echo "obs_detection_detected{${lbl}} ${detected}"
    echo '# HELP obs_detection_last_run_timestamp_seconds Unix time of the last measured run.'
    echo '# TYPE obs_detection_last_run_timestamp_seconds gauge'
    echo "obs_detection_last_run_timestamp_seconds{${lbl}} ${DET_T0}"
    echo '# HELP obs_detection_runs_total Measured runs of the scenario (history file).'
    echo '# TYPE obs_detection_runs_total counter'
    echo "obs_detection_runs_total{${lbl}} ${runs}"
    echo '# HELP obs_detection_runs_within_budget_total Runs notified within the budget.'
    echo '# TYPE obs_detection_runs_within_budget_total counter'
    echo "obs_detection_runs_within_budget_total{${lbl}} ${ok_runs}"
  )"
  log "Замер записан: ${DET_HISTORY}; метрики obs_detection_* (textfile, видны через ~15 с)"
  DET_ALERT=""
}

det_report() {
  [[ -s "${DET_HISTORY}" ]] || { log "Журнал замеров пуст (${DET_HISTORY}): запустите любой make chaos-<сценарий>"; return 0; }
  log "Последние замеры (${DET_HISTORY}; секунды от инъекции):"
  printf '    %-25s %-12s %-32s %6s %7s %6s %8s %7s %s\n' "время" "сценарий" "алерт" "сигнал" "pending" "firing" "уведомл." "бюджет" "итог"
  tail -n 15 "${DET_HISTORY}" | while IFS=$'\t' read -r ts sc al s p f n b v m; do
    printf '    %-25s %-12s %-32s %6s %7s %6s %8s %7s %s (%s)\n' "${ts}" "${sc}" "${al}" "${s}" "${p}" "${f}" "${n}" "${b}" "${v}" "${m}"
  done
  log "По сценариям: прогонов, в бюджете, медиана и худшее время до уведомления:"
  awk -F'\t' '
    { r[$2]++; if ($9 == "ok") o[$2]++; if ($7 != "-") { n[$2]++; v[$2, n[$2]] = $7 + 0 } b[$2] = $8 }
    END {
      for (s in r) {
        k = n[s]; for (i = 1; i <= k; i++) for (j = i + 1; j <= k; j++) if (v[s, j] < v[s, i]) { t = v[s, i]; v[s, i] = v[s, j]; v[s, j] = t }
        med = (k == 0) ? "-" : (k % 2 ? v[s, (k + 1) / 2] : (v[s, k / 2] + v[s, k / 2 + 1]) / 2)
        worst = (k == 0) ? "-" : v[s, k]
        printf "    %-12s прогонов %3d   в бюджете %3d (%3d%%)   медиана %5s с   худшее %5s с   бюджет %s с\n", s, r[s], o[s] + 0, 100 * (o[s] + 0) / r[s], med, worst, b[s]
      }
    }' "${DET_HISTORY}" | sort
}
