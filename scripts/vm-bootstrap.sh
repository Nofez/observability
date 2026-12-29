#!/usr/bin/env bash
# =============================================================================
# scripts/vm-bootstrap.sh — первичная ИДЕМПОТЕНТНАЯ настройка Ubuntu Server LTS
# (24.04 рекомендуется) для Observability Lab.
#
# Где выполняется: [VM], от root (через sudo). Обычно запускается с хоста:
#   make bootstrap BOOTSTRAP_USER=<пользователь-установщика>
# или вручную на VM:
#   sudo OPS_SSH_PUBKEY="$(cat obs-lab_ed25519.pub)" bash vm-bootstrap.sh
#
# Что делает:
#   1. базовые пакеты, часовой пояс, unattended-upgrades (только security);
#   2. non-root пользователь ops (sudo, docker, вход только по ключу);
#   3. hardening SSH (drop-in 01-obs-lab-hardening.conf, проверка sshd -t);
#   4. Docker Engine + Compose v2 из официального репозитория Docker,
#      daemon.json (ротация логов, live-restore, фиксированный bip);
#   5. sysctl, swap, chrony (makestep для сна/снапшотов VM), journald;
#   6. fail2ban (sshd, backend=systemd), ufw (deny incoming + нужные порты);
#   7. каталоги стенда, textfile-коллектор node_exporter, маркер VM.
# Повторный запуск безопасен: каждый шаг проверяет текущее состояние.
# =============================================================================
set -Eeuo pipefail

# ----------------------------- параметры -------------------------------------
OPS_USER="${OPS_USER:-ops}"
OPS_SSH_PUBKEY="${OPS_SSH_PUBKEY:-}"
OPS_SSH_PUBKEY_FILE="${OPS_SSH_PUBKEY_FILE:-}"
SSH_PORT="${SSH_PORT:-22}"
SUDO_NOPASSWD="${SUDO_NOPASSWD:-true}"
TIMEZONE="${TIMEZONE:-UTC}"
SWAP_SIZE_GB="${SWAP_SIZE_GB:-2}"
STACK_DIR="${STACK_DIR:-/opt/observability}"
BACKUP_ROOT="${BACKUP_ROOT:-/var/backups/obs-lab}"
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile_collector}"
DOCKER_BIP_CIDR="${DOCKER_BIP_CIDR:-172.17.0.1/16}"
DOCKER_HOST_GATEWAY_IP="${DOCKER_HOST_GATEWAY_IP:-172.17.0.1}"
DOCKER_ADDRESS_POOL="${DOCKER_ADDRESS_POOL:-172.31.0.0/16}"
DOCKER_SUBNETS_CIDR="${DOCKER_SUBNETS_CIDR:-172.30.0.0/16}"
DOCKER_APT_VERSION="${DOCKER_APT_VERSION:-}"
FAIL2BAN_IGNOREIP="${FAIL2BAN_IGNOREIP:-127.0.0.1/8 ::1}"
NTP_SERVERS="${NTP_SERVERS:-ntp.ubuntu.com pool.ntp.org}"
JOURNAL_MAX_USE="${JOURNAL_MAX_USE:-500M}"

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

log()  { printf '\033[1;34m[bootstrap]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[bootstrap][WARN]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[bootstrap][ERROR]\033[0m %s\n' "$*" >&2; exit 1; }
trap 'die "сбой на строке ${LINENO}: ${BASH_COMMAND}"' ERR

# ----------------------------- 0. preflight ----------------------------------
preflight() {
  [[ "${EUID}" -eq 0 ]] || die "запустите от root: sudo bash $0"
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ "${ID}" == "ubuntu" ]] || die "поддерживается только Ubuntu (обнаружено: ${ID})"
  case "${VERSION_ID}" in
    24.04) ;;
    *) warn "проверено на Ubuntu 24.04 LTS, у вас ${VERSION_ID} — продолжаю, но проверьте вывод" ;;
  esac
  if [[ -z "${OPS_SSH_PUBKEY}" && -n "${OPS_SSH_PUBKEY_FILE}" ]]; then
    [[ -r "${OPS_SSH_PUBKEY_FILE}" ]] || die "не читается OPS_SSH_PUBKEY_FILE=${OPS_SSH_PUBKEY_FILE}"
    OPS_SSH_PUBKEY="$(head -n1 "${OPS_SSH_PUBKEY_FILE}")"
  fi
  if [[ -n "${OPS_SSH_PUBKEY}" ]]; then
    [[ "${OPS_SSH_PUBKEY}" =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp(256|384|521))\ [A-Za-z0-9+/=]+ ]] \
      || die "OPS_SSH_PUBKEY не похож на публичный SSH-ключ"
  fi
  [[ "${SSH_PORT}" =~ ^[0-9]+$ ]] || die "SSH_PORT должен быть числом"
  log "Ubuntu ${VERSION_ID} (${VERSION_CODENAME}), пользователь стенда: ${OPS_USER}"
}

