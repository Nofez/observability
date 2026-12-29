#!/usr/bin/env bash
# =============================================================================
# scripts/backup.sh — резервное копирование стенда. Где выполняется: [VM].
#   make backup                         (вручную, с хоста или на VM)
#   systemctl start obs-backup.service  (по таймеру obs-backup.timer)
#
# Состав бэкапа ${BACKUP_ROOT}/<UTC-timestamp>/:
#   victoriametrics/          vmbackup (снапшот через -snapshot.createURL, консистентно)
#   postgres-demo.dump        pg_dump -Fc базы demo
#   postgres-globals.sql      роли без паролей (справочно; роли создаёт initdb/10-roles.sh)
#   grafana_data.tar.gz       том Grafana (grafana.db: пользователи, UI-изменения) — на паузе
#   alertmanager_data.tar.gz  silences и notification log
#   config.tar.gz             .env, .generated (TLS: ca.crt, lab.crt/key; nginx), configs, compose,
#                             docs (runbooks — их раздаёт nginx по ссылкам runbook_url)
#                             (секреты — только с BACKUP_INCLUDE_SECRETS=true)
#   MANIFEST.txt, SHA256SUMS
# Дополнительно: ротация старше BACKUP_RETENTION_DAYS, метрики для node_exporter
# (obs_backup_*), копия в MinIO (если включён профиль backup-s3).
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq flock sha256sum tar gzip du find

BACKUP_INCLUDE_SECRETS="${BACKUP_INCLUDE_SECRETS:-false}"
LOCK_FILE="${TMPDIR:-/tmp}/obs-backup.lock"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
DEST="${BACKUP_ROOT}/${TS}"
STARTED="$(date +%s)"
STATUS=0
GRAFANA_PAUSED=false

exec 9>"${LOCK_FILE}"
flock -n 9 || die "бэкап уже выполняется (lock ${LOCK_FILE})"

previous_success() {
  awk '/^obs_backup_last_success_timestamp_seconds / { print $2 }' \
    "${TEXTFILE_DIR}/obs_backup.prom" 2>/dev/null || true
}

on_exit() {
  local rc=$?
  if [[ "${GRAFANA_PAUSED}" == "true" ]]; then
    dc unpause grafana >/dev/null 2>&1 || true
  fi
  [[ ${rc} -ne 0 ]] && STATUS=0
  local now duration size last_success
  now="$(date +%s)"
  duration=$(( now - STARTED ))
  size="$(du -sb "${DEST}" 2>/dev/null | awk '{print $1}')"
  last_success="$(previous_success)"
  if [[ ${STATUS} -eq 1 ]]; then
    last_success="${now}"
    log "Бэкап ${TS} завершён успешно за ${duration}s, размер $(du -sh "${DEST}" | awk '{print $1}')"
  else
    fail "Бэкап ${TS} завершился с ошибкой (rc=${rc}); частичные данные: ${DEST}"
  fi
  write_textfile_metrics obs_backup "$(cat <<EOF
# HELP obs_backup_last_run_timestamp_seconds Unix time of the last backup run.
# TYPE obs_backup_last_run_timestamp_seconds gauge
obs_backup_last_run_timestamp_seconds ${now}
# HELP obs_backup_last_status 1 if the last backup succeeded, 0 otherwise.
# TYPE obs_backup_last_status gauge
obs_backup_last_status ${STATUS}
# HELP obs_backup_last_success_timestamp_seconds Unix time of the last successful backup.
# TYPE obs_backup_last_success_timestamp_seconds gauge
obs_backup_last_success_timestamp_seconds ${last_success:-0}
# HELP obs_backup_duration_seconds Duration of the last backup run.
# TYPE obs_backup_duration_seconds gauge
obs_backup_duration_seconds ${duration}
# HELP obs_backup_size_bytes Size of the last backup directory.
# TYPE obs_backup_size_bytes gauge
obs_backup_size_bytes ${size:-0}
EOF
)"
}
trap on_exit EXIT

log "Бэкап ${TS} -> ${DEST}"
mkdir -p "${DEST}"
chmod 0750 "${DEST}"

