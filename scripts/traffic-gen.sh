#!/bin/sh
# =============================================================================
# scripts/traffic-gen.sh — фоновый генератор трафика для demo-app (POSIX sh + curl).
#
# В стеке: сервис traffic-gen (curlimages/curl), BASE_URL=http://demo-app:8000.
# Вручную с хоста через nginx/TLS (пример, выполняется на [HOST]):
#   BASE_URL=https://app.lab.local TRAFFIC_RPS=2 DURATION_S=60 \
#   CURL_EXTRA_OPTS="--cacert .generated/ca/ca.crt" ./scripts/traffic-gen.sh
#
# Профиль нагрузки (вероятности): 55% список items, 15% создание item,
# 10% чтение item по id, 8% медленные ответы, 4% CPU, 3% ошибки 5xx (50%),
# 2% несуществующий путь (404), 3% /health.
# Каждый запрос получает X-Request-ID вида tg-<unix_ts>-<n> — по нему удобно
# искать логи в VictoriaLogs (request_id:="tg-<unix_ts>-<n>").
# =============================================================================
set -eu

BASE_URL="${BASE_URL:-http://demo-app:8000}"
TRAFFIC_RPS="${TRAFFIC_RPS:-5}"
DURATION_S="${DURATION_S:-0}"
CURL_EXTRA_OPTS="${CURL_EXTRA_OPTS:-}"

case "${TRAFFIC_RPS}" in
  '' | *[!0-9]*) echo "TRAFFIC_RPS должен быть целым числом" >&2; exit 1 ;;
esac
case "${DURATION_S}" in
  '' | *[!0-9]*) echo "DURATION_S должен быть целым числом" >&2; exit 1 ;;
esac
[ "${TRAFFIC_RPS}" -ge 1 ] || TRAFFIC_RPS=1

interval_ms=$((1000 / TRAFFIC_RPS))
sleep_s=$(awk -v ms="${interval_ms}" 'BEGIN { printf "%.3f", ms / 1000 }')
started=$(date +%s)
n=0

log() {
  printf '{"ts":"%s","level":"info","logger":"traffic-gen","msg":"%s"}\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1"
}

rand100() {
  od -An -N2 -tu2 /dev/urandom | awk '{ print $1 % 100 }'
}

send() {
  # $1 = method, $2 = path, $3 = request id, $4 = json body (опционально)
  if [ "$1" = "POST" ]; then
    # shellcheck disable=SC2086
    curl -sS -o /dev/null -m 10 ${CURL_EXTRA_OPTS} \
      -H "X-Request-ID: $3" -H 'Content-Type: application/json' \
      -X POST -d "$4" "${BASE_URL}$2" || true
  else
    # shellcheck disable=SC2086
    curl -sS -o /dev/null -m 10 ${CURL_EXTRA_OPTS} \
      -H "X-Request-ID: $3" "${BASE_URL}$2" || true
  fi
}

log "start base_url=${BASE_URL} rps=${TRAFFIC_RPS} duration_s=${DURATION_S}"
while :; do
  n=$((n + 1))
  rid="tg-$(date +%s)-${n}"
  r=$(rand100)
  if [ "${r}" -lt 55 ]; then
    send GET "/api/items?limit=20" "${rid}"
  elif [ "${r}" -lt 70 ]; then
    send POST "/api/items" "${rid}" "{\"name\":\"tg-item-${n}\"}"
  elif [ "${r}" -lt 80 ]; then
    send GET "/api/items/$(( (r % 50) + 1 ))" "${rid}"
  elif [ "${r}" -lt 88 ]; then
    send GET "/api/slow?ms=$(( (r % 8) * 100 + 100 ))" "${rid}"
  elif [ "${r}" -lt 92 ]; then
    send GET "/api/cpu?ms=50" "${rid}"
  elif [ "${r}" -lt 95 ]; then
    send GET "/api/error?code=500&probability=0.5" "${rid}"
  elif [ "${r}" -lt 97 ]; then
    send GET "/api/does-not-exist" "${rid}"
  else
    send GET "/health" "${rid}"
  fi

  if [ $((n % 500)) -eq 0 ]; then
    log "sent=${n}"
  fi
  if [ "${DURATION_S}" -gt 0 ] && [ $(( $(date +%s) - started )) -ge "${DURATION_S}" ]; then
    log "done sent=${n}"
    exit 0
  fi
  sleep "${sleep_s}"
done
