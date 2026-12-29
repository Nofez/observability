#!/usr/bin/env bash
# =============================================================================
# scripts/doctor.sh — предполётная проверка ХОСТ-машины. [HOST]  (make doctor)
# Ничего не меняет: только читает файлы и проверяет сеть/SSH/TLS.
#   1. инструменты (terraform >= 1.7, ssh, rsync, make, curl; docker — для make lint);
#   2. файлы: make.env, terraform.tfvars, SSH-ключ;
#   3. сеть и SSH до VM (ключ, без пароля);
#   4. артефакты Terraform (.generated) и записи /etc/hosts;
#   5. доверие к локальному CA (системный curl без --cacert);
#   6. страховки вне VM (opt-in, только WARN): внешний dead man's switch
#      (ADR-0012) и свежая проверенная копия бэкапов на хосте с расписанием.
# Параметры берутся из make.env (как у Makefile) и terraform/terraform.tfvars.
# Код возврата 1 — есть FAIL (WARN не блокирует).
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
cd "${STACK_DIR}"

[[ -f /etc/obs-lab/vm-marker ]] && die "doctor проверяет ХОСТ-машину; на VM используйте make verify"

PASS=0; WARNS=0; FAILS=0
pass()  { ok "$*"; PASS=$((PASS + 1)); }
soft()  { warn "$*"; WARNS=$((WARNS + 1)); }
bad()   { fail "$*"; FAILS=$((FAILS + 1)); }

# make.env: VAR=value без кавычек (как его читает make)
mk() {
  local key="$1" def="$2" v=""
  [[ -f make.env ]] && v="$(sed -n "s/^${key}[[:space:]]*=[[:space:]]*//p" make.env | tail -n 1)"
  printf '%s' "${v:-${def}}"
}
# terraform.tfvars: key = "value"
tfv() {
  local key="$1" def="$2" v=""
  [[ -f terraform/terraform.tfvars ]] && \
    v="$(sed -n "s/^${key}[[:space:]]*=[[:space:]]*\"\{0,1\}\([^\"]*\)\"\{0,1\}.*/\1/p" terraform/terraform.tfvars | tail -n 1)"
  printf '%s' "${v:-${def}}"
}

VM_IP="$(mk VM_IP 192.168.56.10)"
VM_USER="$(mk VM_USER ops)"
SSH_PORT="$(mk SSH_PORT 22)"
SSH_KEY="$(mk SSH_KEY "${HOME}/.ssh/obs-lab_ed25519")"
SSH_KEY="${SSH_KEY/#\~/${HOME}}"
LAB_DOMAIN="$(tfv lab_domain lab.local)"

# TCP-порт открыт? (timeout из coreutils есть не везде — на macOS: nc)
tcp_open() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 5 bash -c "exec 3<>/dev/tcp/$1/$2" 2>/dev/null
  elif command -v nc >/dev/null 2>&1; then
    nc -z -w 5 "$1" "$2" >/dev/null 2>&1
  else
    # Без конвейера: под pipefail grep -q закрыл бы канал, ssh получил бы SIGPIPE,
    # и статус 141 означал бы «порт закрыт» на открытом порту.
    grep -qv 'Connection refused\|timed out\|No route' \
      <<<"$(ssh -o BatchMode=yes -o ConnectTimeout=5 -p "$2" "nobody@$1" true 2>&1)"
  fi
}

# ----------------------------------------------------------------------------
log "1/6 Инструменты хоста"
for c in ssh scp rsync make curl; do
  if command -v "${c}" >/dev/null 2>&1; then pass "${c}: $(command -v "${c}")"; else bad "${c} не найден"; fi
done
if command -v terraform >/dev/null 2>&1; then
  tfver="$(terraform version -json 2>/dev/null | sed -n 's/.*"terraform_version":[[:space:]]*"\([0-9.]*\)".*/\1/p' || true)"
  [[ -z "${tfver}" ]] && tfver="$(terraform version 2>/dev/null | sed -n '1s/[^0-9]*\([0-9][0-9.]*\).*/\1/p' || true)"
  if printf '%s\n%s\n' "1.7.0" "${tfver}" | sort -V -C; then
    pass "terraform ${tfver} (>= 1.7 нужен для terraform test с mock_provider)"
  else
    bad "terraform ${tfver} < 1.7"
  fi
