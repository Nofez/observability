#!/usr/bin/env bash
# =============================================================================
# scripts/silence.sh — управление silence в Alertmanager через amtool. [VM]
#
#   add <alertname> [длительность=2h] [комментарий]   заглушить один алерт
#   list                                             активные silence
#   expire <id> [<id>...]                            снять silence по ID
#   maintenance-on [длительность=1h] [комментарий]   режим обслуживания: тишина для
#                                                    всех алертов, кроме heartbeat
#   maintenance-off                                  снять все silence обслуживания
#
# amtool выполняется внутри контейнера alertmanager (порт 9093 наружу не открыт).
# Silence режима обслуживания помечается комментарием с префиксом "[maintenance]".
# Через make: make silence ALERT=HostHighCpuUsage DURATION=30m
#             make maintenance-on DURATION=2h; make maintenance-off
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq

AUTHOR="${SILENCE_AUTHOR:-${USER:-ops}}@$(hostname -s)"
MAINT_PREFIX="[maintenance]"

usage() { sed -n '2,16p' "$0"; exit 1; }

amtool() {
  dc exec -T alertmanager amtool --alertmanager.url=http://127.0.0.1:9093 "$@"
}

valid_duration() {
  [[ "$1" =~ ^[0-9]+(m|h|d)$ ]] || die "длительность в формате 30m, 2h или 1d (получено: $1)"
}

cmd_add() {
  local alert="${1:-}" duration="${2:-2h}" comment="${3:-silenced via scripts/silence.sh}" id
  [[ -n "${alert}" ]] || die "укажите имя алерта: silence.sh add <alertname> [длительность] [комментарий]"
  [[ "${alert}" =~ ^[A-Za-z0-9_]+$ ]] || die "имя алерта может содержать только буквы, цифры и _"
  valid_duration "${duration}"
  id="$(amtool silence add "alertname=${alert}" --duration="${duration}" \
    --author="${AUTHOR}" --comment="${comment}")"
  log "Silence ${id}: alertname=${alert} на ${duration} (автор ${AUTHOR})"
}

cmd_list() {
  amtool silence query --expired=false -o extended
}

cmd_expire() {
  [[ $# -ge 1 ]] || die "укажите ID: silence.sh expire <id> [<id>...]"
  amtool silence expire "$@"
  log "Сняты silence: $*"
}

cmd_maintenance_on() {
  local duration="${1:-1h}" comment="${2:-плановые работы}" id
  valid_duration "${duration}"
  # heartbeat-алерты не глушим: по ним внешний dead man's switch видит, что цепочка жива.
  id="$(amtool silence add 'alertname!~"Watchdog|LogsWatchdog"' --duration="${duration}" \
    --author="${AUTHOR}" --comment="${MAINT_PREFIX} ${comment}")"
  log "Режим обслуживания включён на ${duration}: silence ${id} (все алерты, кроме Watchdog/LogsWatchdog)"
  log "Выключить досрочно: make maintenance-off"
}

maintenance_ids() {
  amtool silence query --expired=false -o json \
    | jq -r --arg p "${MAINT_PREFIX}" '.[] | select(.comment | startswith($p)) | .id'
}

cmd_maintenance_off() {
  local ids
  ids="$(maintenance_ids)"
  if [[ -z "${ids}" ]]; then
    log "Активных silence режима обслуживания нет"
    return 0
  fi
  # shellcheck disable=SC2086  # список ID — по одному слову
  amtool silence expire ${ids}
  log "Режим обслуживания выключен, сняты: $(tr '\n' ' ' <<<"${ids}")"
}

[[ $# -ge 1 ]] || usage
action="$1"
shift
case "${action}" in
  add) cmd_add "$@" ;;
  list) cmd_list ;;
  expire) cmd_expire "$@" ;;
  maintenance-on) cmd_maintenance_on "$@" ;;
  maintenance-off) cmd_maintenance_off ;;
  *) usage ;;
esac
