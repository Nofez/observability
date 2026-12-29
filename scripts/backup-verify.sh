#!/usr/bin/env bash
# =============================================================================
# scripts/backup-verify.sh — проверка бэкапа "восстановлением", а не на глаз. [VM]
#   ./scripts/backup-verify.sh [<timestamp> | latest]      (make backup-verify)
#
# Проверки (ничего не меняет в работающем стенде):
#   1. SHA256SUMS: целостность всех файлов бэкапа;
#   2. VictoriaMetrics: маркер завершённого vmbackup (backup_complete.ignore);
#   3. PostgreSQL: тестовое восстановление дампа во ВРЕМЕННЫЙ контейнер postgres
#      (--network none, данные в tmpfs) и SELECT count(*) FROM items;
#   4. архивы Grafana/Alertmanager/конфигурации читаются (tar -t), grafana.db на месте.
# Итог пишется в метрики node_exporter (obs_backup_verify_*) -> алерт BackupVerifyFailed.
# Запускается также после каждого бэкапа по таймеру (ExecStartPost в obs-backup.service).
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq sha256sum tar

TARGET="${1:-latest}"
RESTORE_CT="${STACK_PREFIX}-backup-verify-pg"
VERIFY_OK=0
CHECKS_FAILED=0

check() { if "$@"; then ok "${CHECK_NAME}"; else fail "${CHECK_NAME}"; CHECKS_FAILED=$((CHECKS_FAILED + 1)); fi; }

finish() {
  local now
  docker rm -f "${RESTORE_CT}" >/dev/null 2>&1 || true
  now="$(date +%s)"
  [[ ${CHECKS_FAILED} -eq 0 && -n "${DIR:-}" ]] && VERIFY_OK=1
  local last_ok
  last_ok="$(awk '/^obs_backup_verify_last_success_timestamp_seconds / { print $2 }' \
    "${TEXTFILE_DIR}/obs_backup_verify.prom" 2>/dev/null || true)"
  [[ ${VERIFY_OK} -eq 1 ]] && last_ok="${now}"
  write_textfile_metrics obs_backup_verify "$(cat <<EOF
# HELP obs_backup_verify_last_status 1 if the last backup verification succeeded, 0 otherwise.
# TYPE obs_backup_verify_last_status gauge
obs_backup_verify_last_status ${VERIFY_OK}
# HELP obs_backup_verify_last_run_timestamp_seconds Unix time of the last verification run.
# TYPE obs_backup_verify_last_run_timestamp_seconds gauge
obs_backup_verify_last_run_timestamp_seconds ${now}
# HELP obs_backup_verify_last_success_timestamp_seconds Unix time of the last successful verification.
# TYPE obs_backup_verify_last_success_timestamp_seconds gauge
obs_backup_verify_last_success_timestamp_seconds ${last_ok:-0}
EOF
)"
}
trap finish EXIT

if [[ "${TARGET}" == "latest" ]]; then
  DIR="$(find "${BACKUP_ROOT}" -mindepth 1 -maxdepth 1 -type d -name '20*T*Z' | sort | tail -n 1)"
  [[ -n "${DIR}" ]] || die "в ${BACKUP_ROOT} нет бэкапов (make backup)"
else
  [[ "${TARGET}" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || die "timestamp вида 20261219T033000Z или latest"
  DIR="${BACKUP_ROOT}/${TARGET}"
fi
[[ -d "${DIR}" ]] || die "нет каталога ${DIR}"
log "Проверка бэкапа ${DIR}"

# --- 1. Целостность -----------------------------------------------------------
CHECK_NAME="SHA256SUMS: все файлы совпадают"
check bash -c "cd '${DIR}' && sha256sum --quiet -c SHA256SUMS"

# --- 2. VictoriaMetrics -------------------------------------------------------
CHECK_NAME="VictoriaMetrics: vmbackup завершён (backup_complete.ignore)"
check test -f "${DIR}/victoriametrics/backup_complete.ignore"

# --- 3. PostgreSQL: восстановление во временный контейнер -------------------------
# первое совпадение и exit в awk — без "| head": под pipefail ранний выход потребителя даёт SIGPIPE
PG_IMAGE="$(awk '$1 == "image:" && index($2, "postgres:") == 1 { print $2; exit }' "${STACK_DIR}/docker-compose.yml")"
[[ -n "${PG_IMAGE}" ]] || die "не найден образ postgres в docker-compose.yml"
pg_restore_test() {
  local rows
  docker rm -f "${RESTORE_CT}" >/dev/null 2>&1 || true
  docker run -d --name "${RESTORE_CT}" --network none \
    --tmpfs /var/lib/postgresql/data:rw,size=1g \
    -e POSTGRES_HOST_AUTH_METHOD=trust -e POSTGRES_DB=demo \
    -v "${DIR}/postgres-demo.dump:/restore/demo.dump:ro" \
    "${PG_IMAGE}" >/dev/null
  for _ in $(seq 1 30); do
    docker exec "${RESTORE_CT}" pg_isready -U postgres -d demo -h 127.0.0.1 >/dev/null 2>&1 && break
    sleep 2
  done
  docker exec "${RESTORE_CT}" pg_isready -U postgres -d demo -h 127.0.0.1 >/dev/null 2>&1 || return 1
  docker exec "${RESTORE_CT}" pg_restore -U postgres -d demo --no-owner --no-privileges \
    --exit-on-error /restore/demo.dump || return 1
  rows="$(docker exec "${RESTORE_CT}" psql -U postgres -d demo -tAc 'SELECT count(*) FROM items')" || return 1
  log "  восстановлено строк в items: ${rows}"
  [[ "${rows}" =~ ^[0-9]+$ && "${rows}" -gt 0 ]]
}
CHECK_NAME="PostgreSQL: дамп восстанавливается (временный ${PG_IMAGE}, --network none)"
check pg_restore_test

# --- 4. Архивы ----------------------------------------------------------------
CHECK_NAME="Grafana: архив читается и содержит grafana.db"
check bash -c "tar -tzf '${DIR}/grafana_data.tar.gz' | grep -qx './grafana.db'"
CHECK_NAME="Alertmanager: архив читается"
check bash -c "tar -tzf '${DIR}/alertmanager_data.tar.gz' >/dev/null"
CHECK_NAME="Конфигурация: архив читается и содержит docker-compose.yml"
check bash -c "tar -tzf '${DIR}/config.tar.gz' | grep -qx './docker-compose.yml'"
# runbooks: без них ссылки runbook_url после восстановления без git отдавали бы 404
check bash -c "tar -tzf '${DIR}/config.tar.gz' | grep -qx './docs/runbooks/README.md'"

echo
if [[ ${CHECKS_FAILED} -eq 0 ]]; then
  log "Бэкап $(basename "${DIR}") пригоден для восстановления"
else
  fail "Бэкап $(basename "${DIR}"): проверок с ошибкой — ${CHECKS_FAILED}"
  exit 1
fi
