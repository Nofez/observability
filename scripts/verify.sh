#!/usr/bin/env bash
# =============================================================================
# scripts/verify.sh — проверка работоспособности стенда. [VM]  (make verify)
#   1. контейнеры: running / healthy;
#   2. внутренние health-эндпоинты всех компонентов (из сети стенда);
#   3. scrape targets: все up == 1, все ожидаемые job присутствуют;
#   4. vmalert и vmalert-logs: правила загружены и без ошибок; heartbeat-алерты
#      Watchdog и LogsWatchdog дошли до Alertmanager;
#   5. VictoriaLogs: логи поступают (в т.ч. demo-app и journald);
#   6. трейсы: VictoriaTraces знает сервис demo-app, в логах есть trace_id;
#   7. edge: HTTPS через nginx с проверкой цепочки до локального CA, runbooks;
#   8. Grafana: health источников данных;
#   9. допущения, которые проверяются только запуском (README 13, docs/first-run.md):
#      нужные алертам метрики существуют под ожидаемыми именами — иначе правило
#      синтаксически верно, но никогда не сработает. Здесь WARN, не FAIL.
# Код возврата 0 — всё PASS, иначе 1.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq curl

PASS=0
FAILS=0
pass() { ok "$*"; PASS=$((PASS + 1)); }
bad()  { fail "$*"; FAILS=$((FAILS + 1)); }

EDGE_IP="${EDGE_BIND_IP}"
[[ "${EDGE_IP}" == "0.0.0.0" ]] && EDGE_IP="${VM_IP}"

# ----------------------------------------------------------------------------
log "1/9 Контейнеры"
expected=(victoriametrics vmagent vmalert vmalert-logs alertmanager victorialogs victoriatraces
          docker-socket-proxy alloy grafana node-exporter cadvisor blackbox-exporter postgres-exporter
          postgres demo-app traffic-gen nginx)