else
  bad "terraform не найден (https://developer.hashicorp.com/terraform/install)"
fi
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  pass "docker доступен — make lint / make test можно запускать на хосте"
else
  soft "docker на хосте недоступен — используйте make lint-vm (проверки на VM)"
fi

# ----------------------------------------------------------------------------
log "2/6 Файлы"
if [[ -f make.env ]]; then pass "make.env"; else soft "make.env нет — используются значения по умолчанию (cp make.env.example make.env)"; fi
if [[ -f terraform/terraform.tfvars ]]; then pass "terraform/terraform.tfvars"; else bad "нет terraform/terraform.tfvars (cp terraform/terraform.tfvars.example terraform/terraform.tfvars)"; fi
if [[ -f "${SSH_KEY}" && -f "${SSH_KEY}.pub" ]]; then
  perm="$(stat -c '%a' "${SSH_KEY}" 2>/dev/null || stat -f '%Lp' "${SSH_KEY}")"
  if [[ "${perm}" == "600" || "${perm}" == "400" ]]; then pass "SSH-ключ ${SSH_KEY} (права ${perm})"; else bad "права ${SSH_KEY} = ${perm}, нужно 600: chmod 600 ${SSH_KEY}"; fi
else
  bad "нет SSH-ключа ${SSH_KEY}(.pub): ssh-keygen -t ed25519 -f ${SSH_KEY} -C obs-lab"
fi
# Значение в terraform.tfvars ПЕРЕКРЫВАЕТ TF_VAR_* (порядок приоритетов Terraform): строка,
# скопированная из примера, молча отменяет экспортированный секрет.
for v in telegram_bot_token telegram_chat_id deadman_url; do
  env_name="TF_VAR_${v}"
  if [[ -n "${!env_name:-}" ]] && grep -qE "^${v}[[:space:]]*=" terraform/terraform.tfvars 2>/dev/null; then
    soft "${env_name} задан, но в terraform/terraform.tfvars есть строка ${v} = … — она перекрывает переменную окружения: удалите строку"
  fi
done
if grep -q 'CHANGE_ME_TELEGRAM_BOT_TOKEN' terraform/terraform.tfvars 2>/dev/null \
   && ! grep -qE '^alerting_mode[[:space:]]*=[[:space:]]*"offline"' terraform/terraform.tfvars; then
  soft "telegram_bot_token не задан, а alerting_mode=telegram: задайте токен или alerting_mode = \"offline\""
fi

# ----------------------------------------------------------------------------
log "3/6 Сеть и SSH до VM ${VM_USER}@${VM_IP}:${SSH_PORT}"
if tcp_open "${VM_IP}" "${SSH_PORT}"; then
  pass "TCP ${VM_IP}:${SSH_PORT} открыт"
  if ssh -i "${SSH_KEY}" -p "${SSH_PORT}" -o BatchMode=yes -o ConnectTimeout=5 \
       -o StrictHostKeyChecking=accept-new "${VM_USER}@${VM_IP}" true 2>/dev/null; then
    pass "SSH по ключу работает"
    if ssh -i "${SSH_KEY}" -p "${SSH_PORT}" -o BatchMode=yes -o ConnectTimeout=5 "${VM_USER}@${VM_IP}" \
         'test -f /etc/obs-lab/vm-marker && docker info >/dev/null 2>&1' 2>/dev/null; then
      pass "VM подготовлена (vm-bootstrap.sh выполнен, Docker доступен ${VM_USER})"
    else
      soft "VM ещё не подготовлена: make bootstrap"
    fi
  else
    bad "SSH по ключу не проходит (до bootstrap — нормально для пользователя ops; см. README 6.3)"
  fi
else
  bad "TCP ${VM_IP}:${SSH_PORT} недоступен: VM выключена или не тот IP/адаптер (README 6.2, Troubleshooting 9.3)"
fi

