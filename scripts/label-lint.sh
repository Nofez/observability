#!/usr/bin/env bash
# =============================================================================
# scripts/label-lint.sh — статический линт измерений меток: бюджет кардинальности
# начинается до того, как правка уедет на машину (README 2.8, ADR-0010).
# Точное число рядов статически не предсказать, но «правка добавляет метку» и
# «у метки неограниченный домен значений» видно по тексту:
#   * denylist — метки, чьи значения не ограничены (id, user, email, ip, path, url,
#     request_id, trace_id, session, timestamp, message, ...): в метках метрик и
#     потоков логов запрещены; исключение — только ci/label-allowlist.txt с обоснованием;
#   * храповик — каждое НОВОЕ измерение (источник + метка) против ci/label-baseline.txt
#     требует осознанного решения: ревью домена значений, затем --update.
# Источники: app/*.py (метрики prometheus_client), vmagent.yml и targets/*.yml (target_label,
# метки целей), правила vmalert (labels:, label_set/label_replace), Alloy (метки потоков логов).
#   ./scripts/label-lint.sh            # проверка (make lint: labels)
#   ./scripts/label-lint.sh --list     # все измерения: источник<TAB>метка
#   ./scripts/label-lint.sh --update   # переписать baseline (после ревью новых меток)
# Нужны только bash/awk/sed/grep/sort/comm.
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
BASELINE="ci/label-baseline.txt"
ALLOWLIST="ci/label-allowlist.txt"
DENY='^(id|uuid|guid|user|user_id|username|email|ip|client_ip|remote_addr|addr|path|url|uri|query|request_id|trace_id|span_id|session|session_id|token|timestamp|time|message|msg|error|series_id)$'

