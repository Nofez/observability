#!/usr/bin/env bash
# =============================================================================
# scripts/annotate.sh — аннотация "deploy" в Grafana (вертикальная метка на всех
# дашбордах с аннотацией Deployments: Overview, Demo App RED, Demo App SLO). [VM]
#   ./scripts/annotate.sh "текст" [тег...]
# Вызывается из `make up` (текст: версия demo-app, git-ревизия хоста, автор).
# Grafana может ещё стартовать после `docker compose up`: до 90 с ожидания, затем
# предупреждение БЕЗ ошибки — аннотация не должна ломать выкладку.
# Пароль admin не попадает в аргументы процесса: curl читает его из stdin (-K -).
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq

TEXT="${1:-deploy} | demo-app ${DEMO_APP_VERSION:-?}"
shift || true
TAGS=(deploy obs-lab "$@")
SECRET="${STACK_DIR}/.generated/secrets/grafana_admin_password"
[[ -r "${SECRET}" ]] || { warn "нет ${SECRET} — аннотация пропущена"; exit 0; }

body="$(jq -cn --arg text "${TEXT}" --args '{text: $text, tags: $ARGS.positional}' "${TAGS[@]}")"

grafana_ready() { incurl -o /dev/null http://grafana:3000/api/health >/dev/null 2>&1; }
if ! wait_until 90 5 "Grafana готова принять аннотацию" grafana_ready; then
  warn "Grafana недоступна — аннотация \"${TEXT}\" не записана"
  exit 0
fi

if printf 'user = "%s:%s"\n' "${GRAFANA_ADMIN_USER:-admin}" "$(cat "${SECRET}")" \
  | incurl -K - -X POST -H 'Content-Type: application/json' -d "${body}" \
    http://grafana:3000/api/annotations >/dev/null; then
  log "Аннотация Grafana записана: ${TEXT} [${TAGS[*]}]"
else
  warn "Grafana отклонила аннотацию (проверьте пароль admin: make grafana-reset-admin)"
fi
exit 0