# --- 1. VictoriaMetrics: vmbackup работает под UID 65534 (как VictoriaMetrics) ---
log "1/6 VictoriaMetrics (vmbackup)"
dc run --rm --no-deps -T voltool \
  "mkdir -p /backups/${TS}/victoriametrics && chown 65534:65534 /backups/${TS}/victoriametrics"
dc run --rm --no-deps -T vmbackup \
  -storageDataPath=/storage \
  -snapshot.createURL=http://victoriametrics:8428/snapshot/create \
  -dst="fs:///backups/${TS}/victoriametrics" \
  -loggerFormat=json

# --- 2. PostgreSQL ---
log "2/6 PostgreSQL (pg_dump -Fc demo)"
dc exec -T postgres pg_dump -U postgres -d demo -Fc >"${DEST}/postgres-demo.dump"
dc exec -T postgres pg_dumpall -U postgres --globals-only --no-role-passwords >"${DEST}/postgres-globals.sql"
[[ -s "${DEST}/postgres-demo.dump" ]] || die "пустой дамп PostgreSQL"

# --- 3. Grafana (пауза контейнера на время tar => консистентный grafana.db) ---
log "3/6 Grafana data volume"
dc pause grafana >/dev/null
GRAFANA_PAUSED=true
dc run --rm --no-deps -T voltool "tar -C /vol/grafana_data -czf /backups/${TS}/grafana_data.tar.gz ."
dc unpause grafana >/dev/null
GRAFANA_PAUSED=false

# --- 4. Alertmanager (silences, nflog) ---
log "4/6 Alertmanager data volume"
dc run --rm --no-deps -T voltool "tar -C /vol/alertmanager_data -czf /backups/${TS}/alertmanager_data.tar.gz ."

# --- 5. Конфигурация, TLS, CA-сертификат ---
log "5/6 Конфигурация и сертификаты"
tar_excludes=()
if [[ "${BACKUP_INCLUDE_SECRETS}" != "true" ]]; then
  tar_excludes+=(--exclude=./.generated/secrets)
fi
tar -C "${STACK_DIR}" -czf "${DEST}/config.tar.gz" "${tar_excludes[@]}" \
  ./.env ./.generated ./configs ./docker-compose.yml ./docker-compose.minio.yml ./docker-compose.debug.yml \
  ./app ./scripts ./systemd ./docker ./docs ./Makefile

# Владелец всего бэкапа — текущий пользователь (часть файлов создана UID 65534/root в контейнерах).
dc run --rm --no-deps -T voltool "chown -R $(id -u):$(id -g) /backups/${TS}"

{
  echo "timestamp=${TS}"
  echo "hostname=$(hostname)"
  echo "stack_prefix=${STACK_PREFIX}"
  echo "lab_domain=${LAB_DOMAIN}"
  echo "include_secrets=${BACKUP_INCLUDE_SECRETS}"
  echo "--- images ---"
  dc images --format json 2>/dev/null | jq -r '.[]? | "\(.Repository):\(.Tag)"' | sort -u || true
} >"${DEST}/MANIFEST.txt"
(cd "${DEST}" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS)

# --- 6. Ротация и S3 ---
log "6/6 Ротация (старше ${BACKUP_RETENTION_DAYS} дн.)"
find "${BACKUP_ROOT}" -mindepth 1 -maxdepth 1 -type d -name '20*T*Z' \
  -mtime +"${BACKUP_RETENTION_DAYS}" -print -exec rm -rf {} +

if [[ ",${COMPOSE_PROFILES:-}," == *",backup-s3,"* ]]; then
  log "Копия в MinIO: s3://${MINIO_BUCKET}/${TS}/"
  dc run --rm --no-deps -T rclone \
    "export RCLONE_CONFIG_MINIO_SECRET_ACCESS_KEY=\"\$(cat /run/secrets/minio_root_password)\" \
     && rclone copy --checksum /backups/${TS} \"minio:\${MINIO_BUCKET}/${TS}\" \
     && rclone delete --min-age ${BACKUP_RETENTION_DAYS}d \"minio:\${MINIO_BUCKET}\" \
     && rclone rmdirs --leave-root \"minio:\${MINIO_BUCKET}\""
fi

STATUS=1