# ----------------------------- 1. пакеты -------------------------------------
install_base_packages() {
  log "Установка базовых пакетов"
  apt-get update -y
  apt-get install -y --no-install-recommends \
    ca-certificates curl gnupg lsb-release jq rsync make git htop openssl \
    ufw fail2ban python3-systemd chrony unattended-upgrades apt-transport-https tzdata
  timedatectl set-timezone "${TIMEZONE}"
  cat >/etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
}

# ----------------------------- 2. пользователь -------------------------------
setup_ops_user() {
  log "Пользователь ${OPS_USER}"
  if ! id -u "${OPS_USER}" >/dev/null 2>&1; then
    useradd --create-home --shell /bin/bash "${OPS_USER}"
  fi
  usermod -aG sudo "${OPS_USER}"
  groupadd -f sshusers
  usermod -aG sshusers "${OPS_USER}"
  if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" && "${SUDO_USER}" != "${OPS_USER}" ]]; then
    usermod -aG sshusers "${SUDO_USER}"
    log "Пользователь ${SUDO_USER} тоже добавлен в sshusers (чтобы не потерять доступ)"
  fi

  local home_dir
  home_dir="$(getent passwd "${OPS_USER}" | cut -d: -f6)"
  install -d -m 0700 -o "${OPS_USER}" -g "${OPS_USER}" "${home_dir}/.ssh"
  touch "${home_dir}/.ssh/authorized_keys"
  if [[ -n "${OPS_SSH_PUBKEY}" ]] && ! grep -qxF "${OPS_SSH_PUBKEY}" "${home_dir}/.ssh/authorized_keys"; then
    printf '%s\n' "${OPS_SSH_PUBKEY}" >>"${home_dir}/.ssh/authorized_keys"
    log "SSH-ключ добавлен в ${home_dir}/.ssh/authorized_keys"
  fi
  chown "${OPS_USER}:${OPS_USER}" "${home_dir}/.ssh/authorized_keys"
  chmod 0600 "${home_dir}/.ssh/authorized_keys"

  if [[ "${SUDO_NOPASSWD}" == "true" ]]; then
    printf '%s ALL=(ALL) NOPASSWD:ALL\n' "${OPS_USER}" >/etc/sudoers.d/90-obs-lab
    chmod 0440 /etc/sudoers.d/90-obs-lab
    visudo -cf /etc/sudoers.d/90-obs-lab >/dev/null
    passwd -l "${OPS_USER}" >/dev/null 2>&1 || true
  else
    rm -f /etc/sudoers.d/90-obs-lab
    warn "SUDO_NOPASSWD=false: задайте пароль для sudo командой 'passwd ${OPS_USER}'"
  fi
}

# ----------------------------- 3. SSH hardening ------------------------------
harden_ssh() {
  local home_dir keys
  home_dir="$(getent passwd "${OPS_USER}" | cut -d: -f6)"
  keys="$(grep -cE '^(ssh-|ecdsa-)' "${home_dir}/.ssh/authorized_keys" || true)"
  if [[ "${keys}" -eq 0 ]]; then
    warn "У ${OPS_USER} нет ни одного SSH-ключа — hardening SSH ПРОПУЩЕН, чтобы не потерять доступ."
    warn "Повторите запуск с OPS_SSH_PUBKEY=\"\$(cat ~/.ssh/obs-lab_ed25519.pub)\"."
    return 0
  fi
  log "Hardening SSH (порт ${SSH_PORT}, только ключи, AllowGroups sshusers)"
  # Имя 01-* гарантирует приоритет над 50-cloud-init.conf (в sshd побеждает первое значение).
  cat >/etc/ssh/sshd_config.d/01-obs-lab-hardening.conf <<EOF
# Управляется scripts/vm-bootstrap.sh
Port ${SSH_PORT}
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AuthenticationMethods publickey
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
MaxStartups 10:30:60
X11Forwarding no
AllowAgentForwarding no
AllowTcpForwarding local
PermitTunnel no
ClientAliveInterval 300
ClientAliveCountMax 2
AllowGroups sshusers
EOF
  chmod 0644 /etc/ssh/sshd_config.d/01-obs-lab-hardening.conf
  sshd -t || die "sshd -t: конфигурация SSH невалидна, изменения не применены"
  if systemctl is-enabled ssh.socket >/dev/null 2>&1; then
    # Ubuntu 24.04: socket activation, порт берётся генератором из sshd_config.
    systemctl daemon-reload
    systemctl restart ssh.socket
  fi
  systemctl reload ssh 2>/dev/null || systemctl restart ssh
}

