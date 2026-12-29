# shellcheck shell=bash
# =============================================================================
# scripts/lib/common.sh — общие функции для backup/restore/verify/chaos-test
# и grafana-rbac. Подключается через `source`, выполняется на [VM] в каталоге
# стенда (по умолчанию — корень репозитория, где лежат .env и docker-compose.yml).
# =============================================================================
set -Eeuo pipefail

STACK_DIR="${STACK_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"

if [[ -t 1 ]]; then
  C_RED=$'\033[1;31m'; C_GRN=$'\033[1;32m'; C_YLW=$'\033[1;33m'; C_BLU=$'\033[1;34m'; C_RST=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YLW=""; C_BLU=""; C_RST=""
fi

log()  { printf '%s[%s]%s %s\n' "${C_BLU}" "$(date +%H:%M:%S)" "${C_RST}" "$*"; }
ok()   { printf '  %sPASS%s %s\n' "${C_GRN}" "${C_RST}" "$*"; }
warn() { printf '  %sWARN%s %s\n' "${C_YLW}" "${C_RST}" "$*" >&2; }
fail() { printf '  %sFAIL%s %s\n' "${C_RED}" "${C_RST}" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "${C_RED}" "${C_RST}" "$*" >&2; exit 1; }

require_cmd() {
  local c
  for c in "$@"; do
    command -v "${c}" >/dev/null 2>&1 || die "не найдена команда '${c}' (её ставит vm-bootstrap.sh)"
  done
}

load_env() {
  cd "${STACK_DIR}"
  [[ -f .env ]] || die ".env не найден в ${STACK_DIR}: выполните на хосте make apply (Terraform передаст .env)"
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
  : "${STACK_PREFIX:?}" "${LAB_DOMAIN:?}" "${BACKUP_ROOT:?}"
}

# docker compose в каталоге стенда (COMPOSE_FILE/COMPOSE_PROFILES берутся из .env).
dc() { docker compose --project-directory "${STACK_DIR}" "$@"; }

# Состояние сервиса Compose: JSON всех контейнеров (поддерживает и массив, и NDJSON).
services_json() { dc ps --all --format json "$@" 2>/dev/null | jq -s 'flatten'; }
service_health() { services_json "$1" | jq -r '.[0].Health // ""'; }
service_is_healthy() { [[ "$(service_health "$1")" == "healthy" ]]; }

# curl из одноразового контейнера во внутренних сетях стенда (порты не публикуются).
incurl() { dc run --rm --no-deps -T toolbox -fsS --max-time 20 "$@"; }

# Мгновенный запрос к VictoriaMetrics: vm_query 'expr' -> JSON
vm_query() { incurl -G "http://victoriametrics:8428/api/v1/query" --data-urlencode "query=$1"; }

# Скаляр из VictoriaMetrics (первое значение или пусто).
vm_scalar() { vm_query "$1" | jq -r '.data.result[0].value[1] // empty'; }

# Запись сэмпла в VictoriaMetrics (Prometheus text format через import API).
vm_import() { printf '%s\n' "$1" | incurl -X POST --data-binary @- "http://victoriametrics:8428/api/v1/import/prometheus"; }

# Ожидание условия: wait_until <таймаут_с> <интервал_с> <описание> <команда...>
wait_until() {
  local timeout="$1" interval="$2" what="$3" deadline
  shift 3
  deadline=$(( $(date +%s) + timeout ))
  until "$@"; do
    if (( $(date +%s) >= deadline )); then
      fail "таймаут ${timeout}s: ${what}"
      return 1
    fi
    sleep "${interval}"
  done
  ok "${what}"
}

# Метрики для node_exporter textfile collector (атомарная запись).
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile_collector}"
write_textfile_metrics() {
  local name="$1" content="$2" tmp
  [[ -d "${TEXTFILE_DIR}" && -w "${TEXTFILE_DIR}" ]] || { warn "нет доступа к ${TEXTFILE_DIR}, метрики ${name} не записаны"; return 0; }
  tmp="$(mktemp "${TEXTFILE_DIR}/.${name}.XXXXXX")"
  printf '%s\n' "${content}" >"${tmp}"
  chmod 0644 "${tmp}"
  mv -f "${tmp}" "${TEXTFILE_DIR}/${name}.prom"
}
