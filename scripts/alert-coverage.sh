#!/usr/bin/env bash
# =============================================================================
# scripts/alert-coverage.sh — покрытие правил алертинга как измеряемая величина
# (README 2.9, ADR-0010). Уровни для каждого алерта (по имени):
#   none  правило есть, но никто не видел, как оно срабатывает;
#   unit  vmalert-tool unittest доказывает firing (позитивный кейс); колонка «−»
#         показывает, есть ли и негативный кейс (алерт молчит / resolved);
#   e2e   chaos-сценарий поднимает алерт на живом стенде до уведомления
#         (tests/e2e/scenarios.txt); подтверждено — последний замер
#         obs_detection_detected=1 (только на VM, из textfile).
# Правила по логам (vmalert-logs) unit-тестом не покрыть: vmalert-tool не умеет
# VictoriaLogs — для них достижимы только none и e2e.
#   ./scripts/alert-coverage.sh                  # сводка + таблица Markdown
#   ./scripts/alert-coverage.sh --summary        # одна строка
#   ./scripts/alert-coverage.sh --tsv            # alert|severity|unit|negative|e2e|level
#   ./scripts/alert-coverage.sh --check          # код 1, если unit-покрытие ниже tests/alert-coverage.min
#   ./scripts/alert-coverage.sh --prom           # метрики obs_alert_coverage* (Prometheus text)
#   ./scripts/alert-coverage.sh --write-textfile # [VM] то же — в textfile collector node_exporter
#   ./scripts/alert-coverage.sh --graveyard [ДНЕЙ=30]  # [VM] «кладбище алертов»: не срабатывали
#                                                # N дней и ничем не проверены — вероятно, мертвы
# Метка алерта в метриках — alert, а не alertname: alertname зарезервирована конвейером
# алертинга (vmalert ставит в неё имя правила).
# Нужны только bash/awk/sed/grep (graveyard и write-textfile — ещё docker/jq на VM).
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
MODE="${1:---markdown}"
MIN_FILE="tests/alert-coverage.min"
SCENARIOS="tests/e2e/scenarios.txt"

# alert|severity|файл — по одному разу на имя. Severity — СТАРШАЯ из правил с этим именем:
# у двухуровневых алертов (warning + critical под одним именем) класс критичности — critical,
# потому что такой алерт может разбудить человека.
alerts() {
  awk 'function rank(x) { return x == "critical" ? 3 : x == "warning" ? 2 : x == "info" ? 1 : x == "none" ? 0 : -1 }
       /^[[:space:]]*- (name|record):/ { n = ""; next }
       /^[[:space:]]*- alert:/ { n = $3; if (!(n in S)) { S[n] = "-"; F[n] = FILENAME; O[++k] = n } next }
       /^[[:space:]]*severity:/ && n != "" { if (rank($2) > rank(S[n])) S[n] = $2 }
       END { for (i = 1; i <= k; i++) print O[i] "|" S[O[i]] "|" F[O[i]] }' \
    configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml
}

# alert|pos|neg — по unit-тестам: exp_alerts с элементами — позитивный кейс, [] — негативный
unit_cases() {
  awk '/^[[:space:]]*alertname:/ { a = $2 }
       /^[[:space:]]*exp_alerts:/ && a != "" { if ($0 ~ /\[\]/) neg[a] = 1; else pos[a] = 1 }
       END { for (x in pos) print x "|1|" (x in neg); for (x in neg) if (!(x in pos)) print x "|0|1" }' \
    tests/vmalert/*.test.yml
}

e2e_cases() {  # alert|сценарий
  awk -F';' '/^[[:space:]]*(#|$)/ { next } { print $2 "|" $1 }' "${SCENARIOS}"
}

table_tsv() {
  local u e
  u="$(unit_cases)"
  e="$(e2e_cases)"
  alerts | awk -F'|' -v u="${u}" -v e="${e}" '
    BEGIN { n = split(u, L, "\n"); for (i = 1; i <= n; i++) { split(L[i], p, "|"); POS[p[1]] = p[2]; NEG[p[1]] = p[3] }
            # значение считаем до присваивания: mawk создаёт элемент массива раньше проверки "in"
            n = split(e, L, "\n"); for (i = 1; i <= n; i++) { split(L[i], p, "|"); k = p[1]; if (k == "") continue
              v = (k in E2E) ? E2E[k] "," p[2] : p[2]; E2E[k] = v } }
    { a = $1; un = (POS[a] == 1) ? 1 : 0; ng = (NEG[a] == 1) ? 1 : 0; sc = (a in E2E) ? E2E[a] : "-"
      lvl = (sc != "-") ? "e2e" : (un ? "unit" : "none")
      print a "|" $2 "|" un "|" ng "|" sc "|" lvl }'
}

stats() {  # всего unit_% e2e_% any_% unit e2e any none
  table_tsv | awk -F'|' '{ t++; if ($3) u++; if ($5 != "-") e++; if ($3 || $5 != "-") a++ }
    END { printf "%d %d %d %d %d %d %d %d\n", t, (t ? 100 * u / t : 0), (t ? 100 * e / t : 0), (t ? 100 * a / t : 0), u, e, a, t - a }'
}

min_unit() { awk -F= '$1 == "unit" && $2 ~ /^[0-9]+$/ { print $2; exit }' "${MIN_FILE}" 2>/dev/null || true; }

summary() {
  local t up ep ap u e a none
  read -r t up ep ap u e a none < <(stats)
  echo "Покрытие правил: всего ${t}; unit-тест ${u} (${up}%), e2e-сценарий ${e} (${ep}%), хоть чем-то ${a} (${ap}%), не проверено ${none}; порог unit ≥ $(min_unit)%"
  table_tsv | awk -F'|' '$2 == "critical" { c++; if ($3) t++ } END { printf "Critical (могут разбудить): %d, с позитивным unit-тестом %d — инвариант: все\n", c, t }'
}