[[ ",${COMPOSE_PROFILES:-}," == *",offline,"* ]] && expected+=(mailpit)
[[ ",${COMPOSE_PROFILES:-}," == *",backup-s3,"* ]] && expected+=(minio)
state_json="$(services_json)"
for svc in "${expected[@]}"; do
  st="$(jq -r --arg s "${svc}" '[.[] | select(.Service == $s)][0] | "\(.State // "absent")|\(.Health // "")"' <<<"${state_json}")"
  state="${st%%|*}"
  health="${st#*|}"
  if [[ "${state}" == "running" && ( -z "${health}" || "${health}" == "healthy" ) ]]; then
    pass "${svc}: ${state}${health:+ (${health})}"
  else
    bad "${svc}: state=${state} health=${health:-n/a}"
  fi
done

# ----------------------------------------------------------------------------
log "2/9 Health-эндпоинты (изнутри Docker-сетей, один контейнер toolbox)"
health_urls="http://victoriametrics:8428/health http://vmagent:8429/health http://vmalert:8880/health
http://vmalert-logs:8880/health http://alertmanager:9093/-/healthy http://victorialogs:9428/health
http://victoriatraces:10428/health http://grafana:3000/api/health http://alloy:12345/-/ready
http://blackbox-exporter:9115/-/healthy http://cadvisor:8080/healthz http://demo-app:8000/health
http://postgres-exporter:9187/metrics http://host.docker.internal:9100/metrics"
while read -r result url; do
  [[ -z "${url:-}" ]] && continue
  if [[ "${result}" == "200" ]]; then pass "${url}"; else bad "${url} -> HTTP ${result}"; fi
done < <(dc run --rm --no-deps -T --entrypoint /bin/sh toolbox -c \
  "for u in ${health_urls//$'\n'/ }; do printf '%s %s\n' \"\$(curl -s -o /dev/null -m 5 -w '%{http_code}' \"\$u\")\" \"\$u\"; done")

# ----------------------------------------------------------------------------
log "3/9 Scrape targets"
down="$(vm_query 'up == 0' | jq -r '.data.result[] | "\(.metric.job) \(.metric.instance)"')"
total="$(vm_scalar 'count(up)')"
if [[ -z "${down}" && -n "${total}" ]]; then
  pass "все ${total} целей up == 1"
else
  while read -r line; do [[ -n "${line}" ]] && bad "target down: ${line}"; done <<<"${down}"
  [[ -z "${total}" ]] && bad "нет данных up в VictoriaMetrics"
fi
jobs_present="$(vm_query 'count by (job) (up)' | jq -r '.data.result[].metric.job' | sort)"
for job in vmagent victoriametrics vmalert vmalert-logs alertmanager victorialogs victoriatraces grafana alloy \
           blackbox-exporter node cadvisor postgres demo-app blackbox-http blackbox-http-auth \
           blackbox-http-external blackbox-tcp blackbox-icmp blackbox-dns vmagent-watchdog; do
  if grep -qx "${job}" <<<"${jobs_present}"; then pass "job ${job} собирается"; else bad "job ${job} отсутствует"; fi
done

# ----------------------------------------------------------------------------
log "4/9 vmalert, vmalert-logs и Alertmanager"
check_rules() {
  local name="$1" url="$2" rules_json rules_total rules_err
  rules_json="$(incurl "${url}/api/v1/rules" 2>/dev/null || echo '{"data":{"groups":[]}}')"
  rules_total="$(jq '[.data.groups[].rules[]] | length' <<<"${rules_json}")"
  rules_err="$(jq -r '.data.groups[].rules[] | select((.lastError // "") != "") | "\(.name): \(.lastError)"' <<<"${rules_json}")"
  if [[ "${rules_total}" -gt 0 && -z "${rules_err}" ]]; then
    pass "${name}: загружено правил ${rules_total}, ошибок нет"
  else
    bad "${name}: правил ${rules_total}; ошибки: ${rules_err:-нет}"
  fi
}
check_rules vmalert http://vmalert:8880
check_rules vmalert-logs http://vmalert-logs:8880
for hb in Watchdog LogsWatchdog; do
  n="$(incurl -G http://alertmanager:9093/api/v2/alerts --data-urlencode "filter=alertname=\"${hb}\"" 2>/dev/null | jq 'length' || echo 0)"
  if [[ "${n}" -ge 1 ]]; then
    pass "heartbeat ${hb} активен в Alertmanager"
  else
    bad "${hb} не найден в Alertmanager (цепочка правил -> Alertmanager разорвана)"
  fi
done
# Внешний dead man's switch (ADR-0012) — opt-in: без него смерть всей VM некому заметить.
if [[ -s "${STACK_DIR}/.generated/secrets/deadman_url" ]]; then
  if systemctl is-active --quiet obs-deadman.timer 2>/dev/null; then
    dm_ok="$(awk '$1 == "obs_deadman_ping_ok" { print $2 }' "${TEXTFILE_DIR}/obs_deadman.prom" 2>/dev/null || true)"
    if [[ "${dm_ok}" == 1 ]]; then pass "dead man's switch: таймер активен, внешний сервис принимает пинги"
    else bad "dead man's switch: таймер активен, но пинги не доходят (make deadman-check; runbook DeadManSwitchPingFailing)"; fi
  else
    bad "dead man's switch: deadman_url задан, но таймер не запущен — make deadman-install"
  fi
else
  warn "внешний dead man's switch выключен (deadman_url пуст): смерть VM целиком некому заметить — README 10.2, ADR-0012"
fi
receivers="$(incurl http://alertmanager:9093/api/v2/receivers 2>/dev/null | jq -r '[.[].name] | join(",")' || echo '?')"
pass "Alertmanager receivers: ${receivers} (конфиг ${ALERTMANAGER_CONFIG})"
# Тихие часы считаются в зоне TZ контейнера; без файла зоны Go молча берёт UTC.
if dc exec -T alertmanager sh -c 'test -f "/usr/share/zoneinfo/${TZ:-UTC}"' >/dev/null 2>&1; then
  pass "Alertmanager: зона ${TZ:-UTC} найдена — тихие часы считаются по местному времени"
else
  bad "Alertmanager: нет /usr/share/zoneinfo/${TZ:-UTC} в контейнере — тихие часы уедут в UTC (Troubleshooting 9.20)"
fi

