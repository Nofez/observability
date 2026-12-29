#!/bin/sh
# =============================================================================
# scripts/lint.sh — статические проверки проекта (make lint / .gitlab-ci.yml).
#
#   sh scripts/lint.sh [all | <check> ...]
#   checks: terraform tflint compose env-keys versions yaml shell vmalert
#           alertmanager dashboards alloy nginx readme
#           rules-test am-routes terraform-test       (тесты: make test)
#           trivy secrets                             (безопасность)
#
# Режимы:
#   LINT_MODE=docker (по умолчанию) — каждый инструмент запускается в своём
#     контейнере с закреплённой версией (нужен только Docker; доступ в интернет
#     для pull образов и terraform init -backend=false).
#   LINT_MODE=native — инструменты уже есть в PATH (так работают job'ы GitLab CI).
# Скрипт ничего не разворачивает и не обращается к VM.
# =============================================================================
set -eu

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
MODE="${LINT_MODE:-docker}"
# shellcheck disable=SC1091
. ./ci/tool-versions.env

compose_image() {
  # первое совпадение и exit в awk (портируемо: macOS sed не знает T; без "| head")
  awk -v img="$1" '$1 == "image:" && index($2, img ":") == 1 { print $2; exit }' docker-compose.yml
}
VMALERT_IMAGE="${VMALERT_IMAGE:-$(compose_image victoriametrics/vmalert)}"
ALERTMANAGER_IMAGE="${ALERTMANAGER_IMAGE:-$(compose_image prom/alertmanager)}"
ALLOY_IMAGE="${ALLOY_IMAGE:-$(compose_image grafana/alloy)}"
# $externalURL для unit-тестов правил (ожидания в tests/vmalert/*.test.yml)
RULES_TEST_EXTERNAL_URL="https://grafana.lab.test"

# WORK — путь к репозиторию внутри инструмента; TMP_DIR — временные файлы.
# docker: .ci-tmp в репозитории (монтируется в /work); native (CI): mktemp -d,
# т.к. job может работать под непривилегированным пользователем образа.
if [ "${MODE}" = "native" ]; then
  WORK="${ROOT}"
  TMP_DIR="$(mktemp -d)"
else
  WORK=/work
  TMP_DIR=".ci-tmp"
fi
FAILED=""

# in_tool PATH — как путь под TMP_DIR виден инструменту (в контейнере или локально)
in_tool() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *) printf '%s/%s' "${WORK}" "$1" ;;
  esac
}

section()  { printf '\n==> %s\n' "$1"; }
passed()   { printf 'PASS: %s\n' "$1"; }
mark_bad() { FAILED="${FAILED} $1"; printf 'FAIL: %s\n' "$1" >&2; }

# run IMAGE 'команда' — от текущего UID (файлы в репозитории не станут root-овыми).
# TRIVY_CACHE_DIR, если задан, пробрасывается отдельным томом: иначе база уязвимостей
# скачивается заново на каждый запуск, и кэшировать её в CI было бы нечего.
run() {
  image="$1"
  shift
  if [ "${MODE}" = "native" ]; then
    sh -c "$*"
  else
    cache_opt=""
    if [ -n "${TRIVY_CACHE_DIR:-}" ]; then
      mkdir -p "${TRIVY_CACHE_DIR}"
      cache_opt="-e TRIVY_CACHE_DIR=/trivy-cache -v ${TRIVY_CACHE_DIR}:/trivy-cache"
    fi
    # shellcheck disable=SC2086  # cache_opt — набор отдельных аргументов docker
    docker run --rm --entrypoint "" -u "$(id -u):$(id -g)" -e HOME=/tmp ${cache_opt} \
      -v "${ROOT}:/work" -w /work "${image}" sh -c "$*"
  fi
}

# run_root IMAGE 'команда' — когда нужен apk add или запись в /etc внутри контейнера
run_root() {
  image="$1"
  shift
  if [ "${MODE}" = "native" ]; then
    sh -c "$*"
  else
    docker run --rm --entrypoint "" -v "${ROOT}:/work" -w /work "${image}" sh -c "$*"
  fi
}

check_terraform() {
  run "${TERRAFORM_IMAGE}" \
    'terraform -chdir=terraform fmt -check -recursive -diff \
     && terraform -chdir=terraform init -backend=false -input=false -no-color >/dev/null \
     && terraform -chdir=terraform validate -no-color'
}