# ----------------------------------------------------------------------------
log "4/6 Артефакты Terraform и /etc/hosts"
if [[ -f .generated/ca/ca.crt && -f .generated/stack.env ]]; then
  pass ".generated: CA и .env созданы (make apply выполнен)"
  if command -v openssl >/dev/null 2>&1; then
    end="$(openssl x509 -enddate -noout -in .generated/vm/tls/lab.crt 2>/dev/null | cut -d= -f2 || true)"
    [[ -n "${end}" ]] && pass "серверный сертификат действителен до: ${end}"
  fi
else
  soft ".generated ещё нет: make init && make apply"
fi
for h in grafana app alerts vm logs; do
  fqdn="${h}.${LAB_DOMAIN}"
  ip="$(getent hosts "${fqdn}" 2>/dev/null | awk '{ print $1; exit }' || true)"
  [[ -z "${ip}" ]] && ip="$(awk -v n="${fqdn}" '!/^#/ { for (i = 2; i <= NF; i++) if ($i == n) { print $1; exit } }' /etc/hosts)"
  if [[ "${ip}" == "${VM_IP}" ]]; then pass "${fqdn} -> ${ip}"
  elif [[ -n "${ip}" ]]; then bad "${fqdn} -> ${ip}, ожидался ${VM_IP} (make hosts-line)"
  else bad "${fqdn} не резолвится: добавьте строку из make hosts-line в /etc/hosts"; fi
done

# ----------------------------------------------------------------------------
log "5/6 Доверие к локальному CA (системный curl, без --cacert)"
code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' "https://grafana.${LAB_DOMAIN}/api/health" 2>/dev/null || echo 000)"
if [[ "${code}" == "200" ]]; then
  pass "https://grafana.${LAB_DOMAIN} — сертификат доверенный (HTTP 200)"
else
  soft "https://grafana.${LAB_DOMAIN} -> ${code}: стек не запущен или CA не в доверенных (README 6.7)"
fi

# ----------------------------------------------------------------------------
log "6/6 Страховки вне VM (opt-in): без них смерть VM целиком некому заметить и нечем пережить"
if [[ -s .generated/vm/secrets/deadman_url ]]; then
  pass "dead man's switch: deadman_url задан (на VM: make deadman-install, проверка — make deadman-check)"
else
  soft "dead man's switch выключен: deadman_url пуст — о смерти всей VM никто не узнает (README 10.2, ADR-0012)"
fi
newest=""
if [[ -d backups/vm ]]; then
  while IFS= read -r d; do
    if [[ -f "${d}/SHA256SUMS" ]]; then newest="${d##*/}"; break; fi
  done < <(find backups/vm -mindepth 1 -maxdepth 1 -type d -name '20*Z' | sort -r)
fi
cutoff="$(date -u -d '-50 hours' +%Y%m%dT%H%M%SZ 2>/dev/null || date -u -v-50H +%Y%m%dT%H%M%SZ)"
if [[ -z "${newest}" ]]; then
  soft "копий бэкапов вне VM нет: make backup-offsite, затем make backup-offsite-schedule"
elif [[ "${newest}" > "${cutoff}" ]]; then
  pass "копия бэкапа вне VM: ${newest} (моложе 50 ч)"
else
  soft "самая свежая копия вне VM — ${newest}, старше 50 ч: расписание не работает? (BackupOffsiteTooOld)"
fi
if [[ "$(uname -s)" == Darwin ]] && launchctl print "gui/$(id -u)/lab.obs.backup-offsite" >/dev/null 2>&1; then
  pass "расписание backup-offsite: launchd"
elif command -v systemctl >/dev/null 2>&1 && systemctl --user is-enabled obs-backup-offsite.timer >/dev/null 2>&1; then
  pass "расписание backup-offsite: systemd --user"
elif grep -q 'backup-offsite' <<<"$(crontab -l 2>/dev/null)"; then
  pass "расписание backup-offsite: cron"
else
  soft "расписание backup-offsite не установлено: make backup-offsite-schedule"
fi

echo
printf 'ИТОГ: %d PASS, %d WARN, %d FAIL\n' "${PASS}" "${WARNS}" "${FAILS}"
[[ ${FAILS} -eq 0 ]]
