#!/usr/bin/env bash
# =============================================================================
# scripts/restore.sh — восстановление из бэкапа scripts/backup.sh. [VM]
#
#   ./scripts/restore.sh <TIMESTAMP|путь_в_BACKUP_ROOT> [--yes] [--only vm,pg,grafana,alertmanager]
#                        [--from-s3] [--extract-config]
#   make restore BACKUP=20261219T033000Z
#
#   --from-s3          сначала скачать бэкап из MinIO (профиль backup-s3) в BACKUP_ROOT
#   --extract-config   распаковать config.tar.gz в /tmp/obs-restore-<ts>/ для сравнения
#                      (рабочие конфиги — из Git/хоста: make sync, секреты — make apply)
#
# Порядок: проверка SHA256SUMS -> подтверждение -> остановка потребителей ->
# vmrestore / pg_restore / распаковка томов -> запуск -> make verify.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq sha256sum tar

usage() { sed -n '2,15p' "$0"; exit 1; }

[[ $# -ge 1 ]] || usage
TARGET="$1"
shift
ASSUME_YES=false
FROM_S3=false
EXTRACT_CONFIG=false
ONLY="vm,pg,grafana,alertmanager"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --yes) ASSUME_YES=true ;;
    --from-s3) FROM_S3=true ;;
    --extract-config) EXTRACT_CONFIG=true ;;
    --only) ONLY="${2:?--only требует список}"; shift ;;
    *) usage ;;
  esac
  shift
done

TS="$(basename "${TARGET}")"
[[ "${TS}" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || die "ожидается каталог вида 20261219T033000Z, получено: ${TS}"
SRC="${BACKUP_ROOT}/${TS}"
want() { [[ ",${ONLY}," == *",$1,"* ]]; }

if [[ "${FROM_S3}" == "true" ]]; then
  [[ ",${COMPOSE_PROFILES:-}," == *",backup-s3,"* ]] || die "профиль backup-s3 не включён (enable_minio=true)"
  log "Загрузка s3://${MINIO_BUCKET}/${TS}/ -> ${SRC}"
  dc run --rm --no-deps -T rclone \
    "export RCLONE_CONFIG_MINIO_SECRET_ACCESS_KEY=\"\$(cat /run/secrets/minio_root_password)\" \
     && rclone copy --checksum \"minio:\${MINIO_BUCKET}/${TS}\" /backups/${TS}"
  dc run --rm --no-deps -T voltool "chown -R $(id -u):$(id -g) /backups/${TS}"
fi

[[ -d "${SRC}" ]] || die "нет каталога ${SRC} (бэкап с хоста верните: make backup-push BACKUP=${TS})"
log "Проверка целостности ${SRC}/SHA256SUMS"
(cd "${SRC}" && sha256sum --quiet -c SHA256SUMS) || die "контрольные суммы не совпадают"
ok "контрольные суммы совпадают"
sed 's/^/    /' "${SRC}/MANIFEST.txt" 2>/dev/null || true

if [[ "${ASSUME_YES}" != "true" ]]; then
  printf '\n%sВНИМАНИЕ:%s текущие данные (%s) будут ЗАМЕНЕНЫ данными из %s.\n' "${C_RED}" "${C_RST}" "${ONLY}" "${TS}"
  read -r -p "Введите 'restore' для продолжения: " answer
  [[ "${answer}" == "restore" ]] || die "отменено"
fi

if want vm; then
  log "VictoriaMetrics: остановка писателей и vmrestore"
  dc stop vmalert vmagent victoriametrics
  dc run --rm --no-deps -T vmrestore \
    -src="fs:///backups/${TS}/victoriametrics" \
    -storageDataPath=/storage \
    -loggerFormat=json
  dc up -d victoriametrics vmagent vmalert
  ok "VictoriaMetrics восстановлена"
fi

if want pg; then
  log "PostgreSQL: pg_restore --clean в БД demo"
  dc stop traffic-gen demo-app postgres-exporter
  dc up -d postgres
  wait_until 120 3 "postgres healthy" service_is_healthy postgres
  if ! dc exec -T postgres pg_restore -U postgres -d demo --clean --if-exists --no-comments <"${SRC}/postgres-demo.dump"; then
    warn "pg_restore сообщил об ошибках (часто безвредные при --clean); проверьте данные"
  fi
  dc up -d postgres-exporter demo-app traffic-gen
  ok "PostgreSQL восстановлена"
fi

if want grafana; then
  log "Grafana: восстановление тома grafana_data"
  dc stop grafana
  dc run --rm --no-deps -T voltool \
    "find /vol/grafana_data -mindepth 1 -delete && tar -C /vol/grafana_data -xzf /backups/${TS}/grafana_data.tar.gz"
  dc up -d grafana
  warn "Пароль admin теперь из бэкапа grafana.db. Сброс на текущий секрет: make grafana-reset-admin"
fi

if want alertmanager; then
  log "Alertmanager: восстановление тома alertmanager_data"
  dc stop alertmanager
  dc run --rm --no-deps -T voltool \
    "find /vol/alertmanager_data -mindepth 1 -delete && tar -C /vol/alertmanager_data -xzf /backups/${TS}/alertmanager_data.tar.gz"
  dc up -d alertmanager
  ok "Alertmanager восстановлен (silences сохранены)"
fi

if [[ "${EXTRACT_CONFIG}" == "true" ]]; then
  out="/tmp/obs-restore-${TS}"
  mkdir -p "${out}"
  tar -C "${out}" -xzf "${SRC}/config.tar.gz"
  log "Конфигурация распакована в ${out} — сравните: diff -ru ${out}/configs ${STACK_DIR}/configs"
fi

log "Восстановление завершено. Запустите проверку: ./scripts/verify.sh"