check_tflint() {
  run "${TFLINT_IMAGE}" 'cd terraform && tflint --config=.tflint.hcl --format=compact'
}

# Временный project-directory с пустыми заглушками секретов: проверка не зависит
# от наличия реального .generated (в CI его нет) и не трогает его.
check_compose() {
  pd="${TMP_DIR}/compose"
  rm -rf "${pd}"
  mkdir -p "${pd}/.generated/secrets"
  for s in $(sed -n 's#^[[:space:]]*file: \./\.generated/secrets/##p' docker-compose.yml); do
    : >"${pd}/.generated/secrets/${s}"
  done
  cp .env.example "${pd}/.env.example"
  # Абсолютные пути: однозначно и в контейнере (/work), и в native-режиме.
  w="${WORK}"
  p="$(in_tool "${pd}")"
  run "${DOCKER_CLI_IMAGE}" \
    "set -e; dc() { docker compose --project-directory ${p} --env-file ${p}/.env.example \"\$@\"; }; \
     dc -f ${w}/docker-compose.yml config -q; \
     dc -f ${w}/docker-compose.yml --profile offline --profile tools config -q; \
     dc -f ${w}/docker-compose.yml -f ${w}/docker-compose.minio.yml --profile backup-s3 --profile tools config -q; \
     dc -f ${w}/docker-compose.yml -f ${w}/docker-compose.debug.yml config -q"
}

check_env_keys() {
  mkdir -p "${TMP_DIR}"
  grep -oE '^[A-Z0-9_]+=' .env.example | sort >"${TMP_DIR}/keys.example"
  grep -oE '^[A-Z0-9_]+=' terraform/templates/stack.env.tftpl | sort >"${TMP_DIR}/keys.tftpl"
  if ! diff -u "${TMP_DIR}/keys.example" "${TMP_DIR}/keys.tftpl"; then
    echo "Ключи .env.example и terraform/templates/stack.env.tftpl различаются" >&2
    return 1
  fi
  rc=0
  for key in $(sed 's/=$//' "${TMP_DIR}/keys.example"); do
    case "${key}" in COMPOSE_FILE | COMPOSE_PROFILES) continue ;; esac
    if ! grep -rqF -- "${key}" docker-compose.yml docker-compose.minio.yml docker-compose.debug.yml scripts configs; then
      echo "Переменная ${key} из .env.example нигде не используется" >&2
      rc=1
    fi
  done
  return "${rc}"
}

check_versions() {
  rc=0
  vm_tags=$(grep -hoE 'victoriametrics/(victoria-metrics|vmagent|vmalert|vmbackup|vmrestore):v[0-9.]+' docker-compose.yml \
    | sed 's/.*://' | sort -u)
  if [ "$(printf '%s\n' "${vm_tags}" | grep -c .)" -ne 1 ]; then
    echo "Разные теги VictoriaMetrics-компонентов: ${vm_tags}" >&2
    rc=1
  fi
  if grep -nE '^[[:space:]]*(image|name):[[:space:]]*"?[^[:space:]"]+:latest"?[[:space:]]*$' \
      docker-compose.yml docker-compose.minio.yml docker-compose.debug.yml .gitlab-ci.yml; then
    echo "Найден тег :latest" >&2
    rc=1
  fi
  if grep -nE '^[[:space:]]*image:[[:space:]]*[^:[:space:]]+[[:space:]]*$' \
      docker-compose.yml docker-compose.minio.yml docker-compose.debug.yml; then
    echo "Найден образ без тега" >&2
    rc=1
  fi
  while IFS='=' read -r key value; do
    case "${key}" in '' | \#*) continue ;; esac
    if ! grep -qE "^[[:space:]]+${key}: \"${value}\"" .gitlab-ci.yml; then
      echo ".gitlab-ci.yml: ${key} должен быть \"${value}\" (как в ci/tool-versions.env)" >&2
      rc=1
    fi
  done <ci/tool-versions.env
  for var in VMALERT_IMAGE ALERTMANAGER_IMAGE ALLOY_IMAGE; do
    value=$(sed -n "s/^[[:space:]]*${var}: \"\\(.*\\)\"/\\1/p" .gitlab-ci.yml)
    if [ -z "${value}" ] || ! grep -qF "image: ${value}" docker-compose.yml; then
      echo ".gitlab-ci.yml: ${var}=\"${value}\" не совпадает с docker-compose.yml" >&2
      rc=1
    fi
  done
  vm_tag=$(printf '%s\n' "${vm_tags}" | sed -n '1p')
  if [ "${VMALERT_TOOL_IMAGE#*:}" != "${vm_tag}" ]; then
    echo "VMALERT_TOOL_IMAGE (${VMALERT_TOOL_IMAGE}) должен иметь тег VictoriaMetrics-компонентов (${vm_tag})" >&2
    rc=1
  fi
  if ! grep -qF "nginx-unprivileged:${NGINX_CI_IMAGE#*:}" docker-compose.yml; then
    echo "NGINX_CI_IMAGE (${NGINX_CI_IMAGE}) не совпадает по версии с nginx-unprivileged в docker-compose.yml" >&2
    rc=1
  fi
  return "${rc}"
}