# ----------------------------- 4. Docker -------------------------------------
install_docker() {
  log "Docker Engine + Compose v2"
  local pkg
  for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
    if dpkg -s "${pkg}" >/dev/null 2>&1; then
      apt-get remove -y "${pkg}"
    fi
  done
  install -m 0755 -d /etc/apt/keyrings
  if [[ ! -s /etc/apt/keyrings/docker.asc ]]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
  fi
  # shellcheck disable=SC1091
  . /etc/os-release
  printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu %s stable\n' \
    "$(dpkg --print-architecture)" "${VERSION_CODENAME}" >/etc/apt/sources.list.d/docker.list
  apt-get update -y
  if [[ -n "${DOCKER_APT_VERSION}" ]]; then
    apt-get install -y --allow-downgrades \
      "docker-ce=${DOCKER_APT_VERSION}" "docker-ce-cli=${DOCKER_APT_VERSION}" \
      containerd.io docker-buildx-plugin docker-compose-plugin
    apt-mark hold docker-ce docker-ce-cli containerd.io
  else
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  fi

  install -d -m 0755 /etc/docker
  local tmp
  tmp="$(mktemp)"
  cat >"${tmp}" <<EOF
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "live-restore": true,
  "bip": "${DOCKER_BIP_CIDR}",
  "default-address-pools": [
    { "base": "${DOCKER_ADDRESS_POOL}", "size": 24 }
  ],
  "features": { "buildkit": true }
}
EOF
  if ! cmp -s "${tmp}" /etc/docker/daemon.json 2>/dev/null; then
    install -m 0644 "${tmp}" /etc/docker/daemon.json
    systemctl restart docker
    log "daemon.json обновлён, docker перезапущен"
  fi
  rm -f "${tmp}"
  systemctl enable --now docker containerd
  usermod -aG docker "${OPS_USER}"
  docker version --format 'Docker Engine {{.Server.Version}}'
  docker compose version
}

# ----------------------------- 5. ядро/память/время --------------------------
tune_sysctl() {
  log "sysctl"
  cat >/etc/sysctl.d/90-obs-lab.conf <<'EOF'
# Управляется scripts/vm-bootstrap.sh
vm.swappiness = 10
vm.vfs_cache_pressure = 50
vm.max_map_count = 262144
fs.file-max = 1048576
fs.inotify.max_user_watches = 524288
fs.inotify.max_user_instances = 1024
net.core.somaxconn = 4096
net.ipv4.tcp_max_syn_backlog = 4096
net.ipv4.ip_local_port_range = 10240 65000
net.ipv4.tcp_fin_timeout = 15
net.ipv4.ip_forward = 1
kernel.panic = 10
EOF
  sysctl --system >/dev/null
}

setup_swap() {
  if [[ "${SWAP_SIZE_GB}" -le 0 ]]; then
    log "swap: пропущено (SWAP_SIZE_GB=0)"
    return 0
  fi
  # без конвейера: под pipefail grep -q закрыл бы канал, swapon получил бы SIGPIPE,
  # и статус 141 означал бы «свопа нет» при живом свопе (тот же класс, что в doctor.sh)
  if [[ -n "$(swapon --show --noheadings)" ]]; then
    log "swap уже настроен: $(swapon --show --noheadings | awk '{print $1" "$3}' | paste -sd ',')"
    return 0
  fi
  log "Создание /swapfile ${SWAP_SIZE_GB}G"
  fallocate -l "${SWAP_SIZE_GB}G" /swapfile
  chmod 0600 /swapfile
  mkswap /swapfile >/dev/null
  swapon /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' >>/etc/fstab
}

setup_chrony() {
  log "chrony (makestep 1.0 -1: шаговая коррекция после сна/снапшота VM)"
  systemctl disable --now systemd-timesyncd >/dev/null 2>&1 || true
  install -d -m 0755 /etc/chrony/sources.d
  : >/etc/chrony/sources.d/obs-lab.sources
  local srv
  for srv in ${NTP_SERVERS}; do
    echo "pool ${srv} iburst maxsources 2" >>/etc/chrony/sources.d/obs-lab.sources
  done
  if grep -q '^makestep' /etc/chrony/chrony.conf; then
    sed -i 's/^makestep .*/makestep 1.0 -1/' /etc/chrony/chrony.conf
  else
    echo 'makestep 1.0 -1' >>/etc/chrony/chrony.conf
  fi
  grep -q '^rtcsync' /etc/chrony/chrony.conf || echo 'rtcsync' >>/etc/chrony/chrony.conf
  systemctl enable chrony >/dev/null
  systemctl restart chrony
  sleep 2
  chronyc -a makestep >/dev/null 2>&1 || true
  chronyc tracking | sed -n '1,4p' || true
}