# ----------------------------------------------------------------------------
log "5/9 VictoriaLogs"
logs_count() {
  incurl -G http://victorialogs:9428/select/logsql/query --data-urlencode "query=$1 | stats count() as rows" 2>/dev/null \
    | jq -rs '.[0].rows // "0"' || echo 0
}
all_rows="$(logs_count '_time:5m')"
app_rows="$(logs_count '_time:5m {service="demo-app"}')"
journal_rows="$(logs_count '_time:30m {job="systemd-journal"}')"
if [[ "${all_rows}" -gt 0 ]]; then pass "логов за 5 минут: ${all_rows}"; else bad "VictoriaLogs: нет логов за 5 минут"; fi
if [[ "${app_rows}" -gt 0 ]]; then pass "логи demo-app: ${app_rows}"; else bad "нет логов demo-app за 5 минут"; fi
if [[ "${journal_rows}" -gt 0 ]]; then pass "journald: ${journal_rows} за 30 минут"; else bad "нет логов journald (проверьте /var/log/journal)"; fi

# ----------------------------------------------------------------------------
log "6/9 Трейсы (Alloy OTLP -> VictoriaTraces)"
services="$(incurl http://victoriatraces:10428/select/jaeger/api/services | jq -r '.data[]?' 2>/dev/null || true)"
if grep -qx 'demo-app' <<<"${services}"; then
  pass "VictoriaTraces: сервис demo-app найден"
else
  bad "VictoriaTraces: нет сервиса demo-app (services: ${services:-пусто}) — см. Troubleshooting «Нет трейсов»"
fi
traced_rows="$(logs_count '_time:5m {service="demo-app"} trace_id:*')"
if [[ "${traced_rows}" -gt 0 ]]; then
  pass "логи demo-app с trace_id: ${traced_rows} за 5 минут (корреляция логи <-> трейсы)"
else
  bad "в логах demo-app нет trace_id (OTEL_SDK_DISABLED? образ demo-app пересобран?)"
fi

# ----------------------------------------------------------------------------
log "7/9 Edge (nginx, TLS от локального CA, ${EDGE_IP})"
CA_FILE="${STACK_DIR}/.generated/tls/ca.crt"
check_edge() {
  local host="$1" path="$2" expect="$3" code
  code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' --cacert "${CA_FILE}" \
    --resolve "${host}.${LAB_DOMAIN}:443:${EDGE_IP}" "https://${host}.${LAB_DOMAIN}${path}" 2>/dev/null || echo 000)"
  if [[ "${code}" == "${expect}" ]]; then pass "https://${host}.${LAB_DOMAIN}${path} -> ${code}"
  else bad "https://${host}.${LAB_DOMAIN}${path} -> ${code} (ожидался ${expect}; 000 = TLS/сеть)"; fi
}
check_edge grafana /api/health 200
check_edge grafana /runbooks/README.md 200
check_edge app /health 200
check_edge app /admin/chaos 403
check_edge alerts / 401
check_edge vm /vmui/ 401
check_edge logs /select/vmui/ 401
http_code="$(curl -sS -o /dev/null -m 5 -w '%{http_code}' -H "Host: grafana.${LAB_DOMAIN}" "http://${EDGE_IP}/" 2>/dev/null || echo 000)"
if [[ "${http_code}" == "301" ]]; then pass "HTTP -> HTTPS redirect"; else bad "HTTP redirect: ${http_code}"; fi
days_left="$(vm_scalar 'min(instance:probe_ssl_cert_expiry:days{scope!="external"})')"
[[ -n "${days_left}" ]] && pass "TLS: до истечения сертификата $(printf '%.0f' "${days_left}") дн."