check_yaml() {
  run "${PYTHON_IMAGE}" \
    "command -v yamllint >/dev/null 2>&1 || python -m pip install --quiet --no-cache-dir --user yamllint==${YAMLLINT_VERSION} >/dev/null; \
     export PATH=\"\$HOME/.local/bin:\$PATH\"; \
     yamllint -c .yamllint.yml . \
     && yamllint -d '{extends: default, rules: {document-start: disable, comments: {require-starting-space: false}, line-length: {max: 220, level: warning}}}' \
          cloud-init/user-data.example cloud-init/network-config.example cloud-init/meta-data"
}

check_shell() {
  run "${SHELLCHECK_IMAGE}" \
    'shellcheck -S warning -x scripts/*.sh scripts/lib/common.sh scripts/lib/detection.sh app/initdb/10-roles.sh'
}

# Правила по метрикам (MetricsQL) и по логам (LogsQL, -rule.defaultRuleType=vlogs)
# проверяются тем же бинарём vmalert в режиме -dryRun.
check_vmalert() {
  if [ "${MODE}" = "native" ]; then
    vmalert_bin="${VMALERT_BIN:-$(command -v vmalert-prod || command -v vmalert || echo /vmalert-prod)}"
    "${vmalert_bin}" -rule="${ROOT}/configs/vmalert/rules/*.yml" -dryRun \
      -datasource.url=http://127.0.0.1:8428 -notifier.blackhole \
    && "${vmalert_bin}" -rule="${ROOT}/configs/vmalert/rules-logs/*.yml" -rule.defaultRuleType=vlogs -dryRun \
      -datasource.url=http://127.0.0.1:9428 -notifier.blackhole
  else
    docker run --rm -u "$(id -u):$(id -g)" -v "${ROOT}:/work:ro" "${VMALERT_IMAGE}" \
      -rule='/work/configs/vmalert/rules/*.yml' -dryRun \
      -datasource.url=http://127.0.0.1:8428 -notifier.blackhole \
    && docker run --rm -u "$(id -u):$(id -g)" -v "${ROOT}:/work:ro" "${VMALERT_IMAGE}" \
      -rule='/work/configs/vmalert/rules-logs/*.yml' -rule.defaultRuleType=vlogs -dryRun \
      -datasource.url=http://127.0.0.1:9428 -notifier.blackhole
  fi
}

# Unit-тесты правил: vmalert-tool поднимает временную VictoriaMetrics в контейнере.
check_rules_test() {
  if [ "${MODE}" = "native" ]; then
    tool_bin="${VMALERT_TOOL_BIN:-$(command -v vmalert-tool-prod || command -v vmalert-tool || echo /vmalert-tool-prod)}"
    "${tool_bin}" unittest -files="${ROOT}/tests/vmalert/*.test.yml" \
      -external.url="${RULES_TEST_EXTERNAL_URL}" -disableAlertgroupLabel
  else
    docker run --rm -u "$(id -u):$(id -g)" -v "${ROOT}:/work:ro" "${VMALERT_TOOL_IMAGE}" \
      unittest -files='/work/tests/vmalert/*.test.yml' \
      -external.url="${RULES_TEST_EXTERNAL_URL}" -disableAlertgroupLabel
  fi
}

# Копии конфигов Alertmanager с путями к заглушкам секретов и к шаблонам репозитория.
prepare_am_configs() {
  am_tmp="${TMP_DIR}/alertmanager"
  rm -rf "${am_tmp}"
  mkdir -p "${am_tmp}/secrets"
  printf '%s' 'CHANGE_ME_TELEGRAM_BOT_TOKEN' >"${am_tmp}/secrets/telegram_bot_token"
  printf '%s' '-1001234567890' >"${am_tmp}/secrets/telegram_chat_id"
  am_path="$(in_tool "${am_tmp}")"
  for f in alertmanager.yml alertmanager.offline.yml; do
    sed -e "s#/run/secrets/#${am_path}/secrets/#g" \
        -e "s#/etc/alertmanager/templates/#${WORK}/configs/alertmanager/templates/#g" \
        "configs/alertmanager/${f}" >"${am_tmp}/${f}"
  done
}