# Critical без позитивного unit-теста — ошибка, независимо от процента: храповик держит
# общий уровень, а этот инвариант — класс алертов, которые будят человека.
critical_untested() { table_tsv | awk -F'|' '$2 == "critical" && $3 != 1 { print $1 }'; }

prom() {
  local t u e a min
  read -r t _ _ _ u e a _ < <(stats)
  min="$(min_unit)"
  echo '# HELP obs_alert_coverage 1 if the alert is covered at the level (unit test or e2e chaos scenario).'
  echo '# TYPE obs_alert_coverage gauge'
  table_tsv | while IFS='|' read -r a _ un _ sc _; do
    echo "obs_alert_coverage{alert=\"${a}\",level=\"unit\"} ${un}"
    echo "obs_alert_coverage{alert=\"${a}\",level=\"e2e\"} $([[ "${sc}" != "-" ]] && echo 1 || echo 0)"
  done
  echo '# HELP obs_alert_coverage_ratio Share of alerts covered at the level.'
  echo '# TYPE obs_alert_coverage_ratio gauge'
  awk -v t="${t}" -v u="${u}" -v e="${e}" -v a="${a}" 'BEGIN {
    printf "obs_alert_coverage_ratio{level=\"unit\"} %.4f\n", (t ? u / t : 0)
    printf "obs_alert_coverage_ratio{level=\"e2e\"} %.4f\n", (t ? e / t : 0)
    printf "obs_alert_coverage_ratio{level=\"any\"} %.4f\n", (t ? a / t : 0) }'
  echo '# HELP obs_alert_coverage_min_ratio Minimum unit coverage enforced in CI (tests/alert-coverage.min).'
  echo '# TYPE obs_alert_coverage_min_ratio gauge'
  awk -v m="${min:-0}" 'BEGIN { printf "obs_alert_coverage_min_ratio{level=\"unit\"} %.4f\n", m / 100 }'
}

markdown() {
  echo "> $(summary)."
  echo
  echo "| Алерт | Severity | Unit: firing | Unit: молчит/resolved | E2E-сценарий | Уровень |"
  echo "|-------|----------|--------------|-----------------------|--------------|---------|"
  table_tsv | while IFS='|' read -r a sev un ng sc lvl; do
    printf '| `%s` | %s | %s | %s | %s | %s |\n' "${a}" "${sev}" "$([[ "${un}" == 1 ]] && echo ✅ || echo —)" \
      "$([[ "${ng}" == 1 ]] && echo ✅ || echo —)" "$([[ "${sc}" != "-" ]] && echo "\`${sc}\`" || echo —)" "${lvl}"
  done
}

case "${MODE}" in
  --markdown) markdown ;;
  --summary) summary ;;
  --tsv) table_tsv ;;
  --prom) prom ;;
  --check)
    read -r _ up _ _ _ _ _ _ < <(stats)
    min="$(min_unit)"
    [[ -n "${min}" ]] || { echo "нет порога unit=NN в ${MIN_FILE}" >&2; exit 1; }
    summary
    bad="$(critical_untested)"
    if [[ -n "${bad}" ]]; then
      echo "Critical-алерты без позитивного unit-теста (допишите tests/vmalert/*.test.yml):" >&2
      sed 's/^/  /' <<<"${bad}" >&2
      exit 1
    fi
    if (( up < min )); then
      echo "Покрытие unit-тестами ${up}% ниже порога ${min}% (${MIN_FILE}): допишите tests/vmalert/*.test.yml" >&2
      exit 1
    fi
    if (( up > min )); then
      echo "Храповик: покрытие ${up}% выше порога ${min}% — поднимите unit=${up} в ${MIN_FILE}, чтобы оно не откатилось незаметно."
    fi
    ;;
  --write-textfile)
    # shellcheck source=scripts/lib/common.sh
    source "${ROOT}/scripts/lib/common.sh"
    write_textfile_metrics obs_alert_coverage "$(prom)"
    log "$(summary)"
    ;;
  --graveyard)
    # shellcheck source=scripts/lib/common.sh
    source "${ROOT}/scripts/lib/common.sh"
    load_env
    days="${2:-30}"
    [[ "${days}" =~ ^[0-9]+$ ]] || die "число дней: целое"
    fired="$(vm_query "count by (alertname) (max_over_time(ALERTS{alertstate=\"firing\"}[${days}d]))" \
      | jq -r '.data.result[]?.metric.alertname' 2>/dev/null || true)"
    log "Кладбище алертов: не срабатывали ${days} дней И не покрыты ни unit-тестом, ни e2e-сценарием"
    table_tsv | awk -F'|' -v fired="${fired}" '
      BEGIN { n = split(fired, L, "\n"); for (i = 1; i <= n; i++) F[L[i]] = 1 }
      $1 == "Watchdog" || $1 == "LogsWatchdog" { next }
      { total++ }
      !($1 in F) && $6 == "none" { c++; printf "    %-36s %-9s — кандидат: удалить, переписать или покрыть тестом\n", $1, $2 }
      END { printf "\n    Итого кандидатов: %d из %d (тихие, но проверенные тестами алерты сюда не попадают)\n", c + 0, total }'
    ;;
  *) echo "использование: $0 [--markdown|--summary|--tsv|--check|--prom|--write-textfile|--graveyard [ДНЕЙ]]" >&2; exit 2 ;;
esac
