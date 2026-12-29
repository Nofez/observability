#!/usr/bin/env bash
# =============================================================================
# scripts/grafana-rbac.sh — пример ролей и прав в Grafana OSS через HTTP API
# (RBAC-provisioning файлами доступен только в Grafana Enterprise).
#
# Где выполняется: [VM], каталог стенда (make grafana-rbac). Идемпотентен.
# Создаёт:
#   * команды SRE и Developers;
#   * пользователей sre (роль Editor) и dev (роль Viewer) со случайными паролями
#     (печатаются ОДИН раз — сохраните их; при повторном запуске пароли не меняются);
#   * права на папки: SRE — Admin на все папки; Developers — Edit на
#     "Applications" и View на остальные; базовые роли Viewer/Editor — View/Edit.
# Пароль администратора берётся из .generated/secrets/grafana_admin_password,
# в аргументы процессов не попадает (curl --netrc-file из process substitution).
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd curl jq

GRAFANA_URL="https://grafana.${LAB_DOMAIN}"
CA_FILE="${STACK_DIR}/.generated/tls/ca.crt"
ADMIN_USER="${GRAFANA_ADMIN_USER:-admin}"
ADMIN_PASS="$(cat "${STACK_DIR}/.generated/secrets/grafana_admin_password")"

gapi() {
  # gapi METHOD PATH [JSON_BODY]
  local method="$1" path="$2" body="${3:-}"
  local args=(-sS --max-time 20 --cacert "${CA_FILE}" --resolve "grafana.${LAB_DOMAIN}:443:${VM_IP}"
              -H 'Content-Type: application/json' -X "${method}" -w '\n%{http_code}')
  [[ -n "${body}" ]] && args+=(-d "${body}")
  curl "${args[@]}" --netrc-file <(printf 'machine grafana.%s login %s password %s\n' "${LAB_DOMAIN}" "${ADMIN_USER}" "${ADMIN_PASS}") \
    "${GRAFANA_URL}${path}"
}

# Возвращает тело ответа; ошибкой считается HTTP >= 400, кроме перечисленных "допустимых" кодов.
call() {
  local allowed="$1"
  shift
  local out code
  out="$(gapi "$@")"
  code="${out##*$'\n'}"
  out="${out%$'\n'*}"
  if [[ "${code}" -ge 400 && " ${allowed} " != *" ${code} "* ]]; then
    die "Grafana API $1 $2 -> HTTP ${code}: ${out}"
  fi
  printf '%s' "${out}"
}

team_id() {
  call "" GET "/api/teams/search?name=$1" | jq -r --arg n "$1" '.teams[] | select(.name == $n) | .id'
}

ensure_team() {
  local name="$1" id
  id="$(team_id "${name}")"
  if [[ -z "${id}" ]]; then
    call "" POST /api/teams "{\"name\":\"${name}\"}" >/dev/null
    id="$(team_id "${name}")"
    log "Создана команда ${name} (id=${id})" >&2
  fi
  printf '%s' "${id}"
}

user_id() {
  call "404" GET "/api/users/lookup?loginOrEmail=$1" | jq -r '.id // empty' 2>/dev/null || true
}

ensure_user() {
  local login="$1" role="$2" id pass
  id="$(user_id "${login}")"
  if [[ -z "${id}" ]]; then
    # обрезка подстрокой, а не "| head -c": под pipefail ранний выход head даёт SIGPIPE у tr
    pass="$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9')"
    pass="${pass:0:20}"
    id="$(call "" POST /api/admin/users \
      "{\"name\":\"${login}\",\"login\":\"${login}\",\"email\":\"${login}@${LAB_DOMAIN}\",\"password\":\"${pass}\",\"OrgId\":1}" \
      | jq -r '.id')"
    printf '  %sНовый пользователь%s %s / пароль: %s (роль %s)\n' "${C_YLW}" "${C_RST}" "${login}" "${pass}" "${role}" >&2
  fi
  call "" PATCH "/api/org/users/${id}" "{\"role\":\"${role}\"}" >/dev/null
  printf '%s' "${id}"
}

log "Grafana RBAC: ${GRAFANA_URL}"
sre_team="$(ensure_team SRE)"
dev_team="$(ensure_team Developers)"
sre_user="$(ensure_user sre Editor)"
dev_user="$(ensure_user dev Viewer)"

call "400 409" POST "/api/teams/${sre_team}/members" "{\"userId\":${sre_user}}" >/dev/null
call "400 409" POST "/api/teams/${dev_team}/members" "{\"userId\":${dev_user}}" >/dev/null
ok "Пользователи добавлены в команды (sre -> SRE, dev -> Developers)"

# Права на папки (permission: 1=View, 2=Edit, 4=Admin).
while IFS=$'\t' read -r uid title; do
  [[ -z "${uid}" ]] && continue
  dev_perm=1
  [[ "${title}" == "Applications" ]] && dev_perm=2
  body="$(jq -nc --argjson sre "${sre_team}" --argjson dev "${dev_team}" --argjson dp "${dev_perm}" \
    '{items: [{role: "Viewer", permission: 1}, {role: "Editor", permission: 2},
              {teamId: $sre, permission: 4}, {teamId: $dev, permission: $dp}]}')"
  call "" POST "/api/folders/${uid}/permissions" "${body}" >/dev/null
  ok "Папка '${title}': SRE=Admin, Developers=$([[ ${dev_perm} -eq 2 ]] && echo Edit || echo View)"
done < <(call "" GET /api/folders | jq -r '.[] | [.uid, .title] | @tsv')

log "Готово. Проверка: войдите как dev — папка Applications доступна на редактирование новых дашбордов."