check_alertmanager() {
  prepare_am_configs
  run "${ALERTMANAGER_IMAGE}" \
    "amtool check-config ${am_path}/alertmanager.yml ${am_path}/alertmanager.offline.yml"
}

# Тесты маршрутизации: каждая строка tests/alertmanager/routes.txt -> один вызов
# amtool config routes test --verify.receivers (одним прогоном в контейнере).
check_am_routes() {
  prepare_am_configs
  cases="${am_tmp}/routes.sh"
  {
    echo 'set -e; rc=0'
    grep -v '^[[:space:]]*#' tests/alertmanager/routes.txt | grep -v '^[[:space:]]*$' \
      | while IFS=';' read -r cfg expected labels; do
          printf 'if amtool config routes test --config.file=%s/%s --verify.receivers=%s %s >/dev/null; then echo "ok   %s -> %s"; else echo "FAIL %s: %s (ожидалось %s)"; rc=1; fi\n' \
            "${am_path}" "${cfg}" "${expected}" "${labels}" "${cfg}" "${expected}" "${cfg}" "${labels}" "${expected}"
        done
    echo 'exit $rc'
  } >"${cases}"
  run "${ALERTMANAGER_IMAGE}" "sh $(in_tool "${cases}")"
}

# terraform test: только plan, провайдер docker — mock (terraform/tests/*.tftest.hcl).
check_terraform_test() {
  run "${TERRAFORM_IMAGE}" \
    'terraform -chdir=terraform init -backend=false -input=false -no-color >/dev/null \
     && terraform -chdir=terraform test -no-color'
}

check_dashboards() {
  run_root "${ALPINE_IMAGE}" \
    'command -v jq >/dev/null 2>&1 || apk add --no-cache jq >/dev/null; \
     set -e; for f in configs/grafana/dashboards/*/*.json; do jq empty "$f"; echo "ok $f"; done; \
     dup=$(jq -r ".uid" configs/grafana/dashboards/*/*.json | sort | uniq -d); \
     if [ -n "$dup" ]; then echo "duplicate dashboard uid: $dup" >&2; exit 1; fi'
}

# fmt — синтаксис; validate — компоненты, обязательные/неизвестные аргументы
# (тот же --stability.level, что в docker-compose.yml).
check_alloy() {
  if [ "${MODE}" = "native" ]; then
    alloy fmt configs/alloy/config.alloy >/dev/null \
      && alloy validate --stability.level=generally-available configs/alloy/config.alloy
  else
    docker run --rm -u "$(id -u):$(id -g)" -v "${ROOT}:/work:ro" "${ALLOY_IMAGE}" \
      fmt /work/configs/alloy/config.alloy >/dev/null \
    && docker run --rm -u "$(id -u):$(id -g)" -v "${ROOT}:/work:ro" "${ALLOY_IMAGE}" \
      validate --stability.level=generally-available /work/configs/alloy/config.alloy
  fi
}

# docs/LISTINGS.md и таблицы README совпадают с файлами (scripts/readme-sync.sh --check).
check_readme() {
  run_root "${ALPINE_IMAGE}" \
    'command -v bash >/dev/null 2>&1 || apk add --no-cache bash git >/dev/null; \
     git config --global --add safe.directory "$(pwd)" 2>/dev/null || true; \
     bash scripts/readme-sync.sh --check'
}

# Покрытие правил unit-тестами не ниже храповика tests/alert-coverage.min (README 2.9).
check_coverage() {
  run_root "${ALPINE_IMAGE}" \
    'command -v bash >/dev/null 2>&1 || apk add --no-cache bash >/dev/null; \
     bash scripts/alert-coverage.sh --check'
}

# Измерения меток: неограниченные метки (id, path, ip, ...) вне allowlist и новые
# измерения вне ci/label-baseline.txt — до того, как правка уедет на машину.
check_labels() {
  run_root "${ALPINE_IMAGE}" \
    'command -v bash >/dev/null 2>&1 || apk add --no-cache bash >/dev/null; \
     bash scripts/label-lint.sh'
}