extract() {
  # app: имя метрики и список меток определения (определение может занимать несколько строк)
  awk '
    /= *(Counter|Gauge|Histogram|Summary)\(/ { inside = 1; buf = ""; depth = 0 }
    inside {
      buf = buf " " $0; line = $0
      o = gsub(/\(/, "(", line); c = gsub(/\)/, ")", line); depth += o - c
      if (depth <= 0) {
        inside = 0; name = "?"
        if (match(buf, /"[a-zA-Z_:][a-zA-Z0-9_:]*"/)) name = substr(buf, RSTART + 1, RLENGTH - 2)
        rest = buf; sub(/buckets=\([^)]*\)/, "", rest)
        if (match(rest, /\[[^]]*\]/)) {
          l = substr(rest, RSTART + 1, RLENGTH - 2)
          while (match(l, /"[a-zA-Z_][a-zA-Z0-9_]*"/)) { print "app:" name "\t" substr(l, RSTART + 1, RLENGTH - 2); l = substr(l, RSTART + RLENGTH) }
        }
      }
    }' app/*.py

  # vmagent: target_label и ключи static labels — по job
  awk '
    /^  - job_name:/ { job = $3; inl = 0 }
    /target_label:/ { v = $0; sub(/.*target_label:[[:space:]]*/, "", v); gsub(/["\047[:space:]]/, "", v)
      if (v !~ /^__/) print "vmagent:" job "\t" v }
    inl { if (match($0, /[^ ]/) > li && $0 !~ /^[[:space:]]*-/) { k = $1; sub(/:.*/, "", k); print "vmagent:" job "\t" k; next } else inl = 0 }
    /^[[:space:]]*labels:[[:space:]]*$/ { li = match($0, /[^ ]/); inl = 1 }
  ' configs/vmagent/vmagent.yml
  # file_sd: метки целей в configs/vmagent/targets/<job>.yml
  awk '
    FNR == 1 { job = FILENAME; sub(/.*\//, "", job); sub(/\.ya?ml$/, "", job); inl = 0 }
    inl { if (match($0, /[^ ]/) > li && $0 !~ /^[[:space:]]*-/) { k = $1; sub(/:.*/, "", k); if (k !~ /^__/) print "vmagent:" job "\t" k; next } else inl = 0 }
    /^[[:space:]]*labels:[[:space:]]*$/ { li = match($0, /[^ ]/); inl = 1 }
  ' configs/vmagent/targets/*.yml

  # правила: статические метки алертов и назначения label_set/label_replace
  awk '
    function short(f) { sub(/.*\//, "", f); return f }
    # имя метки — первая строка в кавычках после первой запятой ВЕРХНЕГО уровня вызова:
    # в первом аргументе label_set(...) свои кавычки ({job="vmagent"}) и запятые
    function lbl_arg(t,   i, n, ch, d, q, rest) { d = 0; q = 0; n = length(t)
      for (i = 1; i <= n; i++) { ch = substr(t, i, 1)
        if (q) { if (ch == "\"") q = 0; continue }
        if (ch == "\"") { q = 1; continue }
        if (ch == "(" || ch == "{" || ch == "[") d++
        else if (ch == ")" || ch == "}" || ch == "]") { if (d == 0) return ""; d-- }
        else if (ch == "," && d == 0) { rest = substr(t, i + 1)
          if (match(rest, /"[a-zA-Z_][a-zA-Z0-9_]*"/)) return substr(rest, RSTART + 1, RLENGTH - 2); return "" } }
      return "" }
    /^        labels:[[:space:]]*$/ { inl = 1; next }
    inl && /^          [a-zA-Z_][a-zA-Z0-9_]*:/ { k = $1; sub(/:.*/, "", k); print "rules:" short(FILENAME) "\t" k; next }
    inl && !/^          / { inl = 0 }
    { t = $0
      while (match(t, /label_(set|replace)\(/)) {
        t = substr(t, RSTART + RLENGTH); m = lbl_arg(t)
        if (m != "") print "rules:" short(FILENAME) "\t" m } }
  ' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml

  # Alloy: метки потоков логов (каждое значение — отдельный поток VictoriaLogs)
  awk '
    /target_label[[:space:]]*=/ { v = $0; sub(/.*target_label[[:space:]]*=[[:space:]]*"/, "", v); sub(/".*/, "", v)
      if (v !~ /^__/) print "alloy\t" v }
    /(^|[^_a-z])(values|labels)[[:space:]]*=[[:space:]]*\{/ { t = $0; sub(/.*=[[:space:]]*\{/, "", t); sub(/\}.*/, "", t)
      n = split(t, kv, ","); for (i = 1; i <= n; i++) { k = kv[i]; sub(/=.*/, "", k); gsub(/[[:space:]"]/, "", k); if (k != "") print "alloy\t" k } }
  ' configs/alloy/config.alloy
}

list() { extract | LC_ALL=C sort -u; }

allowed() {  # allowed ИСТОЧНИК МЕТКА — есть ли строка в allowlist (комментарии после #)
  [[ -f "${ALLOWLIST}" ]] && sed 's/#.*//' "${ALLOWLIST}" | awk -v s="$1" -v l="$2" '$1 == s && $2 == l { f = 1 } END { exit !f }'
}

case "${1:-}" in
  --list) list ;;
  --update)
    {
      echo "# ci/label-baseline.txt — известные измерения меток (scripts/label-lint.sh --update)."
      echo "# Новая строка в диффе = новое измерение: ревьюер проверяет, что домен значений ограничен."
      list
    } >"${BASELINE}"
    echo "Обновлён ${BASELINE}: $(list | wc -l | tr -d ' ') измерений"
    ;;
  "")
    rc=0
    cur="$(list)"
    while IFS=$'\t' read -r src lbl; do
      [[ -z "${lbl}" ]] && continue
      if [[ "${lbl}" =~ ${DENY} ]] && ! allowed "${src}" "${lbl}"; then
        echo "НЕОГРАНИЧЕННАЯ МЕТКА: ${src} -> ${lbl} — у таких меток нет предела значений (каждый id/путь/IP — новый ряд)." >&2
        echo "  Уберите метку или добавьте в ${ALLOWLIST} строку «${src} ${lbl}  # почему это безопасно»." >&2
        rc=1
      fi
    done <<<"${cur}"
    [[ -f "${BASELINE}" ]] || { echo "нет ${BASELINE}: ./scripts/label-lint.sh --update" >&2; exit 1; }
    new="$(LC_ALL=C comm -23 <(printf '%s\n' "${cur}") <(grep -v '^#' "${BASELINE}" | LC_ALL=C sort -u) || true)"
    if [[ -n "${new}" ]]; then
      echo "Новые измерения меток (нет в ${BASELINE}):" >&2
      printf '  %s\n' "${new//$'\t'/ -> }" >&2
      echo "  Проверьте, что домен значений ограничен (шаблон маршрута — да, сырой URL — нет), и выполните --update." >&2
      rc=1
    fi
    gone="$(LC_ALL=C comm -13 <(printf '%s\n' "${cur}") <(grep -v '^#' "${BASELINE}" | LC_ALL=C sort -u) || true)"
    [[ -z "${gone}" ]] || echo "Измерения исчезли (можно убрать из baseline через --update): ${gone//$'\n'/; }"
    [[ "${rc}" -eq 0 ]] && echo "Метки: $(printf '%s\n' "${cur}" | wc -l | tr -d ' ') измерений, новых нет, неограниченных вне allowlist нет"
    exit "${rc}"
    ;;
  *) echo "использование: $0 [--list|--update]" >&2; exit 2 ;;
esac
