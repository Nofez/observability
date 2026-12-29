#!/usr/bin/env bash
# =============================================================================
# scripts/backup-offsite.sh — копия бэкапов ВНЕ VM. Где: [HOST] (make backup-offsite).
#
# Бэкап на диске той же VM (и в MinIO на ней же) не переживает потерю диска VM.
# Скрипт на хосте:
#   1. rsync ${BACKUP_ROOT}/ с VM в ./backups/vm/ (как make backup-pull);
#   2. проверяет SHA256SUMS самого свежего ЗАВЕРШЁННОГО бэкапа уже на хосте —
#      копия цела, а не просто «скачалась»;
#   3. оставляет на хосте OFFSITE_KEEP последних бэкапов;
#   4. ставит на VM отметку (textfile node_exporter, obs_backup_offsite_*): по ней
#      алерт BackupOffsiteTooOld — «самая свежая копия вне VM старше 50 ч», то есть
#      RPO на случай потери VM целиком.
# Отметка ставится ТОЛЬКО после успешной проверки: сломанная копия не «освежает» RPO.
#
# Расписание на хосте: make backup-offsite-schedule (systemd --user / launchd / cron).
# Для расписания SSH-ключ должен работать без вопросов (BatchMode): ключ без
# passphrase или ssh-agent/Keychain.
#
# Переменные (их передаёт Makefile из make.env): VM_IP, VM_USER, SSH_OPTS,
#   BACKUP_ROOT, REMOTE_DIR. Свои: OFFSITE_DIR (./backups/vm),
#   OFFSITE_KEEP (14; не меньше числа бэкапов на VM — BACKUP_RETENTION_DAYS=7,
#   иначе rsync будет скачивать удалённое на хосте заново).
#
# Внутренний режим [VM]: --mark <YYYYMMDDTHHMMSSZ> <копий> — запись отметки
# (зовёт сам скрипт по SSH; вручную не нужен).
# =============================================================================
set -euo pipefail

# ----------------------------- [VM] --mark ------------------------------------
if [[ "${1:-}" == --mark ]]; then
  # shellcheck source=scripts/lib/common.sh
  source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
  ts="${2:-}" kept="${3:-0}"
  [[ "${ts}" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || die "метка бэкапа: YYYYMMDDTHHMMSSZ, получено '${ts}'"
  [[ "${kept}" =~ ^[0-9]+$ ]] || die "число копий: целое"
  newest="$(date -u -d "${ts:0:4}-${ts:4:2}-${ts:6:2}T${ts:9:2}:${ts:11:2}:${ts:13:2}Z" +%s)"
  write_textfile_metrics obs_backup_offsite "# HELP obs_backup_offsite_last_success_timestamp_seconds Unix time of the last verified off-VM copy (scripts/backup-offsite.sh).
# TYPE obs_backup_offsite_last_success_timestamp_seconds gauge
obs_backup_offsite_last_success_timestamp_seconds $(date +%s)
# HELP obs_backup_offsite_newest_backup_timestamp_seconds Creation time of the newest backup verified off the VM (RPO if the VM is lost).
# TYPE obs_backup_offsite_newest_backup_timestamp_seconds gauge
obs_backup_offsite_newest_backup_timestamp_seconds ${newest}
# HELP obs_backup_offsite_copies Backups kept off the VM after rotation.
# TYPE obs_backup_offsite_copies gauge
obs_backup_offsite_copies ${kept}"
  log "отметка записана: самая свежая проверенная копия вне VM — ${ts}"
  exit 0
fi

# ----------------------------- [HOST] -----------------------------------------
cd "$(dirname "${BASH_SOURCE[0]}")/.."
: "${VM_IP:?задайте через make backup-offsite}" "${VM_USER:?}" "${SSH_OPTS:?}" "${BACKUP_ROOT:?}" "${REMOTE_DIR:?}"
OFFSITE_DIR="${OFFSITE_DIR:-backups/vm}"
OFFSITE_KEEP="${OFFSITE_KEEP:-14}"

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ "${OFFSITE_KEEP}" =~ ^[1-9][0-9]*$ ]] || die "OFFSITE_KEEP: целое ≥ 1"
[[ "${1:-}" == "" ]] || die "неизвестный аргумент: $1 (параметры — переменными OFFSITE_DIR, OFFSITE_KEEP)"

# Бэкапы на хосте по убыванию времени (имена — UTC-метки, сортируются как строки).
host_backups() { find "${OFFSITE_DIR}" -mindepth 1 -maxdepth 1 -type d -name '20*Z' | sort -r; }

mkdir -p "${OFFSITE_DIR}"
chmod 700 "${OFFSITE_DIR}" 2>/dev/null || true  # внутри .env и (с BACKUP_INCLUDE_SECRETS) секреты

log "1/4 rsync ${VM_USER}@${VM_IP}:${BACKUP_ROOT}/ -> ${OFFSITE_DIR}/"
rsync -az -e "ssh ${SSH_OPTS} -o BatchMode=yes" "${VM_USER}@${VM_IP}:${BACKUP_ROOT}/" "${OFFSITE_DIR}/" \
  || die "rsync не удался (SSH-ключ без вопросов? VM доступна?): отметка на VM не ставится"

# Самый свежий ЗАВЕРШЁННЫЙ бэкап: SHA256SUMS backup.sh пишет последним шагом,
# так что идущий прямо сейчас бэкап сюда не попадёт.
latest=""
while IFS= read -r d; do
  if [[ -f "${d}/SHA256SUMS" ]]; then latest="${d}"; break; fi
done < <(host_backups)
[[ -n "${latest}" ]] || die "в ${OFFSITE_DIR} нет завершённых бэкапов (нет SHA256SUMS): сначала make backup"
name="${latest##*/}"

log "2/4 SHA256SUMS ${name} — проверка уже на хосте"
if command -v sha256sum >/dev/null 2>&1; then
  (cd "${latest}" && sha256sum --quiet -c SHA256SUMS) || die "копия ${name} на хосте повреждена: отметка на VM не ставится"
else  # macOS
  (cd "${latest}" && shasum -a 256 --quiet -c SHA256SUMS) || die "копия ${name} на хосте повреждена: отметка на VM не ставится"
fi

log "3/4 Ротация на хосте: оставить ${OFFSITE_KEEP} последних"
host_backups | awk -v keep="${OFFSITE_KEEP}" 'NR > keep' | while IFS= read -r d; do
  rm -rf -- "${d}"
  log "  удалён ${d##*/}"
done
kept="$(host_backups | awk 'END { print NR }')"

log "4/4 Отметка на VM: obs_backup_offsite_* (алерт BackupOffsiteTooOld)"
# shellcheck disable=SC2086  # SSH_OPTS — список опций, разбивка по словам нужна
ssh ${SSH_OPTS} -o BatchMode=yes "${VM_USER}@${VM_IP}" \
  "cd '${REMOTE_DIR}' && ./scripts/backup-offsite.sh --mark '${name}' '${kept}'"

log "Готово: вне VM ${kept} бэкап(ов), самый свежий проверенный — ${name} ($(du -sh "${latest}" | awk '{ print $1 }'))"