# Модель времени обнаружения строгая: job каждого алерта разрешается (транзитивно,
# по обоим scrape-конфигам, иначе — явная запись в ci/detection-jobs.txt), флаги
# vmalert и scrape_interval заданы явно, бюджеты сценариев >= модель + накопление.
check_model() {
  run_root "${ALPINE_IMAGE}" \
    'command -v bash >/dev/null 2>&1 || apk add --no-cache bash >/dev/null; \
     bash scripts/detection-model.sh --check'
}

# Trivy: мисконфигурации Dockerfile/Terraform (HIGH, CRITICAL) и известные
# уязвимости Python-зависимостей demo-app (CRITICAL с доступным исправлением).
# Исключения — только с обоснованием в .trivyignore.
check_trivy() {
  run "${TRIVY_IMAGE}" \
    'cache="${TRIVY_CACHE_DIR:-/tmp/trivy-cache}"; \
     trivy --cache-dir "${cache}" config --quiet --exit-code 1 --severity HIGH,CRITICAL \
       --skip-dirs .ci-tmp --skip-dirs .generated --skip-dirs backups --skip-dirs .trivycache \
       --skip-dirs terraform/.terraform . \
     && trivy --cache-dir "${cache}" fs --quiet --scanners vuln --exit-code 1 --severity CRITICAL \
       --ignore-unfixed app'
}

# gitleaks: секреты в рабочем дереве (или во всей истории, если это git-репозиторий).
# Игнорируемые git файлы с настоящими секретами исключены в .gitleaks.toml.
check_secrets() {
  run "${GITLEAKS_IMAGE}" \
    'if [ -d .git ]; then git config --global --add safe.directory "$(pwd)" 2>/dev/null || true; \
       gitleaks git --no-banner --redact --exit-code 1 .; \
     else gitleaks dir --no-banner --redact --exit-code 1 .; fi'
}

# nginx -t с самоподписанным сертификатом, тестовыми htpasswd/allowlist и
# отрендеренным шаблоном (как это делает entrypoint образа).
check_nginx() {
  run_root "${NGINX_CI_IMAGE}" \
    'set -e
     command -v openssl >/dev/null 2>&1 || apk add --no-cache openssl >/dev/null
     mkdir -p /etc/nginx/tls /etc/nginx/lab /etc/nginx/snippets
     openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 1 \
       -subj "/CN=ci.invalid" -keyout /etc/nginx/tls/lab.key -out /etc/nginx/tls/lab.crt 2>/dev/null
     printf "%s\n" "ci:\$2y\$05\$ci.ci.ci.ci.ci.ci.ci.ci.uK4e0Hn3m6m6m6m6m6m6m6m6m6m6m6" >/etc/nginx/lab/htpasswd
     printf "geo \$lab_allowed {\n    default 0;\n    127.0.0.1/32 1;\n}\n" >/etc/nginx/lab/allowlist.conf
     cp configs/nginx/nginx.conf /etc/nginx/nginx.conf
     cp configs/nginx/snippets/*.conf /etc/nginx/snippets/
     rm -f /etc/nginx/conf.d/*.conf
     LAB_DOMAIN=lab.local NGINX_RATE_LIMIT_RPS=20 \
       envsubst "\${LAB_DOMAIN} \${NGINX_RATE_LIMIT_RPS}" \
       <configs/nginx/templates/lab.conf.template >/etc/nginx/conf.d/lab.conf
     nginx -t'
}

run_check() {
  section "$1"
  if "check_$(printf '%s' "$1" | tr '-' '_')"; then
    passed "$1"
  else
    mark_bad "$1"
  fi
}

ALL_CHECKS="terraform tflint compose env-keys versions yaml shell vmalert alertmanager dashboards alloy nginx readme coverage model labels rules-test am-routes terraform-test trivy secrets"
[ "$#" -eq 0 ] && set -- all
for arg in "$@"; do
  if [ "${arg}" = "all" ]; then
    for c in ${ALL_CHECKS}; do run_check "${c}"; done
  else
    case " ${ALL_CHECKS} " in
      *" ${arg} "*) run_check "${arg}" ;;
      *) echo "Неизвестная проверка: ${arg}. Доступно: all ${ALL_CHECKS}" >&2; exit 2 ;;
    esac
  fi
done

echo
if [ -n "${FAILED}" ]; then
  echo "LINT FAILED:${FAILED}"
  exit 1
fi
echo "LINT OK"