setup_journald() {
  log "journald: persistent, лимит ${JOURNAL_MAX_USE}"
  install -d -m 0755 /etc/systemd/journald.conf.d
  cat >/etc/systemd/journald.conf.d/90-obs-lab.conf <<EOF
[Journal]
Storage=persistent
Compress=yes
SystemMaxUse=${JOURNAL_MAX_USE}
MaxRetentionSec=14day
EOF
  install -d -m 2755 -g systemd-journal /var/log/journal
  systemd-tmpfiles --create --prefix /var/log/journal >/dev/null 2>&1 || true
  systemctl restart systemd-journald
}

# ----------------------------- 6. fail2ban / ufw -----------------------------
setup_fail2ban() {
  log "fail2ban (sshd)"
  cat >/etc/fail2ban/jail.d/obs-lab.local <<EOF
# Управляется scripts/vm-bootstrap.sh
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd
ignoreip = ${FAIL2BAN_IGNOREIP}

[sshd]
enabled = true
port    = ${SSH_PORT}
mode    = aggressive
EOF
  systemctl enable fail2ban >/dev/null
  systemctl restart fail2ban
}

setup_ufw() {
  log "ufw: deny incoming; SSH ${SSH_PORT} (limit), 80/443, node_exporter только из Docker-сетей"
  ufw default deny incoming >/dev/null
  ufw default allow outgoing >/dev/null
  ufw limit "${SSH_PORT}/tcp" comment 'SSH (rate limited)' >/dev/null
  ufw allow 80/tcp comment 'obs-lab edge HTTP (nginx)' >/dev/null
  ufw allow 443/tcp comment 'obs-lab edge HTTPS (nginx)' >/dev/null
  ufw allow proto tcp from "${DOCKER_SUBNETS_CIDR}" to "${DOCKER_HOST_GATEWAY_IP}" port 9100 \
    comment 'node_exporter <- obs docker networks' >/dev/null
  ufw --force enable >/dev/null
  ufw status verbose
}

# ----------------------------- 7. каталоги стенда ----------------------------
setup_dirs() {
  log "Каталоги стенда"
  install -d -m 0750 -o "${OPS_USER}" -g "${OPS_USER}" "${STACK_DIR}"
  install -d -m 0750 -o "${OPS_USER}" -g "${OPS_USER}" "${BACKUP_ROOT}"
  install -d -m 0755 -o "${OPS_USER}" -g "${OPS_USER}" "${TEXTFILE_DIR}"
  install -d -m 0755 /etc/obs-lab
  printf 'role=vm\nstack_dir=%s\nbootstrapped_at=%s\n' "${STACK_DIR}" "$(date -u +%FT%TZ)" >/etc/obs-lab/vm-marker
}

summary() {
  local ips
  ips="$(hostname -I | tr ' ' '\n' | grep -v '^172\.' | paste -sd ' ' || true)"
  cat <<EOF

================ obs-lab bootstrap завершён ================
  Пользователь:     ${OPS_USER} (группы: $(id -nG "${OPS_USER}" | tr ' ' ','))
  IP-адреса VM:     ${ips}
  SSH:              порт ${SSH_PORT}, только ключи
  Docker:           $(docker version --format '{{.Server.Version}}' 2>/dev/null)
  Compose:          $(docker compose version --short 2>/dev/null)
  Каталог стенда:   ${STACK_DIR}
  Бэкапы:           ${BACKUP_ROOT}
  Время:            $(timedatectl show -p NTPSynchronized --value 2>/dev/null | sed 's/yes/синхронизировано/;s/no/НЕ синхронизировано/')
Дальше на ХОСТЕ: make init && make apply && make sync && make up
(переподключитесь по SSH, чтобы группа docker применилась к ${OPS_USER})
============================================================
EOF
}

main() {
  preflight
  install_base_packages
  setup_ops_user
  install_docker
  tune_sysctl
  setup_swap
  setup_chrony
  setup_journald
  setup_fail2ban
  setup_ufw
  setup_dirs
  harden_ssh
  summary
}

main "$@"