# ----------------------------------------------------------------------------
log "8/9 Grafana datasources"
ADMIN_PASS="$(cat "${STACK_DIR}/.generated/secrets/grafana_admin_password")"
for ds in victoriametrics victorialogs victoriatraces alertmanager; do
  res="$(curl -sS -m 15 --cacert "${CA_FILE}" --resolve "grafana.${LAB_DOMAIN}:443:${EDGE_IP}" \
    --netrc-file <(printf 'machine grafana.%s login %s password %s\n' "${LAB_DOMAIN}" "${GRAFANA_ADMIN_USER:-admin}" "${ADMIN_PASS}") \
    "https://grafana.${LAB_DOMAIN}/api/datasources/uid/${ds}/health" 2>/dev/null || true)"
  [[ -z "${res}" ]] && res='{}'
  st="$(jq -r '.status // .message // "no response"' <<<"${res}" 2>/dev/null || echo "invalid response")"
  if [[ "${st}" == "OK" ]]; then pass "datasource ${ds}: OK"; else warn "datasource ${ds}: ${st}"; fi
done

# ----------------------------------------------------------------------------
log "9/9 Допущения: метрики, от которых зависят правила (WARN — правило молча мертво)"
WARNS=0
assume() {
  # assume 'выражение' 'описание' 'от чего зависит' — выражение должно вернуть хоть один ряд
  local n
  n="$(vm_query "count($1)" 2>/dev/null | jq -r '.data.result[0].value[1] // "0"' 2>/dev/null || echo 0)"
  if [[ "${n}" != "0" && -n "${n}" ]]; then
    pass "$2: рядов ${n}"
  else
    warn "$2: рядов нет — $3"; WARNS=$((WARNS + 1))
  fi
}
assume 'pg_stat_activity_max_tx_duration{job="postgres"}' 'postgres_exporter отдаёт pg_stat_activity_max_tx_duration' \
  'PostgresLongRunningTransaction никогда не сработает (набор метрик экспортера)'
assume 'scrape_series_limit{job="demo-app"}' 'vmagent отдаёт метрики лимитера scrape_series_*' \
  'ScrapeTargetSeriesLimitExceeded/NearLimit не сработают (README 2.8)'
assume 'vmagent_hourly_series_limit_max_series' 'vmagent отдаёт метрики часового лимита рядов' \
  'VMAgentSeriesLimitDropping/NearlyReached не сработают'
assume '{__name__=~"otelcol_exporter_sent_spans_total|otelcol_exporter_send_failed_spans_total", job="alloy"}' \
  'Alloy отдаёт otelcol_exporter_*_spans_total' 'AlloyTracesExportFailing не сработает (имена метрик otelcol)'
assume 'node_filesystem_readonly{job="node"}' 'node_exporter отдаёт node_filesystem_readonly' \
  'HostDiskSpaceLow, HostInodesLow (условие and ... readonly == 0) и HostRootFilesystemReadOnly не сработают'
assume 'node_filesystem_files{job="node"}' 'node_exporter отдаёт node_filesystem_files(_free)' \
  'HostInodesLow не сработает'
assume 'obs_backup_offsite_newest_backup_timestamp_seconds{job="node"}' 'есть отметка проверенной копии бэкапа вне VM' \
  'BackupOffsiteTooOld молчит, RPO при потере VM не контролируется: на хосте make backup-offsite и make backup-offsite-schedule'
assume 'node_timex_sync_status{job="node"}' 'node_exporter отдаёт node_timex_sync_status' \
  'HostClockNotSynchronising не сработает'
if [[ "${ALERTMANAGER_CONFIG}" == "alertmanager.offline.yml" ]]; then
  if incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=subject:Watchdog" 2>/dev/null \
      | jq -e 'has("messages")' >/dev/null 2>&1; then
    pass "Mailpit: API поиска отвечает в ожидаемом формате (messages[])"
  else
    warn "Mailpit: API поиска ответил не так, как ждут chaos-test.sh alert-e2e и замер времени обнаружения"; WARNS=$((WARNS + 1))
  fi
fi
[[ "${WARNS}" -eq 0 ]] || warn "Допущений не подтвердилось: ${WARNS} — запишите в журнал первого запуска (docs/first-run.md)"

echo
if [[ "${FAILS}" -eq 0 ]]; then
  printf '%sИТОГ: %d PASS, 0 FAIL — стенд работоспособен%s\n' "${C_GRN}" "${PASS}" "${C_RST}"
else
  printf '%sИТОГ: %d PASS, %d FAIL — см. README, раздел Troubleshooting%s\n' "${C_RED}" "${PASS}" "${FAILS}" "${C_RST}"
  exit 1
fi
