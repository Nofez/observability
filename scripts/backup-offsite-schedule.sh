#!/usr/bin/env bash
# =============================================================================
# scripts/backup-offsite-schedule.sh — расписание `make backup-offsite` на ХОСТЕ.
# Где: [HOST] (make backup-offsite-schedule [ARGS=--print]).
#
# Ежедневно в 05:15 по времени хоста (бэкап на VM — 03:30 + до 15 мин), с
# досрочным запуском пропущенного, если хост спал или был выключен:
#   Linux с systemd --user -> ~/.config/systemd/user/obs-backup-offsite.{service,timer}
#                             (Persistent=true; без входа в систему — loginctl enable-linger)
#   macOS                  -> ~/Library/LaunchAgents/lab.obs.backup-offsite.plist
#                             (launchd запускает пропущенный во сне запуск при пробуждении)
#   иначе (WSL без systemd, BSD) -> печатает строку для crontab -e
#   --print                -> только показать, что было бы установлено
# Снять: systemctl --user disable --now obs-backup-offsite.timer  |
#        launchctl bootout gui/$(id -u)/lab.obs.backup-offsite
# Переменные: MAKE_BIN (Makefile передаёт $(MAKE) — тот make, которым вас вызвали:
# на macOS это GNU make из Homebrew, а не системный 3.81).
# =============================================================================
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
PROJECT="$(pwd)"
MAKE_BIN="${MAKE_BIN:-$(command -v make)}"
PRINT=false
case "${1:-}" in
  "") ;;
  --print) PRINT=true ;;
  *) echo "использование: $0 [--print]" >&2; exit 2 ;;
esac
case "${PROJECT}${MAKE_BIN}" in
  *[[:space:]\&\<\>\"\']*) echo "путь к проекту или make содержит пробел/спецсимвол: поставьте расписание вручную (см. --print)" >&2; PRINT=true ;;
esac

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }

systemd_units() {
  cat <<EOF
# ~/.config/systemd/user/obs-backup-offsite.service — scripts/backup-offsite-schedule.sh
[Unit]
Description=Observability Lab: copy VM backups off the VM (make backup-offsite)
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
WorkingDirectory=${PROJECT}
ExecStart=${MAKE_BIN} backup-offsite
EOF
  echo "----8<----"
  cat <<'EOF'
# ~/.config/systemd/user/obs-backup-offsite.timer — scripts/backup-offsite-schedule.sh
[Unit]
Description=Daily off-VM copy of Observability Lab backups

[Timer]
OnCalendar=*-*-* 05:15:00
RandomizedDelaySec=10m
Persistent=true

[Install]
WantedBy=timers.target
EOF
}

launchd_plist() {
  cat <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<!-- ~/Library/LaunchAgents/lab.obs.backup-offsite.plist — scripts/backup-offsite-schedule.sh -->
<plist version="1.0">
<dict>
  <key>Label</key><string>lab.obs.backup-offsite</string>
  <key>ProgramArguments</key>
  <array>
    <string>${MAKE_BIN}</string><string>-C</string><string>${PROJECT}</string><string>backup-offsite</string>
  </array>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>5</integer><key>Minute</key><integer>15</integer></dict>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>StandardOutPath</key><string>${HOME}/Library/Logs/obs-lab-backup-offsite.log</string>
  <key>StandardErrorPath</key><string>${HOME}/Library/Logs/obs-lab-backup-offsite.log</string>
</dict>
</plist>
EOF
}

cron_line() { echo "15 5 * * * cd '${PROJECT}' && '${MAKE_BIN}' backup-offsite >>\"\$HOME/.obs-lab-backup-offsite.log\" 2>&1"; }

if [[ "$(uname -s)" == Darwin ]]; then
  plist="${HOME}/Library/LaunchAgents/lab.obs.backup-offsite.plist"
  if ${PRINT}; then launchd_plist; exit 0; fi
  mkdir -p "${plist%/*}"
  launchd_plist >"${plist}"
  launchctl bootout "gui/$(id -u)/lab.obs.backup-offsite" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "${plist}"
  log "launchd: ${plist} — ежедневно в 05:15; лог ~/Library/Logs/obs-lab-backup-offsite.log"
  log "Проверка сейчас: launchctl kickstart gui/$(id -u)/lab.obs.backup-offsite"
elif command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
  dir="${XDG_CONFIG_HOME:-${HOME}/.config}/systemd/user"
  if ${PRINT}; then systemd_units; exit 0; fi
  mkdir -p "${dir}"
  systemd_units | awk -v d="${dir}" '/^----8<----$/ { f = d "/obs-backup-offsite.timer"; next }
    { if (!f) f = d "/obs-backup-offsite.service"; print > f }'
  systemctl --user daemon-reload
  systemctl --user enable --now obs-backup-offsite.timer
  systemctl --user list-timers obs-backup-offsite.timer --no-pager || true
  log "systemd --user: таймер включён. Чтобы он работал без входа в систему: loginctl enable-linger ${USER}"
  log "Проверка сейчас: systemctl --user start obs-backup-offsite.service && journalctl --user -u obs-backup-offsite -n 20"
else
  log "Нет systemd --user и это не macOS: добавьте строку в crontab -e (cron должен быть запущен; в WSL — sudo service cron start):"
  cron_line
fi
