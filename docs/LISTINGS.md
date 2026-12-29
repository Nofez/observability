# Полные листинги файлов проекта

> Сгенерировано `scripts/readme-sync.sh` из реальных файлов репозитория — 226 файлов, байт-в-байт.
> Не редактируйте вручную: правьте сами файлы и запускайте `./scripts/readme-sync.sh`.
> В `.gitattributes` файл помечен как сгенерированный: в ревью он свёрнут, `git diff` показывает только
> факт изменения (полный дифф — `git diff --text -- docs/LISTINGS.md`). Описание проекта — [README.md](../README.md).

<details>
<summary><code>.env.example</code></summary>

```dotenv
# =============================================================================
# .env.example — эталонный набор переменных Docker Compose.
# Рабочий .env на VM генерирует Terraform (terraform/templates/stack.env.tftpl)
# из terraform.tfvars — ключи в обоих файлах обязаны совпадать (make lint).
# Этот файл также используется CI для `docker compose config`.
# Версии образов закреплены в docker-compose*.yml (единый источник).
# Секретов в .env НЕТ: они в .generated/secrets/* (Docker secrets).
# =============================================================================

# --- Проект Compose ---
STACK_PREFIX=obs
COMPOSE_FILE=docker-compose.yml
COMPOSE_PROFILES=

# --- Окружение / сеть ---
TZ=UTC
LAB_DOMAIN=lab.local
VM_IP=192.168.56.10
EDGE_BIND_IP=192.168.56.10
DOCKER_HOST_GATEWAY_IP=172.17.0.1

# --- Хранение и retention ---
VM_RETENTION=30d
VL_RETENTION=14d
VL_MAX_DISK_USAGE=8GiB
VMAGENT_MAX_DISK_USAGE=1GB
VT_RETENTION=7d
VT_MAX_DISK_USAGE=4GiB

# --- Защита от взрыва кардинальности (vmagent): лимиты уникальных рядов ---
VMAGENT_MAX_HOURLY_SERIES=200000
VMAGENT_MAX_DAILY_SERIES=500000
VMAGENT_SERIES_LIMIT_PER_TARGET=20000

# --- Трейсинг: доля сохраняемых трейсов demo-app (0..1) ---
OTEL_TRACES_SAMPLE_RATIO=1

# --- Алертинг: alertmanager.yml (Telegram) | alertmanager.offline.yml (Mailpit) ---
ALERTMANAGER_CONFIG=alertmanager.yml
ALERT_ENV=lab

# --- Grafana / edge ---
GRAFANA_ADMIN_USER=admin
NGINX_RATE_LIMIT_RPS=20

# --- Демо-нагрузка ---
TRAFFIC_RPS=5
DEMO_APP_VERSION=1.0.0

# --- Бэкапы ---
BACKUP_ROOT=/var/backups/obs-lab
BACKUP_RETENTION_DAYS=7

# --- MinIO (профиль backup-s3) ---
MINIO_ROOT_USER=obs-minio
MINIO_BUCKET=obs-backups
```

</details>

<details>
<summary><code>.gitattributes</code></summary>

```text
# =============================================================================
# .gitattributes — как git и GitHub/GitLab показывают файлы проекта.
# =============================================================================
# Сгенерированный документ со всеми листингами (scripts/readme-sync.sh):
# в ревью свёрнут, `git diff` показывает только факт изменения
# (полный дифф: git diff --text -- docs/LISTINGS.md).
docs/LISTINGS.md linguist-generated=true -diff

# YAML: заголовок ханка диффа показывает сервис Compose, алерт/record, scrape job,
# receiver или тест, к которому относится правка (`@@ ... @@   victoriametrics:`),
# а не случайную строку выше. Регулярное выражение драйвера `yaml` git хранит в
# конфиге, а не здесь: один раз выполните `make git-setup`.
*.yml  diff=yaml
*.yaml diff=yaml

# Скрипты и конфиги — всегда LF (bash и nginx не любят CRLF из Windows-редакторов).
*.sh          text eol=lf
*.alloy       text eol=lf
*.conf        text eol=lf
*.template    text eol=lf
*.tmpl        text eol=lf
Makefile      text eol=lf
```

</details>

<details>
<summary><code>.github/ISSUE_TEMPLATE/alert_or_check.yml</code></summary>

```yaml
name: Новый алерт или проверка
description: Предложить алерт, статическую проверку или закрыть слепую зону
labels: ["enhancement"]
body:
  - type: markdown
    attributes:
      value: |
        Реестр `docs/blind-spots.md` — это и есть
        дорожная карта проекта: строки ❌ и ⚠️ ждут, чтобы их закрыли.
  - type: textarea
    id: failure_mode
    attributes:
      label: Какой режим отказа не виден
      description: Что должно сломаться, чтобы это понадобилось
    validations:
      required: true
  - type: input
    id: registry_row
    attributes:
      label: Строка в реестре слепых зон
      description: Если это уже известная строка — процитируйте её, иначе напишите «новая»
      placeholder: "Healthcheck падает, процесс жив | ❌"
  - type: textarea
    id: signal
    attributes:
      label: По какому сигналу это видно
      description: Метрика, запрос LogsQL, поле лога. Если метрики нет — так и напишите.
      render: text
  - type: checkboxes
    id: cost
    attributes:
      label: Что правка за собой потянет
      description: Чеклист из CONTRIBUTING.md — отметьте, что уже продумано
      options:
        - label: Выражение, из которого выводится job (иначе — запись в `ci/detection-jobs.txt`)
        - label: Runbook `docs/runbooks/<Алерт>.md`
        - label: Unit-тест (и не на `time()` — см. CONTRIBUTING.md)
        - label: Новых измерений меток не добавляет, либо они обоснованы
```

</details>

<details>
<summary><code>.github/ISSUE_TEMPLATE/bug_report.yml</code></summary>

```yaml
name: Баг
description: Что-то не работает — проверка, скрипт, развёртывание, алерт
labels: ["bug"]
body:
  - type: markdown
    attributes:
      value: |
        Если дело касается секретов или доступа к служебным UI — не пишите
        подробности здесь: заведите приватный advisory через вкладку Security
        (порядок описан в файле SECURITY.md в корне репозитория).
  - type: input
    id: version
    attributes:
      label: Версия стенда
      description: Из CHANGELOG.md или `git describe --tags`
      placeholder: "v1.4.1"
    validations:
      required: true
  - type: dropdown
    id: stage
    attributes:
      label: На каком шаге
      options:
        - make lint / make test (статические проверки)
        - make bootstrap (первичная настройка VM)
        - make apply (Terraform)
        - make up / make sync (запуск стека)
        - make verify (проверка работоспособности)
        - chaos-сценарий или замер времени обнаружения
        - алерт не сработал или сработал не так
        - бэкап, восстановление, DR
        - другое
    validations:
      required: true
  - type: textarea
    id: what
    attributes:
      label: Что произошло и чего вы ждали
    validations:
      required: true
  - type: textarea
    id: output
    attributes:
      label: Вывод команды
      description: Целиком, не скриншотом. Пароли и токены замените на XXX.
      render: text
  - type: textarea
    id: env
    attributes:
      label: Окружение
      description: ОС хоста, гипервизор, ресурсы VM, версии Docker и Terraform
      placeholder: |
        Хост: Windows 11 + WSL2 (Ubuntu 24.04)
        Гипервизор: VirtualBox 7.1, VM 4 vCPU / 8 ГБ / 60 ГБ
        VM: Ubuntu Server 24.04, Docker 29.x, Compose v2.x
        Terraform 1.12.2
      render: text
    validations:
      required: true
  - type: checkboxes
    id: checked
    attributes:
      label: Перед отправкой
      options:
        - label: Прогнал `make doctor` и приложил вывод, если проблема на этапе развёртывания
        - label: Посмотрел runbook алерта в `docs/runbooks/`, если дело в алерте
        - label: Проверил, нет ли этого режима отказа в `docs/blind-spots.md` как известного
```

</details>

<details>
<summary><code>.github/ISSUE_TEMPLATE/config.yml</code></summary>

```yaml
# ВНИМАНИЕ: замените Nofez/observability-lab на свой путь после создания репозитория,
# иначе обе ссылки будут вести в никуда. Больше нигде в проекте плейсхолдеров нет.
blank_issues_enabled: true
contact_links:
  - name: Уязвимость или утечка секрета
    url: https://github.com/Nofez/observability-lab/security/advisories/new
    about: Приватный канал. Не описывайте такое в публичном issue — см. SECURITY.md.
  - name: Вопрос «как это устроено»
    url: https://github.com/Nofez/observability-lab/discussions
    about: Сначала посмотрите README (архитектура — раздел 2) и docs/adr/ — почему сделано так.
```

</details>

<details>
<summary><code>.github/PULL_REQUEST_TEMPLATE.md</code></summary>

```markdown
## Что меняется и зачем

<!-- Одна-две фразы. Если правка закрывает строку реестра слепых зон — процитируйте её. -->

## Чем проверено

<!-- Прямо: что запускали, а что нет. «Не запускал — нет Docker» тоже нормальный ответ. -->

- [ ] `make lint` — зелёный
- [ ] `make test` — зелёный
- [ ] Прогонял на живом стенде: <!-- какие make-цели, или «нет» -->

## Инварианты проекта

<!-- Вычеркните неприменимые строки, не оставляйте неотмеченными просто так. -->

- [ ] `./scripts/readme-sync.sh` прогнан, генерируемые таблицы и числа в одном коммите с причиной
- [ ] Новый алерт: правило + runbook 1:1 + unit-тест + `runbook_url`
- [ ] Алерт со старшей severity `critical` имеет позитивный unit-тест (инвариант `make lint`)
- [ ] Храповик `tests/alert-coverage.min` поднят, если покрытие выросло
- [ ] Модель обнаружения выводит job, либо он описан в `ci/detection-jobs.txt` с причиной
- [ ] Новые измерения меток проведены через `ci/label-baseline.txt`
- [ ] Бюджет нового сценария ≥ граница модели + накопление окна
- [ ] `docs/blind-spots.md` обновлён: строка переведена в ✅ с указанием, чем проверено
- [ ] Версии: один тег у компонентов VictoriaMetrics, `ci/tool-versions.env` согласован с CI

## Документация

- [ ] Примеры вывода, которые я не запускал, помечены как ожидаемые — граница «проверено / прочитано» не размыта
- [ ] Архитектурное решение оформлено ADR в `docs/adr/`, если оно есть
```

</details>

<details>
<summary><code>.github/workflows/ci.yml</code></summary>

```yaml
# =============================================================================
# .github/workflows/ci.yml — те же проверки, что `make lint` и `.gitlab-ci.yml`,
# на раннерах GitHub. Стадии и их состав повторяют GitLab-пайплайн один в один:
# static -> config -> test -> security (README 12).
#
# Почему LINT_MODE=docker, а не `container:` у job'ов, как в GitLab. Для job'а с
# `container:` раннер подкладывает внутрь собственный Node, слинкованный с glibc;
# в alpine- и distroless-образах (а это здесь shellcheck, nginx, alpine, vmalert,
# vmalert-tool, alloy) он не запускается, и actions/checkout падает ещё до первой
# команды. Поэтому job выполняется на обычном ubuntu-latest, а scripts/lint.sh сам
# поднимает нужный образ — тот же путь кода, что у `make lint` на машине разработчика.
# Версии инструментов — ci/tool-versions.env, образы стека — docker-compose.yml.
# =============================================================================
name: CI

on:
  push:
    branches:
      - "**"
    tags:
      - "v*"
  pull_request:
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}

env:
  LINT_MODE: docker

jobs:
  static:
    name: static / ${{ matrix.name }}
    runs-on: ubuntu-latest
    timeout-minutes: 15
    strategy:
      fail-fast: false
      matrix:
        include:
          - name: terraform
            checks: terraform
          - name: tflint
            checks: tflint
          - name: yamllint
            checks: yaml
          - name: shellcheck
            checks: shell
          - name: versions
            checks: versions env-keys
          - name: readme
            checks: readme
          - name: measurement
            checks: coverage model labels
    steps:
      - uses: actions/checkout@v4
      # terraform init -backend=false тянет провайдеров: кэшируем по lock-файлу.
      - name: Кэш провайдеров Terraform
        if: matrix.name == 'terraform'
        uses: actions/cache@v4
        with:
          path: terraform/.terraform/providers
          key: tf-providers-${{ hashFiles('terraform/.terraform.lock.hcl') }}
          restore-keys: tf-providers-
      - name: lint.sh ${{ matrix.checks }}
        run: sh scripts/lint.sh ${{ matrix.checks }}

  config:
    name: config / ${{ matrix.name }}
    runs-on: ubuntu-latest
    timeout-minutes: 15
    needs: static
    strategy:
      fail-fast: false
      matrix:
        include:
          - name: compose
            checks: compose
          - name: vmalert
            checks: vmalert
          - name: alertmanager
            checks: alertmanager
          - name: dashboards
            checks: dashboards
          - name: alloy
            checks: alloy
          - name: nginx
            checks: nginx
    steps:
      - uses: actions/checkout@v4
      - name: lint.sh ${{ matrix.checks }}
        run: sh scripts/lint.sh ${{ matrix.checks }}

  test:
    name: test / ${{ matrix.name }}
    runs-on: ubuntu-latest
    timeout-minutes: 20
    needs: config
    strategy:
      fail-fast: false
      matrix:
        include:
          - name: rules-test
            checks: rules-test
          - name: am-routes
            checks: am-routes
          - name: terraform-test
            checks: terraform-test
    steps:
      - uses: actions/checkout@v4
      - name: Кэш провайдеров Terraform
        if: matrix.name == 'terraform-test'
        uses: actions/cache@v4
        with:
          path: terraform/.terraform/providers
          key: tf-providers-${{ hashFiles('terraform/.terraform.lock.hcl') }}
          restore-keys: tf-providers-
      - name: lint.sh ${{ matrix.checks }}
        run: sh scripts/lint.sh ${{ matrix.checks }}

  security:
    name: security / ${{ matrix.name }}
    runs-on: ubuntu-latest
    timeout-minutes: 20
    needs: test
    strategy:
      fail-fast: false
      matrix:
        include:
          - name: trivy
            checks: trivy
          - name: gitleaks
            checks: secrets
    steps:
      # gitleaks ищет секрет и в удалённых коммитах — нужна вся история.
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - name: Кэш базы уязвимостей Trivy
        if: matrix.name == 'trivy'
        uses: actions/cache@v4
        with:
          path: .trivycache
          key: trivy-db-${{ github.run_id }}
          restore-keys: trivy-db-
      - name: lint.sh ${{ matrix.checks }}
        env:
          TRIVY_CACHE_DIR: ${{ github.workspace }}/.trivycache
        run: sh scripts/lint.sh ${{ matrix.checks }}

  # Единый статус для branch protection: один required check вместо восемнадцати.
  ci:
    name: CI
    runs-on: ubuntu-latest
    needs: [static, config, test, security]
    if: always()
    steps:
      - name: Итог стадий
        run: |
          printf 'static=%s config=%s test=%s security=%s\n' \
            '${{ needs.static.result }}' '${{ needs.config.result }}' \
            '${{ needs.test.result }}' '${{ needs.security.result }}'
          [ '${{ needs.static.result }}'   = success ] || exit 1
          [ '${{ needs.config.result }}'   = success ] || exit 1
          [ '${{ needs.test.result }}'     = success ] || exit 1
          [ '${{ needs.security.result }}' = success ] || exit 1
```

</details>

<details>
<summary><code>.gitignore</code></summary>

```gitignore
# --- Сгенерировано Terraform: секреты, TLS (в т.ч. ключ CA), .env ---
.generated/
.env
make.env

# --- Terraform (lock-файл .terraform.lock.hcl КОММИТИТСЯ) ---
terraform/.terraform/
terraform/*.tfstate
terraform/*.tfstate.*
terraform/*.tfplan
terraform/terraform.tfvars
terraform/crash.log
terraform/.terraform.tfstate.lock.info

# --- Бэкапы, выгруженные на хост (make backup-pull / backup-host-secrets) ---
backups/

# --- Community-дашборды grafana.com (скачиваются make dashboards; lock коммитится) ---
configs/grafana/dashboards/Community/*.json

# --- Временные файлы проверок / кэш сканеров ---
.ci-tmp/
.trivycache/

# --- Python / редакторы / ОС ---
__pycache__/
*.pyc
*.swp
.idea/
.vscode/
.DS_Store
```

</details>

<details>
<summary><code>.gitlab-ci.yml</code></summary>

```yaml
# =============================================================================
# .gitlab-ci.yml — статические проверки, тесты и проверки безопасности
# (без деплоя и без доступа к VM). Каждый job запускает тот же scripts/lint.sh,
# что и `make lint` / `make test`, но в режиме LINT_MODE=native внутри образа
# нужного инструмента (DinD не требуется).
# Версии инструментов = ci/tool-versions.env; образы стека = docker-compose.yml
# (согласованность проверяет job "versions").
# Локальный аналог всего пайплайна: make lint
# =============================================================================
stages:
  - static
  - config
  - test
  - security

variables:
  LINT_MODE: "native"
  TERRAFORM_IMAGE: "hashicorp/terraform:1.12.2"
  TFLINT_IMAGE: "ghcr.io/terraform-linters/tflint:v0.58.0"
  SHELLCHECK_IMAGE: "koalaman/shellcheck-alpine:v0.11.0"
  PYTHON_IMAGE: "python:3.12.11-slim-bookworm"
  YAMLLINT_VERSION: "1.37.1"
  DOCKER_CLI_IMAGE: "docker:28.3.3-cli"
  ALPINE_IMAGE: "alpine:3.22.2"
  NGINX_CI_IMAGE: "nginx:1.30.6-alpine"
  VMALERT_TOOL_IMAGE: "victoriametrics/vmalert-tool:v1.158.0"
  TRIVY_IMAGE: "aquasec/trivy:0.77.0"
  GITLEAKS_IMAGE: "ghcr.io/gitleaks/gitleaks:v8.30.1"
  VMALERT_IMAGE: "victoriametrics/vmalert:v1.158.0"
  ALERTMANAGER_IMAGE: "prom/alertmanager:v0.35.1"
  ALLOY_IMAGE: "grafana/alloy:v1.22.0"

workflow:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS
      when: never
    - if: $CI_COMMIT_BRANCH
    - if: $CI_COMMIT_TAG

default:
  interruptible: true
  retry:
    max: 1
    when:
      - runner_system_failure
      - stuck_or_timeout_failure

# ----------------------------- static ----------------------------------------
terraform:
  stage: static
  image:
    name: ${TERRAFORM_IMAGE}
    entrypoint: [""]
  cache:
    key: terraform-providers
    paths:
      - terraform/.terraform/providers/
  script:
    - sh scripts/lint.sh terraform

tflint:
  stage: static
  image:
    name: ${TFLINT_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh tflint

yamllint:
  stage: static
  image: ${PYTHON_IMAGE}
  script:
    - python -m pip install --quiet --no-cache-dir "yamllint==${YAMLLINT_VERSION}"
    - sh scripts/lint.sh yaml

shellcheck:
  stage: static
  image:
    name: ${SHELLCHECK_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh shell

versions:
  stage: static
  image: ${ALPINE_IMAGE}
  script:
    - sh scripts/lint.sh versions env-keys

# docs/LISTINGS.md и таблицы README совпадают с файлами (scripts/readme-sync.sh --check)
readme:
  stage: static
  image: ${ALPINE_IMAGE}
  script:
    - apk add --no-cache bash git >/dev/null
    - sh scripts/lint.sh readme

# Покрытие правил тестами (храповик), строгая модель обнаружения и бюджеты сценариев,
# измерения меток против baseline (статический бюджет кардинальности)
measurement:
  stage: static
  image: ${ALPINE_IMAGE}
  script:
    - apk add --no-cache bash >/dev/null
    - sh scripts/lint.sh coverage model labels

# ----------------------------- config ----------------------------------------
compose:
  stage: config
  image:
    name: ${DOCKER_CLI_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh compose

vmalert:
  stage: config
  image:
    name: ${VMALERT_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh vmalert

alertmanager:
  stage: config
  image:
    name: ${ALERTMANAGER_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh alertmanager

dashboards:
  stage: config
  image: ${ALPINE_IMAGE}
  script:
    - apk add --no-cache jq
    - sh scripts/lint.sh dashboards

alloy:
  stage: config
  image:
    name: ${ALLOY_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh alloy

nginx:
  stage: config
  image:
    name: ${NGINX_CI_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh nginx

# ----------------------------- test ------------------------------------------
# Unit-тесты правил vmalert (tests/vmalert/*.test.yml): временная VictoriaMetrics.
rules-test:
  stage: test
  image:
    name: ${VMALERT_TOOL_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh rules-test

# Маршрутизация Alertmanager (tests/alertmanager/routes.txt).
am-routes:
  stage: test
  image:
    name: ${ALERTMANAGER_IMAGE}
    entrypoint: [""]
  script:
    - sh scripts/lint.sh am-routes

# terraform test (terraform/tests/*.tftest.hcl): только plan, docker — mock_provider.
terraform-test:
  stage: test
  image:
    name: ${TERRAFORM_IMAGE}
    entrypoint: [""]
  cache:
    key: terraform-providers
    paths:
      - terraform/.terraform/providers/
  script:
    - sh scripts/lint.sh terraform-test

# ----------------------------- security --------------------------------------
trivy:
  stage: security
  image:
    name: ${TRIVY_IMAGE}
    entrypoint: [""]
  cache:
    key: trivy-db
    paths:
      - .trivycache/
  variables:
    TRIVY_CACHE_DIR: "${CI_PROJECT_DIR}/.trivycache"
  script:
    - sh scripts/lint.sh trivy

# Полная история нужна, чтобы найти секрет, удалённый в одном из прошлых коммитов.
gitleaks:
  stage: security
  image:
    name: ${GITLEAKS_IMAGE}
    entrypoint: [""]
  variables:
    GIT_DEPTH: "0"
  script:
    - sh scripts/lint.sh secrets
```

</details>

<details>
<summary><code>.gitleaks.toml</code></summary>

```toml
# =============================================================================
# .gitleaks.toml — поиск секретов (make lint -> scripts/lint.sh secrets, CI job gitleaks).
# Базовые правила gitleaks + исключения стенда. Каждое исключение обосновано:
# расширять список можно только так же — с описанием, почему это НЕ секрет.
# Точечно подавить строку: комментарий "gitleaks:allow" в конце строки.
# =============================================================================
title = "observability-lab"

[extend]
useDefault = true

# Файлы вне git (.gitignore), где настоящие секреты живут по замыслу:
# их генерирует Terraform или заполняет пользователь. В режиме `gitleaks git`
# (CI) этих файлов нет вовсе; в режиме `gitleaks dir` (локально) — пропускаются.
[[allowlists]]
description = "Сгенерированные и пользовательские файлы вне git"
paths = [
  '''(^|/)\.generated/''',
  '''(^|/)terraform/\.terraform/''',
  '''(^|/)terraform/[^/]*\.tfstate''',
  '''(^|/)terraform/terraform\.tfvars$''',
  '''(^|/)backups/''',
  '''(^|/)\.ci-tmp/''',
  '''(^|/)\.trivycache/''',
  '''(^|/)make\.env$''',
  '''(^|/)\.env$''',
]

# Значения, похожие на секрет только формально: плейсхолдеры примеров, ссылки
# Terraform на ресурсы и пути к Docker secrets (сами секреты в репозиторий не попадают).
[[allowlists]]
description = "Плейсхолдеры, ссылки Terraform и пути к файлам секретов"
regexTarget = "secret"
regexes = [
  '''CHANGE_ME[A-Z0-9_]*''',
  '''^(random_password|var|local|tls_[a-z_]+|local_[a-z_]+|local_sensitive_file)\.[a-zA-Z0-9_.\[\]"]+$''',
  '''^/run/secrets/[a-z_]+$''',
  '''^\./\.generated/secrets/[a-z_]+$''',
]
```

</details>

<details>
<summary><code>.gitleaksignore</code></summary>

```text
# Намеренно неверный пароль учебной атаки (chaos basic-auth) в исходном коммите
dac8d41eb35ed613e1ec4362a6b3b51bd87fd5fe:scripts/chaos-test.sh:curl-auth-user:243
```

</details>

<details>
<summary><code>.pre-commit-config.yaml</code></summary>

```yaml
# =============================================================================
# .pre-commit-config.yaml — быстрые проверки перед коммитом.
#   pip install pre-commit && pre-commit install      (один раз, [HOST])
#   pre-commit run --all-files                         (вручную по всему репозиторию)
# Тяжёлые проверки (compose, vmalert, alloy, nginx, тесты правил, trivy) —
# make lint / make test и GitLab CI. Версии хуков обновляет Renovate (renovate.json).
# =============================================================================
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v6.0.0
    hooks:
      # docs/LISTINGS.md — листинги байт-в-байт, README.md — генерируемые таблицы:
      # их правит только readme-sync.sh.
      - id: trailing-whitespace
        exclude: ^(README\.md|docs/LISTINGS\.md)$
      - id: end-of-file-fixer
        exclude: ^(README\.md|docs/LISTINGS\.md)$
      - id: check-yaml
      - id: check-json
      - id: check-merge-conflict
      - id: check-executables-have-shebangs
      - id: check-shebang-scripts-are-executable
      - id: detect-private-key
      - id: check-added-large-files
        args: ["--maxkb=1536"]

  - repo: https://github.com/shellcheck-py/shellcheck-py
    rev: v0.11.0.1
    hooks:
      - id: shellcheck
        args: ["-S", "warning", "-x"]

  - repo: https://github.com/adrienverge/yamllint
    rev: v1.37.1
    hooks:
      - id: yamllint
        args: ["-c", ".yamllint.yml"]
        exclude: ^cloud-init/

  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.30.1
    hooks:
      - id: gitleaks

  - repo: local
    hooks:
      - id: terraform-fmt
        name: terraform fmt -check
        entry: terraform -chdir=terraform fmt -check -recursive
        language: system
        files: ^terraform/
        pass_filenames: false
      - id: readme-sync
        name: README.md синхронизирован с файлами
        entry: ./scripts/readme-sync.sh --check
        language: system
        pass_filenames: false
        always_run: true
```

</details>

<details>
<summary><code>.yamllint.yml</code></summary>

```yaml
# yamllint: базовые правила + послабления под docker-compose/конфиги стека.
extends: default

yaml-files:
  - "*.yml"
  - "*.yaml"
  - ".yamllint.yml"

ignore: |
  terraform/.terraform/
  .ci-tmp/
  .trivycache/
  backups/

rules:
  document-start: disable
  line-length:
    max: 220
    level: warning
  comments:
    min-spaces-from-content: 1
  comments-indentation: disable
  truthy:
    allowed-values: ["true", "false"]
    check-keys: false
  indentation:
    spaces: 2
    indent-sequences: true
```

</details>

<details>
<summary><code>CHANGELOG.md</code></summary>

```markdown
# Changelog

Формат — [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/), версии — [SemVer](https://semver.org/lang/ru/).
Все версии написаны и сверены статически, **без запуска** (см. README, раздел 13).

## [1.4.0] — 2026-12-20

Ответ на ревью 1.3.0: стенд, который умер целиком, теперь может об этом рассказать, а модель времени обнаружения
больше не берёт ни одного умолчания молча. Исправлялись классы ошибок, а не отдельные случаи.

### Исправлено

- **Модель обнаружения занижала S двум алертам**: `ContainerMemoryNearLimit` читает cAdvisor (30 с) через recording
  rule — граница 8 мин, а не 7m45s; `VMAgentDown` живёт на независимом scrape `configs/victoriametrics/scrape.yml` с
  глобальными 30 с — 3m40s. Причина — молчаливые умолчания; исправлен класс (см. «Изменено»).
- `scripts/vm-bootstrap.sh`: проверка swap `swapon --show | grep -q .` под `pipefail` могла вернуть 141 (SIGPIPE) на
  включённом swap — теперь `[[ -n "$(swapon --show --noheadings)" ]]`. Тот же класс — ранний выход читателя в
  конвейере — убран в `backup-verify.sh`, `grafana-rbac.sh`, `lint.sh` и `readme-sync.sh` (`awk … exit` по файлу,
  `$(…)` вместо `| head`/`| grep -q`).
- README, раздел 1: «≈ 65 alerting rules» устарело — числа в прозе README, `docs/blind-spots.md` и
  `docs/first-run.md` теперь считает `readme-sync.sh` (`<!--n:ключ-->`), `--check` ловит расхождение.
- `vmalert`: `-rule.evalDelay=30s` задан явно, а не берётся из апстрима — на нём стоит модель.
- README обещал, что токен Telegram можно задать через `TF_VAR_telegram_bot_token` вместо строки в tfvars, но строка,
  скопированная из примера, **перекрывает** переменную окружения (порядок приоритетов Terraform) — токен молча
  оставался `CHANGE_ME`. Текст исправлен, `make doctor` предупреждает о конфликте для `telegram_*` и `deadman_url`,
  а пример `deadman_url` в `terraform.tfvars.example` закомментирован.

### Добавлено

- **Внешний dead man's switch** (opt-in, ADR-0012, README 10.2): `scripts/deadman-ping.sh` по таймеру
  `systemd/obs-deadman.{service,timer}` раз в минуту проверяет в Alertmanager `Watchdog`, `LogsWatchdog` и отсутствие
  `AlertmanagerNotificationsFailing`, пингует внешний сервис (healthchecks.io, Better Stack), при беде шлёт `/fail` с
  причиной. Переменная Terraform `deadman_url` (sensitive, пусто — выключено), цели `make deadman-install`,
  `deadman-check`, `deadman-test`, textfile-метрики `obs_deadman_*`, алерт `DeadManSwitchPingFailing`, WARN в
  `make verify` и `make doctor`. Закрывает шесть строк реестра слепых зон.
- **Копии бэкапов вне VM** (README 8.6): `make backup-offsite` — pull, проверка `SHA256SUMS` уже на хосте, ротация
  (`OFFSITE_KEEP`), отметка на VM (`obs_backup_offsite_*`) только после успешной проверки; `make
  backup-offsite-schedule` — systemd --user, launchd или строка cron; алерт `BackupOffsiteTooOld` (RPO при потере VM
  > 50 ч).
- **Четыре дешёвых алерта из реестра слепых зон**: `HostInodesLow`, `HostRootFilesystemReadOnly` (critical),
  по логам — `SSHLoginFromPublicAddress`, `SudoAuthFailure`; пятый — `EdgeBasicAuthBruteForce` (401 по `remote_addr`)
  с chaos-сценарием `make chaos-basic-auth` и строкой в `tests/e2e/scenarios.txt`.
- **Unit-тесты**: последний critical без теста (`VMAlertNotifierErrors`) и три партии warning/info — 30 новых кейсов
  (ожидаемых алертов в тестах — 69 вместо 40), покрытие unit-тестами с 51 % до 81 % при 83 алертах вместо 76;
  храповик `tests/alert-coverage.min` поднят до 81. Без unit-теста остались 13 алертов: по логам (vmalert-tool не
  умеет VictoriaLogs) и на `time()`.
- **Инвариант critical** в `scripts/alert-coverage.sh --check`: у каждого алерта со старшей severity critical
  (включая двухуровневые warning/critical) должен быть позитивный unit-тест — первый же critical без теста роняет
  `make lint`. Severity алерта в отчётах покрытия — старшая из его правил, а не первая встреченная.
- `ci/detection-jobs.txt` — явные job для правил, где модель не выводит его из выражения, с причиной.
- `terraform test`: `rejects_plain_http_deadman_url`, проверка, что switch по умолчанию выключен.
- ADR-0012 (внешний dead man's switch).
- README 9.18: метка `exported_<имя>` в алерте — конфликт метки правила с меткой ряда при разных значениях (так
  vmalert сохраняет исходное значение); тест `VMAlertConfigReloadFailed` для vmalert-logs ожидает её явно, а
  `DeadManSwitchPingFailing` своей метки `service` не задаёт.

### Изменено

- **Строгий режим модели обнаружения** (`scripts/detection-model.sh`, проверка `model` в `make lint` вместо
  `budgets`): S — транзитивно через recording rules по обоим scrape-конфигам; отсутствие `-rule.evalDelay`,
  `-evaluationInterval` или `global.scrape_interval` — ошибка; правило без выводимого job — ошибка, пока оно не
  описано в `ci/detection-jobs.txt`; в `or` — самая быстрая ветвь, в ветви — самая медленная, правая часть `unless`
  не участвует.
- **Бюджет сценария — потолок, а не пол**: `tests/e2e/scenarios.txt` получил поле «накопление окна» при силе
  инъекции сценария; проверка требует «граница без окна + накопление ≤ бюджет» и «накопление ≤ W» (формат —
  пять полей через `;`, сигнал — пятое).
- `docs/first-run.md`: `make lint`/`make test` до развёртывания — чтобы отделить ошибки конфигурации от ошибок
  развёртывания; `chaos-app-down` — самая дешёвая проверка всей цепочки; ручные проверки путей `-healthcheck` и
  того, как быстро Alertmanager забывает `Watchdog`; таблица «модель против замера» генерируется.
- `docs/blind-spots.md`: сводка считается по таблице; новые и переведённые строки (см. «Добавлено»); граница
  `ContainerMemoryNearLimit` — 8 мин; строка `vmagent`.
- `make doctor` — раздел 6 «Страховки вне VM»; `make verify` — статус dead man's switch и допущения для новых правил.

### Обновление с 1.3.0

1. `[HOST]` `make lint` и `make test` — проверка называется `model` (была `budgets`), формат `tests/e2e/scenarios.txt`
   — пять полей; свои сценарии допишите полем накопления (0, если порог пересекается сразу).
2. `[HOST]` `make apply` (новый файл секрета `deadman_url`, пустой по умолчанию), `make sync && make up` — новые
   правила и `-rule.evalDelay=30s` у vmalert.
3. `[HOST]` Dead man's switch (по желанию): проверка во внешнем сервисе (period 1 min, grace 5 min, канал — не тот же
   Telegram), `export TF_VAR_deadman_url=…`, `make apply`, `make deadman-install`, `make deadman-test`.
4. `[HOST]` `make backup-offsite`, затем `make backup-offsite-schedule`.

## [1.3.0] — 2026-12-20

Наблюдаемость, которая измеряет себя: стенд выдаёт числа, которые можно опровергнуть (README 2.9, ADR-0010).

### Добавлено

- **Модель времени обнаружения** `scripts/detection-model.sh` (`make detection-model`): для каждого алерта — верхняя
  граница задержки от сбоя до уведомления, разложенная по ручкам: scrape_interval (S), слои recording rules (R),
  `-rule.evalDelay` (D), такт группы (G), окно выражения (W), `for` (F), `group_wait` (N). Таблица генерируется в
  README 2.9; граница по каждому правилу — в таблице алертов раздела 15.
- **Замер времени обнаружения** `scripts/lib/detection.sh`: каждый chaos-сценарий фиксирует момент инъекции и
  отметки «сигнал в TSDB → pending → firing → уведомление» по часам VM, сравнивает этапы с моделью и итог — с
  бюджетом из `tests/e2e/scenarios.txt`; журнал на VM, `make detection-report`, textfile-метрики
  `obs_detection_*`, алерты `DetectionLatencyBudgetExceeded` и `DetectionScenarioMissed`, SLI
  `obs:detection_runs_within_budget:ratio_30d` против цели 90 %.
- **Покрытие правил алертинга** `scripts/alert-coverage.sh` (`make coverage`): уровни none / unit / e2e, порог-храповик
  `tests/alert-coverage.min` (проверка `coverage` в `make lint` и CI), метрики `obs_alert_coverage*` (пишет `make up`),
  алерт `AlertCoverageBelowThreshold`, отчёт «кладбище алертов» `make alert-graveyard`.
- **24 новых unit-теста правил** (`tests/vmalert/{app,host,selfmon}.test.yml`, новые `postgres`, `containers`,
  `blackbox`, `measurement`): покрытие unit-тестами с 16 % до 51 % алертов.
- Проверка `budgets` в `make lint`: бюджет сценария не может быть меньше модели — изменение ручки становится
  регрессионным тестом.
- `make verify`, раздел 9 «Допущения»: метрики, без которых правила молча мертвы (`pg_stat_activity_max_tx_duration`,
  `scrape_series_*`, `otelcol_exporter_*`, `node_filesystem_readonly`, …), и формат API Mailpit — WARN вместо догадки.
- `docs/blind-spots.md` — реестр слепых зон: 55 режимов отказа, чем и за сколько обнаруживается каждый и что стенд
  не видит (главное — цепочка доставки алертов без внешнего dead man's switch).
- `docs/first-run.md` — протокол первого живого запуска: порядок, ручные проверки допущений, «модель против замера»,
  шаблон журнала.
- **Статический бюджет кардинальности** `scripts/label-lint.sh` (проверка `labels` в `make lint` и CI): метки с
  неограниченным доменом (`id`, `path`, `ip`, `request_id`, `trace_id`, …) в метриках приложения, целях vmagent,
  правилах и потоках Alloy запрещены вне `ci/label-allowlist.txt`; каждое новое измерение (источник + метка) против
  `ci/label-baseline.txt` попадает в дифф и требует ревью домена значений.
- CI-job `measurement` (стадия `static`): `coverage`, `budgets`, `labels`.
- ADR-0010 (измеряемая наблюдаемость), ADR-0011 (листинги вне README).

### Обновление с 1.2.0

1. `[HOST]` `make sync && make up` — новые правила (`obs-selfmon-measurement`), метрики покрытия в textfile.
2. `[HOST]` `make lint` (новые проверки `coverage`, `budgets`, `labels`), `make test` (8 файлов тестов).
3. `[HOST]` `make chaos-alert`, затем остальные сценарии — первые замеры; `make detection-report`.

### Изменено

- **Длительности chaos-сценариев выведены из модели**: модель показала, что `HostHighCpuUsage` при 100 % CPU
  срабатывает через ~12 минут (rate по окну 5m + `for: 5m` + слой записи + evalDelay), а `chaos-cpu` держал нагрузку
  7 минут — алерт не мог успеть. По умолчанию теперь: cpu 840 с, disk 540 с, errors 420 с, latency 600 с.
- В метриках замеров метка алерта — `alert`, а не `alertname`: её vmalert перезаписывает именем правила.

## [1.2.0] — 2026-12-20

### Добавлено

- **Защита от взрыва кардинальности** (README 2.8): лимиты vmagent `-remoteWrite.maxHourlySeries`,
  `-remoteWrite.maxDailySeries`, `-promscrape.seriesLimitPerTarget` и `series_limit: 2000` для demo-app;
  переменные `vmagent_max_hourly_series`, `vmagent_max_daily_series`, `vmagent_series_limit_per_target`
  (Terraform, `.env`); алерты `ScrapeTargetSeriesLimitExceeded`, `ScrapeTargetSeriesNearLimit`,
  `VMAgentSeriesLimitDropping`, `VMAgentSeriesLimitNearlyReached` с runbooks и unit-тестами.
- Сценарий `make chaos-cardinality` (Chaos 7): режим demo-app `POST /admin/chaos/cardinality` отдаёт N синтетических
  рядов `app_chaos_cardinality_series{series_id}` на время; после сценария vmagent перезапускается (сброс лимитера).
- terraform test `rejects_tiny_series_limit`.
- `.gitattributes`: `docs/LISTINGS.md` помечен как сгенерированный (свёрнут в ревью, `-diff`), драйвер `diff=yaml`
  для `*.yml`; `make git-setup` настраивает заголовки ханков (ближайший сервис / алерт / job).
- `make verify`: проверка, что файл зоны `TZ` виден внутри Alertmanager (иначе тихие часы молча считаются в UTC).

### Изменено

- **Листинги файлов вынесены из README в `docs/LISTINGS.md`** (генерирует `readme-sync.sh`): README — с 873 КБ до
  ~180 КБ, правка кода больше не раздувает его дифф. Генерируемые таблицы (файлы, сервисы, алерты и runbooks, тесты,
  цели, переменные) остались в README; разделы README собираются по общему механизму маркеров `BEGIN/END:<ИМЯ>`.
- CI: shellcheck 0.10.0 → 0.11.0 — та же версия, что в pre-commit (`shellcheck-py v0.11.0.1`).
- Офлайн-адреса Alertmanager (`smtp_from`, `smtp_hello`, `oncall-*`) больше не зависят от домена стенда:
  зарезервированная зона `obs-lab.invalid` (RFC 2606) — Mailpit принимает, наружу не уйдёт.
- cloud-init: без `fqdn` (имя VM не зависит от `lab_domain`), без `systemctl enable --now ssh` (на Ubuntu 24.04 SSH
  активируется сокетом; порт и харденинг — в `vm-bootstrap.sh`).
- README: раздел «Правки YAML» (yq вместо ручных сдвигов, `make git-setup`, ловушка `<<:` со списками);
  комментарий о ловушке у якоря `x-common` в `docker-compose.yml`; веб-консоль MinIO описана как обозреватель
  объектов (Community Edition), администрирование — `mc admin`.
- `scripts/chaos-test.sh`: справка печатает ровно шапку файла (не зависит от числа строк).

### Исправлено

Находки внешнего ревью 1.1.0 (часть проверок там была реально выполнена):

- **Блокер `make lint`:** `scripts/readme-sync.sh` — шаблон `*.env.example` перекрывал литералы `.env.example`
  и `make.env.example` (shellcheck SC2221/SC2222 под `-S warning` валил проверку `shell` и весь lint/CI).
- **`docs/` не попадал в бэкап:** `config.tar.gz` собирался из явного списка без `./docs` — после восстановления без
  git все ссылки `runbook_url` отдавали бы 404 ровно тогда, когда runbooks нужнее всего. `backup-verify.sh`
  теперь проверяет `./docs/runbooks/README.md` в архиве.
- **Тихие часы молча уезжали в UTC:** без базы зон в образе Alertmanager Go берёт UTC (для Киева 22:00–08:00
  превращалось в 00:00–10:00). База зон хоста смонтирована в контейнер, `tzdata` ставит `vm-bootstrap.sh`.
- **`doctor.sh`:** в ветке `tcp_open` без `timeout`/`nc` конвейер `ssh … | grep -q` под `pipefail` давал статус 141
  (SIGPIPE) — «порт закрыт» на открытом порту. Теперь here-string без конвейера.
- Дубль заголовка `X-Request-ID` (nginx + demo-app): `proxy_hide_header X-Request-ID`.
- Хардкод `lab.local` в runbook-аннотации `alerts-blackbox.yml` → `<домен>`.
- yamllint: строки длиннее 220 символов (regex cAdvisor в `vmagent.yml`, `-external.alert.source` в Compose)
  разбиты экранированными переводами строк в двойных кавычках — значение не меняется.
- `scripts/chaos-test.sh`, `scripts/silence.sh`: справка захватывала строки кода после шапки.

### Обновление с 1.1.0

1. `[VM]` На уже развёрнутой VM: `sudo apt-get install -y tzdata` (новые VM получают пакет из `vm-bootstrap.sh`).
2. `[HOST]` `make apply` — добавит в `.env` ключи `VMAGENT_MAX_HOURLY_SERIES`, `VMAGENT_MAX_DAILY_SERIES`,
   `VMAGENT_SERIES_LIMIT_PER_TARGET`.
3. `[HOST]` `make sync && make up` — пересоберёт demo-app (режим cardinality), перезапустит vmagent с лимитами,
   Alertmanager с базой зон и nginx без дубля `X-Request-ID`.
4. `[HOST]` `make git-setup` (один раз), `make lint`, `make test`, `make verify`, `make chaos-cardinality`.

## [1.1.0] — 2026-12-20

### Добавлено

- **Трейсинг** (ADR-0004): OpenTelemetry SDK в demo-app (серверные спаны FastAPI, клиентские спаны PostgreSQL,
  `trace_id`/`span_id` в JSON-логах, заголовок `X-Trace-ID`), приём OTLP в Alloy (`memory_limiter` → `batch` →
  OTLP/HTTP), хранилище **VictoriaTraces v0.13.0** (том `vt_data`, `VT_RETENTION`, `VT_MAX_DISK_USAGE`,
  `OTEL_TRACES_SAMPLE_RATIO`), источник Grafana `VictoriaTraces` (Jaeger API) с переходами «лог → трейс»
  (derived field) и «спан → логи» (tracesToLogsV2); панели трейсов на Demo App RED.
- **SLO** (ADR-0006): `configs/vmalert/rules/slo-demo-app.yml` — SLI доступности и задержки Items API на окнах
  5m…30d, цели, остаток error budget, burn rate; алерты `SLOErrorBudgetBurnPage` (critical) и
  `SLOErrorBudgetBurnTicket` (warning) по схеме multi-window multi-burn-rate; дашборд **Demo App — SLO & error
  budget** (`obs-demo-slo`); сценарий `make chaos-slo`.
- **Алерты по логам** (ADR-0007): сервис `vmalert-logs` (LogsQL, `configs/vmalert/rules-logs/`):
  `SSHBruteForceDetected`, `DemoAppErrorLogBurst`, `EdgeHttp5xxLogBurst`, `ContainerFatalLogs`, heartbeat
  `LogsWatchdog`, recording-правила «метрики из логов»; сценарий `make chaos-ssh`; панели на Logs Explorer.
- **Runbooks** (ADR-0009): `docs/runbooks/` — 69 файлов (по одному на алерт) + индекс; аннотация
  `runbook_url` у каждого правила; раздача `https://grafana.<домен>/runbooks/`; ссылка Runbook в Telegram и
  письмах; сверка покрытия в `scripts/readme-sync.sh`.
- **Тесты** (ADR-0008): unit-тесты правил `tests/vmalert/*.test.yml` (vmalert-tool), тесты маршрутизации
  `tests/alertmanager/routes.txt` (amtool), `terraform/tests/plan.tftest.hcl` (terraform test, plan +
  `mock_provider`); `make test`; CI-стадия `test`.
- **Безопасность цепочки поставок:** Trivy (Dockerfile/Terraform, уязвимости pip), gitleaks (`.gitleaks.toml`),
  `.pre-commit-config.yaml`, `renovate.json`; CI-стадия `security`.
- **Эксплуатация:** `make doctor` (предполётная проверка хоста), `make silence|silences|unsilence`,
  `make maintenance-on|off`, `make rotate-certs`, `make backup-verify` (восстановление дампа во временный
  PostgreSQL) + запуск после каждого бэкапа и алерт `BackupVerifyFailed`, аннотации деплоя в Grafana
  (`make up`, `make annotate`), тихие часы для info-алертов в Alertmanager.
- Алерты пайплайна трейсов `AlloyTracesExportFailing`, `AlloyTracesRefused`; self-monitoring vmalert-logs и
  VictoriaTraces.
- Документация: `docs/adr/` (9 ADR), разделы README 2.6, 2.7, 6 (`make doctor`), 7.6–7.9, 8.5, 9.0, 9.16–9.21.

### Изменено

- vmalert: `-external.url=https://grafana.<домен>`, ссылка «Source» → Grafana Explore с выражением правила
  (`-external.alert.source`).
- Шаблон Telegram: не больше 10 алертов в сообщении (лимит 4096 символов), ссылки Runbook.
- Alloy: уровни journald нормализуются к тем же значениям, что у Docker-логов (`error`, `warn`, `fatal`, `info`);
  Alloy подключён к сети `app` (приём OTLP).
- nginx: поле access-лога `host` переименовано в `http_host` (конфликт с меткой потока `host`).
- VictoriaLogs: Docker healthcheck через `-healthcheck` (v1.54+); docker-socket-proxy: `DISABLE_IPV6=1`.
- `make verify`: 8 разделов (трейсы, оба heartbeat, runbooks), ≈ 77 проверок.
- `scripts/lint.sh`: `alloy validate`, dryRun правил по логам, новые проверки `readme`, `rules-test`,
  `am-routes`, `terraform-test`, `trivy`, `secrets`; `ci/tool-versions.env`: vmalert-tool, trivy, gitleaks.
- Terraform: `required_version` — ≥ 1.7 (нужен `terraform test` с `mock_provider`); валидация `docker_volumes`
  (все тома Compose) и `otel_traces_sample_ratio`.

### Исправлено

- Описания self-monitoring алертов ссылались на несуществующую страницу целей vmagent через `vm.<домен>`.
- Runbook-аннотация `VMAlertRuleEvaluationErrors` указывала на `alerts.<домен>/vmalert/groups`; UI vmalert доступен
  через `vm.<домен>/vmalert/` (прокси VictoriaMetrics).
- Alloy: уровни journald переименовываются через `stage.match` по метке + `stage.static_labels`; записи без
  PRIORITY получают `info`.
- `scripts/doctor.sh`, `verify.sh`, `backup-verify.sh`: подстановки команд не обрывают скрипт под `pipefail`.

### Обновление с 1.0.0

1. `[HOST]` Если в `terraform.tfvars` переопределён `docker_volumes` — добавьте `"vt_data"` (иначе валидация остановит plan).
2. `[HOST]` `make apply` — создаст том `obs_vt_data`, добавит в `.env` ключи `VT_RETENTION`, `VT_MAX_DISK_USAGE`,
   `OTEL_TRACES_SAMPLE_RATIO` и передаст их на VM.
3. `[HOST]` `make sync && make up` — пересоберёт demo-app (OpenTelemetry), поднимет `victoriatraces` и `vmalert-logs`.
4. `[HOST]` `make backup-timer-install` — обновит unit с проверкой бэкапа (`ExecStartPost`).
5. `[HOST]` `make verify` и `make test`.

## [1.0.0] — 2026-12-19

### Добавлено

- Первая версия стенда: cloud-init и `vm-bootstrap.sh`; Terraform (CA/SAN, секреты, `.env`, сети и тома по
  `ssh://`, проверка готовности VM, передача артефактов); Docker Compose со стеком VictoriaMetrics, vmagent,
  vmalert, Alertmanager (Telegram / Mailpit), VictoriaLogs + Alloy, node_exporter, cAdvisor, blackbox,
  postgres_exporter, Grafana, nginx (TLS, Basic Auth, allowlist), демо-приложение FastAPI + PostgreSQL;
  бэкап/восстановление/DR, chaos-сценарии, `make verify`, `make lint` и GitLab CI; README с полными листингами.
```

</details>

<details>
<summary><code>CONTRIBUTING.md</code></summary>

````markdown
# Как вносить правки

Короткая версия: **`make lint && make test` перед каждым коммитом**, а если правка
добавляет алерт — пройдите [чеклист алерта](#добавляете-алерт) целиком. У проекта
несколько машинных инвариантов, и они ломаются тихо, если забыть один шаг.

## Что нужно на машине

Виртуалка для проверок **не нужна** — всё статическое гоняется локально:

```bash
make lint            # все 21 проверка (каждый инструмент — в своём закреплённом образе)
make test            # только тесты: правила vmalert, маршруты Alertmanager, terraform test
sh scripts/lint.sh vmalert alertmanager    # выборочно
```

Нужен Docker. Без него — `make lint-vm` (синхронизирует репозиторий на VM и гоняет
проверки там) или `LINT_MODE=native`, если все инструменты уже есть в `PATH`.

Версии инструментов закреплены в [`ci/tool-versions.env`](ci/tool-versions.env) и
продублированы в CI; совпадение проверяет сама проверка `versions`. Образы стека —
только в `docker-compose.yml`, второго источника у них нет.

CI (`.github/workflows/ci.yml`) запускает ровно те же команды, поэтому «у меня
локально зелёно, а в CI красно» означает разницу в версии Docker или в сети, но не
в наборе проверок.

## Генерируемые файлы не правят руками

`docs/LISTINGS.md`, таблицы в README (листинги файлов, алерты и runbooks, модель
обнаружения, покрытие, чеклист) и числа в прозе — **результат работы скрипта**:

```bash
./scripts/readme-sync.sh            # перегенерировать
./scripts/readme-sync.sh --check    # проверить актуальность (это и делает make lint)
```

Числа в тексте README и в реестре слепых зон подставляются через маркеры вида
`<!--n:alerts-->83<!--/n-->`. Правьте маркер, а не число: иначе проверка `readme`
покраснеет, и правильно сделает — именно так в версии 1.3 в документации
осталось устаревшее «≈ 65 алертов».

## Добавляете алерт

Семь шагов. Пропустите любой — и `make lint` остановит вас, кроме последних двух,
которые никто, кроме вас, не проверит.

1. **Правило** — в `configs/vmalert/rules/alerts-*.yml`. В выражении должна быть
   выводима job: либо `job="..."` в селекторе, либо через recording-правило. Если
   job не выводится в принципе (`vector()`, служебные метрики всех целей) — запись
   в [`ci/detection-jobs.txt`](ci/detection-jobs.txt) с причиной, иначе проверка
   `model` падает. Молчаливого умолчания у модели нет намеренно.
2. **Runbook** — `docs/runbooks/<Алерт>.md` и аннотация `runbook_url`. Соответствие
   «алерт ↔ runbook» строго 1:1, проверяет `readme`.
3. **Unit-тест** — `tests/vmalert/*.test.yml`. Аннотации сравниваются **дословно**,
   `$externalURL` в тестах равен `https://grafana.lab.test`. Правило со старшей
   severity `critical` **обязано** иметь позитивный unit-тест: это инвариант, первый
   же critical без теста роняет `make lint`.
4. **Храповик покрытия** — если доля выросла, поднимите `unit=` в
   [`tests/alert-coverage.min`](tests/alert-coverage.min). `scripts/alert-coverage.sh`
   сам напишет, до какого значения.
5. **Метки** — новое измерение (источник + метка) попадает в дифф
   [`ci/label-baseline.txt`](ci/label-baseline.txt) и требует ревью домена значений:
   `./scripts/label-lint.sh --update`. Метки с неограниченным доменом (`id`, `path`,
   `ip`, `request_id`, …) запрещены, исключение — только через
   `ci/label-allowlist.txt` с обоснованием.
6. **Реестр слепых зон** — [`docs/blind-spots.md`](docs/blind-spots.md). Закрыли
   режим отказа — переведите строку в ✅ и укажите, чем это проверено. Сводка
   пересчитывается скриптом.
7. **Бюджет сценария** — если добавляете chaos-сценарий, в
   `tests/e2e/scenarios.txt` бюджет должен быть **не меньше** границы модели плюс
   накопление окна, а длительность по умолчанию — не меньше бюджета. Иначе алерт
   физически не успеет, как было с `chaos-cpu` до версии 1.2.

### Две ловушки, на которых уже спотыкались

**Правила на `time()` почти невозможно покрыть тестом.** Абсолютная отметка времени
сравнивается с часами движка, а в юнит-тесте эпоха своя. Если нужна проверка
«что-то перестало обновляться», сравнивайте не возраст, а **движение**:
`changes(metric[10m]) == 0` или отставание одной отметки от другой. Так сделаны
`DeadManSwitchTimerStalled` и `BackupVerifyNotRunning` — и они проверяемы, в отличие
от `BackupTooOld`, который так и остался без теста.

**Метка `service` у textfile-метрик.** Они приходят с `service="node-exporter"` от
цели. Если правило объявит свою `service` с другим значением, vmalert оставит своё,
а исходное сохранит как `exported_service` — и тест упадёт на лишней метке. Либо не
задавайте `service` (как `DeadManSwitchPingFailing`), либо снесите метки агрегацией
(`max(...)` без `by`, как `AlertCoverageBelowThreshold`).

## Правки YAML: отступ — это смысл

Сдвиг на два пробела молча перевешивает флаг на соседний сервис, и
`docker compose config` такой файл примет. Поэтому:

- один флаг или значение — правьте через `yq` по явному пути, а не руками;
- `make git-setup` один раз: заголовки ханков диффа начнут показывать, **чей** флаг
  поменялся (сервис Compose, алерт, scrape job, receiver);
- якоря `<<:` сливают словари, но **списки заменяют целиком** — добавить одну
  привилегию к унаследованному `cap_drop` нельзя;
- не делите `docker-compose.yml` на файл-на-сервис. Делить по назначению (как
  `docker-compose.minio.yml`) — правильно.

## Коммиты и pull request'ы

- Одна правка — один коммит; перегенерацию `readme-sync.sh` кладите **в тот же**
  коммит, что и причину, иначе история выглядит как «половина изменений».
- Заголовок в повелительном наклонении, по-русски или по-английски — как удобнее.
- В описании PR — чем проверено. «Прогнал `make lint`» достаточно; «не запускал,
  потому что нет Docker» — тоже нормально, но скажите об этом прямо.
- Архитектурное решение («почему так, а не иначе») — отдельным ADR в
  [`docs/adr/`](docs/adr/), по образцу соседних.

## О честности формулировок

В этом проекте есть правило, которое стоит унаследовать: **не писать, что что-то
работает, если это не запускали**. README до сих пор помечает непроверенные примеры
вывода как «ожидаемый вывод при самостоятельном запуске», а реестр слепых зон
отдельной колонкой отмечает, чем именно подтверждено поведение: unit-тестом, e2e-замером
или только чтением кода. Пожалуйста, не размывайте эту границу в своих правках —
расхождение документации с реальностью здесь уже находили, и дорого.
````

</details>

<details>
<summary><code>LICENSE</code></summary>

```text
MIT License

Copyright (c) 2026 Ernest Trusevych

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

</details>

<details>
<summary><code>Makefile</code></summary>

```makefile
# =============================================================================
# Makefile — единая точка управления жизненным циклом Observability Lab.
#
# Метки целей:
#   [HOST]    — только с хост-машины (Terraform, rsync, SSH-туннели);
#   [VM]      — выполняется на VM: с хоста автоматически по SSH, а на самой VM
#               (есть /etc/obs-lab/vm-marker) — локально в текущем каталоге;
#   [HOST|VM] — там, где вызвали.
# Параметры подключения: make.env (cp make.env.example make.env) или CLI.
# Список целей: make help
# =============================================================================
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
MAKEFLAGS += --no-print-directory

-include make.env

VM_IP          ?= 192.168.56.10
VM_USER        ?= ops
SSH_PORT       ?= 22
SSH_KEY        ?= ~/.ssh/obs-lab_ed25519
BOOTSTRAP_USER ?= ops
REMOTE_DIR     ?= /opt/observability
BACKUP_ROOT    ?= /var/backups/obs-lab
TF_DIR         := terraform
SERVICE        ?=
BACKUP         ?=
ARGS           ?=
ALERT          ?=
DURATION       ?=
COMMENT        ?=
ID             ?=
TEXT           ?=
GIT_REV        := $(shell git rev-parse --short HEAD 2>/dev/null || echo no-git)

SSH_KEY_PATH := $(patsubst ~/%,$(HOME)/%,$(SSH_KEY))
SSH_OPTS     := -i $(SSH_KEY_PATH) -p $(SSH_PORT) -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30
ON_VM        := $(shell test -f /etc/obs-lab/vm-marker && echo 1)

ifeq ($(ON_VM),1)
  RUN     := bash -c
  RUN_TTY := bash -c
  DIR     := $(CURDIR)
else
  RUN     := ssh $(SSH_OPTS) $(VM_USER)@$(VM_IP)
  RUN_TTY := ssh -t $(SSH_OPTS) $(VM_USER)@$(VM_IP)
  DIR     := $(REMOTE_DIR)
endif

.PHONY: help host-only git-setup doctor bootstrap ssh init plan apply repush rotate-certs destroy output passwords hosts-line sync deploy \
        up down restart reload status logs pull verify validate lint lint-vm test annotate \
        silence silences unsilence maintenance-on maintenance-off \
        backup backup-verify backup-list backup-pull backup-push backup-host-secrets backup-timer-install restore \
        backup-offsite backup-offsite-schedule deadman-install deadman-check deadman-test \
        dashboards grafana-rbac grafana-reset-admin psql \
        chaos-health chaos-cpu chaos-disk chaos-app-down chaos-errors chaos-latency chaos-slo chaos-ssh chaos-cardinality chaos-basic-auth chaos-alert \
        detection-report detection-model coverage alert-graveyard \
        chaos-correlation chaos-status chaos-reset tunnel tunnel-minio clean

help: ## Показать список целей
	@printf '\nObservability Lab — цели make (VM: %s@%s, запуск: %s)\n\n' "$(VM_USER)" "$(VM_IP)" "$(if $(ON_VM),на VM,с хоста)"
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo

host-only:
	@if [ "$(ON_VM)" = "1" ]; then echo "Эта цель выполняется на ХОСТЕ (Terraform/rsync/SSH), а не на VM."; exit 1; fi

# ----------------------------- VM bootstrap ----------------------------------
git-setup: host-only ## [HOST] Локальный git: заголовки ханков YAML-диффов по сервису/алерту/job (.gitattributes)
	git config diff.yaml.xfuncname '^([A-Za-z_][A-Za-z0-9_-]*:.*|  [A-Za-z0-9_.-]+:[[:space:]]*|[[:space:]]*- (alert|record|name|job_name):[[:space:]].*)$$'
	@echo "Готово: git diff по *.yml показывает в заголовке ханка ближайший сервис / алерт / job"

doctor: host-only ## [HOST] Предполётная проверка хоста: инструменты, ключ, SSH до VM, /etc/hosts, доверие к CA
	./scripts/doctor.sh

bootstrap: host-only ## [HOST] Первичная настройка VM: scp + sudo vm-bootstrap.sh (BOOTSTRAP_USER)
	@test -f "$(SSH_KEY_PATH).pub" || { echo "Нет $(SSH_KEY_PATH).pub. Создайте: ssh-keygen -t ed25519 -f $(SSH_KEY_PATH) -C obs-lab"; exit 1; }
	scp -P $(SSH_PORT) -i $(SSH_KEY_PATH) -o StrictHostKeyChecking=accept-new scripts/vm-bootstrap.sh $(BOOTSTRAP_USER)@$(VM_IP):/tmp/vm-bootstrap.sh
	ssh -t -p $(SSH_PORT) -i $(SSH_KEY_PATH) -o StrictHostKeyChecking=accept-new $(BOOTSTRAP_USER)@$(VM_IP) \
	  "sudo OPS_USER=$(VM_USER) SSH_PORT=$(SSH_PORT) OPS_SSH_PUBKEY='$$(cat $(SSH_KEY_PATH).pub)' bash /tmp/vm-bootstrap.sh; rc=\$$?; rm -f /tmp/vm-bootstrap.sh; exit \$$rc"

ssh: host-only ## [HOST] SSH-сессия на VM в каталоге стенда
	ssh -t $(SSH_OPTS) $(VM_USER)@$(VM_IP) "cd $(REMOTE_DIR) 2>/dev/null; exec bash -l"

# ----------------------------- Terraform -------------------------------------
init: host-only ## [HOST] terraform init (провайдеры, backend)
	terraform -chdir=$(TF_DIR) init

plan: host-only ## [HOST] terraform plan
	terraform -chdir=$(TF_DIR) plan

apply: host-only ## [HOST] terraform apply: CA/TLS, секреты, .env, сети и тома Docker, передача на VM
	terraform -chdir=$(TF_DIR) apply

repush: host-only ## [HOST] Пересоздана VM: заново проверить её и передать .env/секреты/TLS (apply -replace)
	terraform -chdir=$(TF_DIR) apply -replace=terraform_data.host_ready -replace=terraform_data.push_generated

rotate-certs: host-only ## [HOST] Перевыпустить ключ и сертификат edge (CA прежний), передать на VM, перезапустить nginx
	terraform -chdir=$(TF_DIR) apply -replace=tls_private_key.server -replace=tls_locally_signed_cert.server
	$(MAKE) reload

destroy: host-only ## [HOST] Остановить стек и terraform destroy (УДАЛЯЕТ тома с данными!)
	-$(MAKE) down
	terraform -chdir=$(TF_DIR) destroy

output: host-only ## [HOST] terraform output
	terraform -chdir=$(TF_DIR) output

passwords: host-only ## [HOST] Показать логины/пароли Grafana и Basic Auth
	@echo "Grafana:    $$(terraform -chdir=$(TF_DIR) output -raw grafana_admin_user) / $$(terraform -chdir=$(TF_DIR) output -raw grafana_admin_password)"
	@echo "Basic Auth: $$(terraform -chdir=$(TF_DIR) output -raw basic_auth_user) / $$(terraform -chdir=$(TF_DIR) output -raw basic_auth_password)"

hosts-line: host-only ## [HOST] Строка для /etc/hosts хост-машины
	@terraform -chdir=$(TF_DIR) output -raw etc_hosts_line; echo

# ----------------------------- доставка на VM --------------------------------
sync: host-only ## [HOST] rsync проекта на VM (без .git, state, tfvars, .generated, .env)
	rsync -az --delete \
	  --exclude '.git/' --exclude '.generated/' --exclude '.env' --exclude 'make.env' \
	  --exclude 'backups/' --exclude '.ci-tmp/' --exclude '*.swp' \
	  --exclude 'terraform/.terraform/' --exclude 'terraform/*.tfstate*' --exclude 'terraform/terraform.tfvars' \
	  -e "ssh $(SSH_OPTS)" ./ $(VM_USER)@$(VM_IP):$(REMOTE_DIR)/
	@echo "Синхронизировано: $(VM_USER)@$(VM_IP):$(REMOTE_DIR)"

deploy: host-only ## [HOST] Полный цикл: apply -> sync -> up -> verify
	$(MAKE) apply
	$(MAKE) sync
	$(MAKE) up
	$(MAKE) verify

# ----------------------------- стек ------------------------------------------
up: ## [VM] docker compose up -d --build (файлы и профили — из .env) + аннотация deploy + метрики покрытия правил
	$(RUN) 'cd $(DIR) && docker compose up -d --build --remove-orphans && docker compose ps && ./scripts/annotate.sh "make up: rev $(GIT_REV) by $(USER)" && (./scripts/alert-coverage.sh --write-textfile || true)'

down: ## [VM] Остановить стек (данные в external-томах сохраняются)
	$(RUN) 'cd $(DIR) && docker compose down --remove-orphans'

restart: ## [VM] Перезапуск всего стека или SERVICE=<имя>
	$(RUN) 'cd $(DIR) && docker compose restart $(SERVICE)'

reload: ## [VM] Hot reload: vmagent, vmalert, vmalert-logs, Alertmanager, VictoriaMetrics; рестарт nginx
	$(RUN) 'cd $(DIR) && for u in http://vmagent:8429/-/reload http://vmalert:8880/-/reload http://vmalert-logs:8880/-/reload http://alertmanager:9093/-/reload http://victoriametrics:8428/-/reload; do docker compose run --rm --no-deps -T toolbox -fsS -X POST "$$u" && echo "reloaded: $$u"; done && docker compose restart nginx'

status: ## [VM] Состояние контейнеров, потребление ресурсов, диск
	$(RUN) 'cd $(DIR) && docker compose ps --all --format "table {{.Service}}\t{{.State}}\t{{.Status}}" && echo && docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" && echo && df -h / && docker system df'

logs: ## [VM] Логи контейнеров (SERVICE=<имя>), Ctrl+C — выход
	$(RUN_TTY) 'cd $(DIR) && docker compose logs -f --tail=200 $(SERVICE)'

pull: ## [VM] Заранее скачать все образы (включая профиль tools)
	$(RUN) 'cd $(DIR) && docker compose pull --ignore-buildable && docker compose --profile tools pull --ignore-buildable'

verify: ## [VM] Проверка работоспособности (scripts/verify.sh)
	$(RUN_TTY) 'cd $(DIR) && ./scripts/verify.sh'

validate: host-only ## [HOST] Быстрая валидация: terraform fmt/validate + docker compose config на VM
	terraform -chdir=$(TF_DIR) fmt -check -recursive
	terraform -chdir=$(TF_DIR) validate
	$(RUN) 'cd $(DIR) && docker compose config -q && echo "docker compose config: OK"'

lint: ## [HOST|VM] Все статические проверки в контейнерах (как в CI; нужен Docker)
	sh scripts/lint.sh all

lint-vm: host-only ## [HOST] make sync + все проверки на VM (если на хосте нет Docker)
	$(MAKE) sync
	$(RUN_TTY) 'cd $(DIR) && sh scripts/lint.sh all'

test: ## [HOST|VM] Тесты: unit-тесты правил vmalert, маршрутизация Alertmanager, terraform test (Docker)
	sh scripts/lint.sh rules-test am-routes terraform-test

annotate: ## [VM] Аннотация в Grafana с тегом deploy: TEXT="..." (видна на дашбордах)
	$(RUN) 'cd $(DIR) && ./scripts/annotate.sh "$(or $(TEXT),manual annotation by $(USER))"'

# ----------------------------- алерты: тишина / обслуживание -----------------
silence: ## [VM] Заглушить алерт: ALERT=<имя> [DURATION=2h] [COMMENT="текст"]
	@test -n "$(ALERT)" || { echo "Укажите ALERT=<имя алерта>"; exit 1; }
	$(RUN) 'cd $(DIR) && ./scripts/silence.sh add "$(ALERT)" "$(or $(DURATION),2h)" "$(or $(COMMENT),make silence by $(USER))"'

silences: ## [VM] Активные silence в Alertmanager
	$(RUN) 'cd $(DIR) && ./scripts/silence.sh list'

unsilence: ## [VM] Снять silence: ID=<id> (см. make silences)
	@test -n "$(ID)" || { echo "Укажите ID=<id silence>"; exit 1; }
	$(RUN) 'cd $(DIR) && ./scripts/silence.sh expire $(ID)'

maintenance-on: ## [VM] Режим обслуживания: тишина для всех алертов, кроме heartbeat [DURATION=1h] [COMMENT="..."]
	$(RUN) 'cd $(DIR) && ./scripts/silence.sh maintenance-on "$(or $(DURATION),1h)" "$(or $(COMMENT),плановые работы)"'

maintenance-off: ## [VM] Досрочно выключить режим обслуживания
	$(RUN) 'cd $(DIR) && ./scripts/silence.sh maintenance-off'

# ----------------------------- бэкапы / DR -----------------------------------
backup: ## [VM] Бэкап: VictoriaMetrics, PostgreSQL, Grafana, Alertmanager, конфиги/CA (+MinIO)
	$(RUN_TTY) 'cd $(DIR) && ./scripts/backup.sh'

backup-verify: ## [VM] Проверить бэкап восстановлением (временный PostgreSQL, SHA256): [BACKUP=<timestamp>]
	$(RUN_TTY) 'cd $(DIR) && ./scripts/backup-verify.sh $(or $(BACKUP),latest)'

backup-list: ## [VM] Список локальных бэкапов на VM
	$(RUN) 'ls -1d $(BACKUP_ROOT)/20*Z 2>/dev/null | xargs -r du -sh || echo "бэкапов нет"'

backup-pull: host-only ## [HOST] Выгрузить бэкапы с VM в ./backups/vm/
	mkdir -p backups/vm
	rsync -az -e "ssh $(SSH_OPTS)" $(VM_USER)@$(VM_IP):$(BACKUP_ROOT)/ backups/vm/
	@du -sh backups/vm/* 2>/dev/null | tail -n 5 || true

backup-push: host-only ## [HOST] Вернуть бэкап с хоста на VM для DR (BACKUP=<timestamp>)
	@test -n "$(BACKUP)" || { echo "Укажите BACKUP=<timestamp>"; exit 1; }
	rsync -az -e "ssh $(SSH_OPTS)" backups/vm/$(BACKUP)/ $(VM_USER)@$(VM_IP):$(BACKUP_ROOT)/$(BACKUP)/

backup-host-secrets: host-only ## [HOST] Архив CA, terraform state и tfvars в ./backups/host (зашифруйте!)
	mkdir -p backups/host && chmod 700 backups/host
	tar -czf "backups/host/obs-lab-host-secrets-$$(date -u +%Y%m%dT%H%M%SZ).tar.gz" .generated/ca $(TF_DIR)/terraform.tfstate $(TF_DIR)/terraform.tfvars
	chmod 600 backups/host/*.tar.gz
	@echo "Готово. Рекомендуется зашифровать: gpg -c <файл>  или  age -p -o <файл>.age <файл>"

backup-timer-install: ## [VM] Установить systemd timer ежедневного бэкапа (sudo)
	$(RUN_TTY) 'cd $(DIR) && sed -e "s#/opt/observability#$(DIR)#g" -e "s#^User=ops#User=$(VM_USER)#" -e "s#^Group=ops#Group=$(VM_USER)#" systemd/obs-backup.service | sudo tee /etc/systemd/system/obs-backup.service >/dev/null && sudo install -m 0644 systemd/obs-backup.timer /etc/systemd/system/obs-backup.timer && sudo systemctl daemon-reload && sudo systemctl enable --now obs-backup.timer && systemctl list-timers obs-backup.timer --no-pager'

backup-offsite: host-only ## [HOST] Копия бэкапов вне VM: pull + SHA256 последнего + ротация + отметка на VM
	VM_IP=$(VM_IP) VM_USER=$(VM_USER) SSH_OPTS="$(SSH_OPTS)" BACKUP_ROOT=$(BACKUP_ROOT) REMOTE_DIR=$(REMOTE_DIR) \
	  ./scripts/backup-offsite.sh $(ARGS)

backup-offsite-schedule: host-only ## [HOST] Расписание make backup-offsite на хосте (systemd --user / launchd / cron) [ARGS=--print]
	MAKE_BIN="$(MAKE)" ./scripts/backup-offsite-schedule.sh $(ARGS)

# ----------------------------- dead man's switch (ADR-0012) ------------------
deadman-install: ## [VM] Установить таймер внешнего dead man's switch (sudo; URL — переменная Terraform deadman_url)
	$(RUN_TTY) 'cd $(DIR) && sed -e "s#/opt/observability#$(DIR)#g" -e "s#^User=ops#User=$(VM_USER)#" -e "s#^Group=ops#Group=$(VM_USER)#" systemd/obs-deadman.service | sudo tee /etc/systemd/system/obs-deadman.service >/dev/null && sudo install -m 0644 systemd/obs-deadman.timer /etc/systemd/system/obs-deadman.timer && sudo systemctl daemon-reload && sudo systemctl enable --now obs-deadman.timer && systemctl list-timers obs-deadman.timer --no-pager && ./scripts/deadman-ping.sh --dry-run'

deadman-check: ## [VM] Решение dead man's switch прямо сейчас, без запросов наружу
	$(RUN) 'cd $(DIR) && ./scripts/deadman-ping.sh --dry-run'

deadman-test: ## [VM] Учебный /fail во внешний сервис: проверить, что он будит (минуту спустя — снова up)
	$(RUN) 'cd $(DIR) && ./scripts/deadman-ping.sh --test-fail'

restore: ## [VM] Восстановление: BACKUP=<timestamp> [ARGS="--only pg --yes"]
	@test -n "$(BACKUP)" || { echo "Укажите BACKUP=<timestamp> (см. make backup-list)"; exit 1; }
	$(RUN_TTY) 'cd $(DIR) && ./scripts/restore.sh $(BACKUP) $(ARGS)'

# ----------------------------- Grafana / БД ----------------------------------
dashboards: host-only ## [HOST] Скачать community-дашборды grafana.com (ARGS=--update), затем make sync
	./scripts/fetch-dashboards.sh $(ARGS)

grafana-rbac: ## [VM] Пример ролей/прав Grafana: команды SRE/Developers, пользователи sre/dev
	$(RUN_TTY) 'cd $(DIR) && ./scripts/grafana-rbac.sh'

grafana-reset-admin: ## [VM] Сбросить пароль admin Grafana на значение из секрета Terraform
	$(RUN_TTY) 'cd $(DIR) && docker compose exec -T grafana grafana cli admin reset-admin-password "$$(cat .generated/secrets/grafana_admin_password)"'

psql: ## [VM] psql в БД demo (суперпользователь postgres)
	$(RUN_TTY) 'cd $(DIR) && docker compose exec postgres psql -U postgres -d demo'

# ----------------------------- chaos / верификация ---------------------------
chaos-health: ## [VM] Chaos 1: все /health и scrape targets (up == 1)
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh health'

chaos-cpu: ## [VM] Chaos 2a: нагрузка CPU (ARGS="секунды", по умолчанию 840 — модель обнаружения)
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh cpu $(ARGS)'

chaos-disk: ## [VM] Chaos 2b: временный файл до N% диска (ARGS="процент секунды")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh disk $(ARGS)'

chaos-app-down: ## [VM] Chaos 3a: остановка контейнера demo-app (ARGS="секунды")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh app-down $(ARGS)'

chaos-errors: ## [VM] Chaos 3b: всплеск 5xx (ARGS="секунды доля")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh errors $(ARGS)'

chaos-latency: ## [VM] Chaos 3c: рост задержки (ARGS="секунды мс")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh latency $(ARGS)'

chaos-slo: ## [VM] Chaos 3d: длительные 5xx -> SLO burn rate page-алерт (ARGS="секунды доля")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh slo $(ARGS)'

chaos-ssh: ## [VM] Chaos 6: попытки SSH несуществующим юзером -> алерт по логам (ARGS="число попыток")
	$(RUN_TTY) 'cd $(DIR) && SSH_PORT=$(SSH_PORT) ./scripts/chaos-test.sh ssh $(ARGS)'

chaos-cardinality: ## [VM] Chaos 7: взрыв кардинальности demo-app -> series_limit vmagent (ARGS="секунды рядов")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh cardinality $(ARGS)'

chaos-basic-auth: ## [VM] Chaos 8: перебор пароля Basic Auth на edge -> алерт по логам nginx (ARGS="число запросов")
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh basic-auth $(ARGS)'

chaos-alert: ## [VM] Chaos 4: vmalert -> Alertmanager -> Telegram/Mailpit + resolved
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh alert-e2e $(ARGS)'

chaos-correlation: ## [VM] Chaos 5: запрос с request_id через nginx и поиск его логов
	$(RUN_TTY) 'cd $(DIR) && ./scripts/chaos-test.sh correlation'

detection-report: ## [VM] Журнал замеров времени обнаружения: этапы, бюджеты, медианы
	$(RUN) 'cd $(DIR) && ./scripts/chaos-test.sh report'

detection-model: ## [HOST|VM] Модель времени обнаружения по всем алертам (ручка на каждую задержку)
	@./scripts/detection-model.sh

coverage: ## [HOST|VM] Покрытие правил алертинга unit-тестами и e2e-сценариями (таблица по алертам)
	@./scripts/alert-coverage.sh

alert-graveyard: ## [VM] «Кладбище алертов»: не срабатывали DAYS дней (30) и ничем не проверены
	$(RUN) 'cd $(DIR) && ./scripts/alert-coverage.sh --graveyard $(or $(DAYS),30)'

chaos-status: ## [VM] Текущее состояние chaos-режима demo-app
	$(RUN) 'cd $(DIR) && ./scripts/chaos-test.sh status'

chaos-reset: ## [VM] Сбросить chaos-режим demo-app
	$(RUN) 'cd $(DIR) && ./scripts/chaos-test.sh reset'

# ----------------------------- доступ / очистка ------------------------------
tunnel: host-only ## [HOST] SSH-туннель к отладочным портам (нужно enable_debug_ports=true)
	@echo "localhost: 8428 VM, 9428 VL, 10428 VT, 8429 vmagent, 8880 vmalert, 8881 vmalert-logs, 9093 AM, 3000 Grafana, 12345 Alloy (Ctrl+C — выход)"
	ssh $(SSH_OPTS) -N -L 8428:127.0.0.1:8428 -L 9428:127.0.0.1:9428 -L 10428:127.0.0.1:10428 -L 8429:127.0.0.1:8429 -L 8880:127.0.0.1:8880 -L 8881:127.0.0.1:8881 -L 9093:127.0.0.1:9093 -L 3000:127.0.0.1:3000 -L 12345:127.0.0.1:12345 $(VM_USER)@$(VM_IP)

tunnel-minio: host-only ## [HOST] SSH-туннель к MinIO: S3 API :9000, обозреватель объектов :9001 (enable_minio=true)
	ssh $(SSH_OPTS) -N -L 9000:127.0.0.1:9000 -L 9001:127.0.0.1:9001 $(VM_USER)@$(VM_IP)

clean: ## [HOST|VM] Остановить стек, удалить неиспользуемые образы/кэш сборки, временные файлы
	-$(RUN) 'cd $(DIR) && docker compose down --remove-orphans && docker image prune -f && docker builder prune -f'
	rm -rf .ci-tmp
```

</details>

<details>
<summary><code>SECURITY.md</code></summary>

```markdown
# Политика безопасности

## Что это за проект

Observability Lab — **учебно-демонстрационный стенд**, который разворачивается на
одной локальной виртуальной машине. Он намеренно не является production-системой,
и часть его свойств — осознанный компромисс, а не уязвимость:

- **Локальный Root CA.** Сертификаты выпускает Terraform; приватный ключ CA остаётся
  на хост-машине и на VM не передаётся. Браузеру этот CA вы добавляете вручную.
- **Секреты в Terraform state.** `terraform.tfstate` содержит сгенерированные пароли
  в открытом виде — так устроен Terraform. State надо хранить как секрет
  (`make backup-host-secrets`), перевод на Vault/SOPS — в чеклисте README 10.2.
- **Копия бэкапов вне VM не зашифрована.** `make backup-offsite` кладёт её на хост
  с правами 700; шифрование (`age`/`restic`) — тоже пункт чеклиста.
- **Basic Auth вместо SSO.** Служебные UI закрыты bcrypt-паролями и IP-allowlist.
  OAuth2-Proxy/Keycloak — в планах развития, не в текущей версии.
- **cAdvisor запускается privileged**, Alloy — root без capabilities для journald.
  Это задокументированные исключения (README 10.1), иначе они не собирают метрики.

Полный список того, что стенд **не** обнаруживает, — в
[`docs/blind-spots.md`](docs/blind-spots.md). Он часть проекта, а не упущение.

## Что считается уязвимостью

- Утечка секрета за пределы, описанные выше: в логи, в метрики, в репозиторий,
  в `ps`, в уведомление Telegram, в сгенерированные документы.
- Доступ к служебному UI или к Docker API в обход nginx, Basic Auth и allowlist.
- Возможность записи в VictoriaMetrics/VictoriaLogs снаружи (`/api/v1/write`,
  `/insert`, `/snapshot` закрыты в nginx — если открыты, это баг).
- Выполнение кода через конфигурацию, шаблоны уведомлений или runbook-ссылки.
- Ошибка в скриптах, из-за которой `make` на хосте трогает чужие файлы или
  удаляет данные без подтверждения.

## Как сообщить

Приватно, через **GitHub Security Advisories**: вкладка *Security* → *Report a
vulnerability*. Так переписка остаётся закрытой до выпуска исправления.

Если эта вкладка недоступна — заведите issue **без технических подробностей**
(«нашёл проблему в обработке секретов, нужен приватный канал»), и я отвечу,
куда писать.

Пожалуйста, **не описывайте уязвимость в публичном issue или pull request**.

## Чего ждать

- Подтверждение получения — в течение недели.
- Оценка и план — в течение двух недель.
- Исправление — отдельным коммитом со ссылкой на advisory; запись в
  [`CHANGELOG.md`](CHANGELOG.md).

Проект ведётся одним человеком в свободное время: сроки — намерение, а не SLA.

## Поддерживаемые версии

Исправления выходят только для текущей ветки `main`. Версии в
[`CHANGELOG.md`](CHANGELOG.md) — исторические отметки, не поддерживаемые релизы.

## Сканеры в CI

`make lint` и CI включают **Trivy** (мисконфигурации Dockerfile/Terraform уровня
HIGH и CRITICAL, CRITICAL-уязвимости зависимостей Python с доступным исправлением)
и **gitleaks** (секреты в рабочем дереве и во всей истории). Исключения —
только с обоснованием и датой пересмотра: `.trivyignore`, `.gitleaks.toml`.

Версии сканеров закреплены точными тегами и обновляются только после ручного
подтверждения: в марте 2026 были скомпрометированы релизы trivy 0.69.4–0.69.6
и тег `latest`.
```

</details>

<details>
<summary><code>app/.dockerignore</code></summary>

```gitignore
__pycache__/
*.pyc
.pytest_cache/
initdb/
init.sql
```

</details>

<details>
<summary><code>app/Dockerfile</code></summary>

```dockerfile
# syntax=docker/dockerfile:1
# =============================================================================
# app/Dockerfile — демо-приложение (FastAPI + PostgreSQL), multi-stage,
# запуск от non-root UID 10001, совместимо с read_only rootfs.
# =============================================================================
ARG PYTHON_IMAGE=python:3.12.11-slim-bookworm

FROM ${PYTHON_IMAGE} AS build
ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY requirements.txt .
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --upgrade pip==25.1.1 \
    && /opt/venv/bin/pip install -r requirements.txt

FROM ${PYTHON_IMAGE}
ARG APP_VERSION=1.0.0
ENV PATH=/opt/venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=${APP_VERSION}
LABEL org.opencontainers.image.title="obs-lab demo-app" \
      org.opencontainers.image.version="${APP_VERSION}"
RUN groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
COPY --from=build /opt/venv /opt/venv
WORKDIR /app
COPY main.py /app/main.py
USER 10001:10001
EXPOSE 8000
HEALTHCHECK --interval=15s --timeout=5s --start-period=15s --retries=5 \
  CMD ["python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/livez', timeout=3).status == 200 else 1)"]
ENTRYPOINT ["python", "/app/main.py"]
```

</details>

<details>
<summary><code>app/init.sql</code></summary>

```sql
-- =============================================================================
-- app/init.sql — схема демо-приложения.
-- Монтируется как /docker-entrypoint-initdb.d/20-init.sql и выполняется ОДИН раз
-- при инициализации пустого тома pg_data (после 10-roles.sh, который создаёт
-- роли app и postgres_exporter и делает app владельцем БД demo).
-- =============================================================================
\connect demo

SET ROLE app;

CREATE TABLE IF NOT EXISTS items (
    id         BIGSERIAL   PRIMARY KEY,
    name       TEXT        NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS items_created_at_idx ON items (created_at DESC);

COMMENT ON TABLE items IS 'Demo items for obs-lab RED metrics and DB monitoring';

INSERT INTO items (name)
SELECT 'seed-item-' || g
FROM generate_series(1, 100) AS g;

RESET ROLE;
```

</details>

<details>
<summary><code>app/initdb/10-roles.sh</code></summary>

```bash
#!/bin/sh
# =============================================================================
# app/initdb/10-roles.sh — роли PostgreSQL с паролями из Docker secrets.
# Выполняется entrypoint'ом образа postgres ОДИН раз (пустой том pg_data).
# Скрипт безопасен и при исполнении, и при source (если потерян бит +x).
#   app               — владелец БД demo (используется демо-приложением)
#   postgres_exporter — только мониторинг (роль pg_monitor)
# =============================================================================
set -e

APP_DB_PASSWORD="$(cat /run/secrets/app_db_password)"
PG_EXPORTER_PASSWORD="$(cat /run/secrets/pg_exporter_password)"

psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${POSTGRES_DB}" \
  -v app_pw="${APP_DB_PASSWORD}" -v exporter_pw="${PG_EXPORTER_PASSWORD}" <<'EOSQL'
CREATE ROLE app LOGIN PASSWORD :'app_pw' CONNECTION LIMIT 50;
CREATE ROLE postgres_exporter LOGIN PASSWORD :'exporter_pw' CONNECTION LIMIT 5;
GRANT pg_monitor TO postgres_exporter;
ALTER DATABASE demo OWNER TO app;
REVOKE ALL ON DATABASE demo FROM PUBLIC;
GRANT CONNECT ON DATABASE demo TO app, postgres_exporter;
EOSQL

unset APP_DB_PASSWORD PG_EXPORTER_PASSWORD
echo "10-roles.sh: roles app and postgres_exporter created"
```

</details>

<details>
<summary><code>app/main.py</code></summary>

```python
"""
obs-lab demo-app — небольшой FastAPI-сервис, который генерирует осмысленную
телеметрию для стенда наблюдаемости:

* RED-метрики: http_requests_total{method,route,status},
  http_request_duration_seconds (histogram), http_requests_in_progress;
* метрики БД: app_db_query_duration_seconds{operation}, app_db_up;
* структурированные JSON-логи в stdout с request_id (из X-Request-ID или uuid4)
  и trace_id/span_id текущего спана — корреляция логи <-> трейсы;
* трейсы OpenTelemetry: серверные спаны FastAPI (автоинструментирование) и
  клиентские спаны запросов к PostgreSQL; экспорт OTLP/HTTP в Alloy
  (OTEL_EXPORTER_OTLP_ENDPOINT), оттуда — в VictoriaTraces;
* эндпоинты для искусственной нагрузки: /api/slow, /api/error, /api/cpu;
* chaos-режим: POST /admin/chaos (доля 5xx + доп. задержка на время);
* chaos «взрыв кардинальности»: POST /admin/chaos/cardinality — N синтетических
  рядов app_chaos_cardinality_series{series_id} на время (проверка series_limit vmagent).
"""

from __future__ import annotations

import asyncio
import contextvars
import json
import logging
import os
import random
import sys
import time
import uuid
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from typing import Any

os.environ.setdefault("PROMETHEUS_DISABLE_CREATED_SERIES", "True")

import psycopg  # noqa: E402
import uvicorn  # noqa: E402
from fastapi import APIRouter, Depends, FastAPI, HTTPException, Query, Request  # noqa: E402
from fastapi.responses import JSONResponse, Response  # noqa: E402
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Gauge, Histogram, generate_latest  # noqa: E402
from psycopg.conninfo import make_conninfo  # noqa: E402
from psycopg.rows import dict_row  # noqa: E402
from psycopg_pool import AsyncConnectionPool, PoolTimeout  # noqa: E402
from pydantic import BaseModel, Field  # noqa: E402
from opentelemetry import trace  # noqa: E402
from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter  # noqa: E402
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor  # noqa: E402
from opentelemetry.sdk.resources import Resource  # noqa: E402
from opentelemetry.sdk.trace import TracerProvider  # noqa: E402
from opentelemetry.sdk.trace.export import BatchSpanProcessor  # noqa: E402
from opentelemetry.trace import SpanKind, Status, StatusCode  # noqa: E402

SERVICE_NAME = "demo-app"
APP_VERSION = os.getenv("APP_VERSION", "dev")
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()
SILENT_PATHS = {"/metrics", "/livez"}
# Трейсинг выключается стандартной переменной SDK: OTEL_SDK_DISABLED=true.
TRACING_ENABLED = os.getenv("OTEL_SDK_DISABLED", "false").strip().lower() != "true"

request_id_ctx: contextvars.ContextVar[str | None] = contextvars.ContextVar("request_id", default=None)


# ----------------------------------------------------------------------------
# Логирование: одна JSON-строка на событие (парсится VictoriaLogs автоматически)
# ----------------------------------------------------------------------------
class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        payload: dict[str, Any] = {
            "ts": datetime.fromtimestamp(record.created, tz=timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname.lower(),
            "logger": record.name,
            "msg": record.getMessage(),
            "service": SERVICE_NAME,
            "version": APP_VERSION,
        }
        request_id = request_id_ctx.get()
        if request_id:
            payload["request_id"] = request_id
        span_ctx = trace.get_current_span().get_span_context()
        if span_ctx.is_valid:
            payload["trace_id"] = format(span_ctx.trace_id, "032x")
            payload["span_id"] = format(span_ctx.span_id, "016x")
        extra = getattr(record, "extra_fields", None)
        if isinstance(extra, dict):
            payload.update(extra)
        if record.exc_info:
            payload["exception"] = self.formatException(record.exc_info)
        return json.dumps(payload, ensure_ascii=False, default=str)


def setup_logging() -> None:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())
    root = logging.getLogger()
    root.handlers[:] = [handler]
    root.setLevel(LOG_LEVEL)
    for name in ("uvicorn", "uvicorn.error", "uvicorn.access"):
        lg = logging.getLogger(name)
        lg.handlers = []
        lg.propagate = True
    logging.getLogger("psycopg.pool").setLevel(logging.WARNING)


setup_logging()
logger = logging.getLogger("demo_app")


def log_event(level: int, msg: str, **fields: Any) -> None:
    logger.log(level, msg, extra={"extra_fields": fields})


# ----------------------------------------------------------------------------
# Трейсинг OpenTelemetry. Endpoint, sampler и атрибуты ресурса берутся из
# стандартных переменных OTEL_* (см. docker-compose.yml, сервис demo-app).
# ----------------------------------------------------------------------------
def setup_tracing() -> None:
    if not TRACING_ENABLED:
        return
    resource = Resource.create({"service.name": SERVICE_NAME, "service.version": APP_VERSION})
    provider = TracerProvider(resource=resource)
    provider.add_span_processor(BatchSpanProcessor(OTLPSpanExporter()))
    trace.set_tracer_provider(provider)


setup_tracing()
tracer = trace.get_tracer("demo_app")


# ----------------------------------------------------------------------------
# Метрики Prometheus
# ----------------------------------------------------------------------------
HTTP_REQUESTS = Counter(
    "http_requests_total", "Total HTTP requests", ["method", "route", "status"]
)
HTTP_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["method", "route"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0, 10.0),
)
HTTP_IN_PROGRESS = Gauge("http_requests_in_progress", "In-flight HTTP requests", ["method"])
DB_QUERY_LATENCY = Histogram(
    "app_db_query_duration_seconds",
    "Database query latency in seconds",
    ["operation"],
    buckets=(0.001, 0.0025, 0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5),
)
DB_UP = Gauge("app_db_up", "1 if the last background DB health check succeeded")
ITEMS_CREATED = Counter("app_items_created_total", "Items created via API")
CHAOS_ERROR_RATE = Gauge("app_chaos_error_rate", "Injected error probability (0..1)")
CHAOS_LATENCY = Gauge("app_chaos_extra_latency_seconds", "Injected extra latency in seconds")
# Только для chaos-сценария cardinality: метка с уникальными значениями — ровно то,
# чего нельзя делать в настоящих метриках (id запроса, пользователя, URL с параметрами).
CHAOS_CARDINALITY = Gauge(
    "app_chaos_cardinality_series",
    "Synthetic high-cardinality series (chaos scenario: cardinality explosion)",
    ["series_id"],
)
APP_INFO = Gauge("app_info", "Static application info", ["version"])
APP_INFO.labels(version=APP_VERSION).set(1)


# ----------------------------------------------------------------------------
# Конфигурация БД и chaos-состояние
# ----------------------------------------------------------------------------
def read_secret(env_file: str, env_plain: str) -> str:
    path = os.getenv(env_file)
    if path:
        with open(path, encoding="utf-8") as fh:
            return fh.read().strip()
    return os.getenv(env_plain, "")


DB_HOST = os.getenv("DATABASE_HOST", "postgres")
DB_PORT = int(os.getenv("DATABASE_PORT", "5432"))
DB_NAME = os.getenv("DATABASE_NAME", "demo")

DB_CONNINFO = make_conninfo(
    host=DB_HOST,
    port=DB_PORT,
    dbname=DB_NAME,
    user=os.getenv("DATABASE_USER", "app"),
    password=read_secret("DATABASE_PASSWORD_FILE", "DATABASE_PASSWORD"),
    connect_timeout=3,
    application_name=SERVICE_NAME,
)

pool = AsyncConnectionPool(conninfo=DB_CONNINFO, min_size=1, max_size=10, timeout=5, open=False)


class ChaosState:
    def __init__(self) -> None:
        self.error_rate = 0.0
        self.extra_latency_s = 0.0
        self.until = 0.0
        self.cardinality = 0
        self.cardinality_until = 0.0

    def active(self) -> bool:
        return time.time() < self.until

    def set(self, error_rate: float, extra_latency_ms: int, duration_s: int) -> None:
        self.error_rate = error_rate
        self.extra_latency_s = extra_latency_ms / 1000.0
        self.until = time.time() + duration_s
        self.publish()

    def reset(self) -> None:
        self.error_rate = 0.0
        self.extra_latency_s = 0.0
        self.until = 0.0
        self.clear_cardinality()
        self.publish()

    def set_cardinality(self, series: int, duration_s: int) -> None:
        CHAOS_CARDINALITY.clear()
        for i in range(series):
            CHAOS_CARDINALITY.labels(series_id=f"s{i:05d}").set(1)
        self.cardinality = series
        self.cardinality_until = time.time() + duration_s

    def clear_cardinality(self) -> None:
        CHAOS_CARDINALITY.clear()
        self.cardinality = 0
        self.cardinality_until = 0.0

    def publish(self) -> None:
        on = self.active()
        CHAOS_ERROR_RATE.set(self.error_rate if on else 0.0)
        CHAOS_LATENCY.set(self.extra_latency_s if on else 0.0)
        if self.cardinality and time.time() >= self.cardinality_until:
            self.clear_cardinality()
            log_event(logging.WARNING, "chaos: cardinality series expired")

    def as_dict(self) -> dict[str, Any]:
        return {
            "active": self.active(),
            "error_rate": self.error_rate,
            "extra_latency_ms": int(self.extra_latency_s * 1000),
            "seconds_left": max(0, int(self.until - time.time())),
            "cardinality_series": self.cardinality,
            "cardinality_seconds_left": max(0, int(self.cardinality_until - time.time())) if self.cardinality else 0,
        }


chaos = ChaosState()


async def db_query(operation: str, query: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
    start = time.perf_counter()
    # Клиентский спан БД (семантические соглашения OTel для баз данных).
    with tracer.start_as_current_span(f"{operation} demo", kind=SpanKind.CLIENT) as span:
        span.set_attribute("db.system.name", "postgresql")
        span.set_attribute("db.namespace", DB_NAME)
        span.set_attribute("db.operation.name", operation)
        span.set_attribute("db.query.text", query)
        span.set_attribute("server.address", DB_HOST)
        span.set_attribute("server.port", DB_PORT)
        span.set_attribute("peer.service", "postgres")
        try:
            async with pool.connection() as conn:
                async with conn.cursor(row_factory=dict_row) as cur:
                    await cur.execute(query, params)
                    if cur.description is None:
                        return []
                    rows = await cur.fetchall()
                    span.set_attribute("db.response.returned_rows", len(rows))
                    return rows
        except (psycopg.Error, PoolTimeout) as exc:
            span.record_exception(exc)
            span.set_status(Status(StatusCode.ERROR, type(exc).__name__))
            log_event(logging.ERROR, "database error", operation=operation, error=str(exc))
            raise HTTPException(status_code=503, detail="database unavailable") from exc
        finally:
            DB_QUERY_LATENCY.labels(operation=operation).observe(time.perf_counter() - start)


async def background_maintenance() -> None:
    """Пинг БД каждые 10 с (метрика app_db_up) и истечение chaos-режима."""
    was_up: bool | None = None
    while True:
        up = False
        try:
            async with pool.connection(timeout=3) as conn:
                await conn.execute("SELECT 1")
            up = True
        except Exception as exc:  # noqa: BLE001 - любая ошибка = БД недоступна
            if was_up is not False:
                log_event(logging.ERROR, "db health check failed", error=str(exc))
        if up and was_up is False:
            log_event(logging.INFO, "db connection restored")
        was_up = up
        DB_UP.set(1 if up else 0)
        chaos.publish()
        await asyncio.sleep(10)


@asynccontextmanager
async def lifespan(_: FastAPI):
    await pool.open(wait=False)
    task = asyncio.create_task(background_maintenance())
    log_event(logging.INFO, "demo-app started", version=APP_VERSION, db_host=DB_HOST, tracing=TRACING_ENABLED)
    try:
        yield
    finally:
        task.cancel()
        await pool.close()
        log_event(logging.INFO, "demo-app stopped")


app = FastAPI(title="obs-lab demo-app", version=APP_VERSION, lifespan=lifespan, docs_url="/docs", redoc_url=None)
if TRACING_ENABLED:
    # Серверный спан на каждый запрос; служебные /livez и /metrics не трассируются.
    FastAPIInstrumentor.instrument_app(app, excluded_urls="livez,metrics")


# ----------------------------------------------------------------------------
# Middleware: request_id, RED-метрики, access-лог
# ----------------------------------------------------------------------------
@app.middleware("http")
async def telemetry_middleware(request: Request, call_next):
    request_id = request.headers.get("x-request-id") or uuid.uuid4().hex
    token = request_id_ctx.set(request_id)
    # Серверный спан (его открыл OpenTelemetry-middleware снаружи) получает
    # request_id: трейс находится и по trace_id из лога, и по request_id.
    server_span = trace.get_current_span()
    server_span.set_attribute("app.request_id", request_id)
    span_ctx = server_span.get_span_context()
    trace_id = format(span_ctx.trace_id, "032x") if span_ctx.is_valid else None
    method = request.method
    path = request.url.path
    start = time.perf_counter()
    HTTP_IN_PROGRESS.labels(method=method).inc()
    try:
        try:
            response = await call_next(request)
        except Exception:  # noqa: BLE001 - превращаем любую ошибку в 500 с request_id
            logger.exception("unhandled exception")
            response = JSONResponse({"error": "internal_error", "request_id": request_id}, status_code=500)
        elapsed = time.perf_counter() - start
        route = request.scope.get("route")
        route_label = getattr(route, "path", "unmatched")
        status = response.status_code
        if path not in SILENT_PATHS:
            HTTP_REQUESTS.labels(method=method, route=route_label, status=str(status)).inc()
            HTTP_LATENCY.labels(method=method, route=route_label).observe(elapsed)
            level = logging.ERROR if status >= 500 else logging.WARNING if status >= 400 else logging.INFO
            log_event(
                level,
                "request completed",
                method=method,
                path=path,
                route=route_label,
                status=status,
                duration_ms=round(elapsed * 1000, 2),
                client_ip=request.headers.get("x-real-ip") or (request.client.host if request.client else None),
                user_agent=request.headers.get("user-agent"),
            )
        response.headers["X-Request-ID"] = request_id
        if trace_id:
            response.headers["X-Trace-ID"] = trace_id
        return response
    finally:
        HTTP_IN_PROGRESS.labels(method=method).dec()
        request_id_ctx.reset(token)


# ----------------------------------------------------------------------------
# Служебные эндпоинты
# ----------------------------------------------------------------------------
@app.get("/livez")
async def livez() -> dict[str, str]:
    return {"status": "alive"}


@app.get("/health")
async def health() -> JSONResponse:
    try:
        async with pool.connection(timeout=2) as conn:
            await conn.execute("SELECT 1")
        return JSONResponse({"status": "ok", "db": "up", "version": APP_VERSION})
    except Exception as exc:  # noqa: BLE001
        log_event(logging.WARNING, "health check: db down", error=str(exc))
        return JSONResponse({"status": "degraded", "db": "down", "version": APP_VERSION}, status_code=503)


@app.get("/metrics")
async def metrics() -> Response:
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)


# ----------------------------------------------------------------------------
# Бизнес-API (+ chaos-инъекции для всех /api/*)
# ----------------------------------------------------------------------------
async def chaos_guard() -> None:
    if not chaos.active():
        return
    if chaos.extra_latency_s > 0:
        await asyncio.sleep(chaos.extra_latency_s)
    if random.random() < chaos.error_rate:  # noqa: S311 - не криптография
        trace.get_current_span().add_event("chaos.injected_failure", {"chaos.error_rate": chaos.error_rate})
        log_event(logging.WARNING, "chaos: injected failure", error_rate=chaos.error_rate)
        raise HTTPException(status_code=503, detail="chaos: injected failure")


api = APIRouter(prefix="/api", dependencies=[Depends(chaos_guard)])


class ItemIn(BaseModel):
    name: str = Field(min_length=1, max_length=200)


@api.get("/items")
async def list_items(limit: int = Query(20, ge=1, le=200)) -> list[dict[str, Any]]:
    return await db_query(
        "select_items",
        "SELECT id, name, created_at FROM items ORDER BY id DESC LIMIT %s",
        (limit,),
    )


@api.get("/items/{item_id}")
async def get_item(item_id: int) -> dict[str, Any]:
    rows = await db_query("select_item", "SELECT id, name, created_at FROM items WHERE id = %s", (item_id,))
    if not rows:
        raise HTTPException(status_code=404, detail="item not found")
    return rows[0]


@api.post("/items", status_code=201)
async def create_item(item: ItemIn) -> dict[str, Any]:
    rows = await db_query(
        "insert_item",
        "INSERT INTO items (name) VALUES (%s) RETURNING id, name, created_at",
        (item.name,),
    )
    ITEMS_CREATED.inc()
    return rows[0]


@api.get("/slow")
async def slow(ms: int = Query(1000, ge=0, le=10000)) -> dict[str, Any]:
    await asyncio.sleep(ms / 1000)
    return {"slept_ms": ms}


@api.get("/error")
async def error(
    code: int = Query(500, ge=400, le=599),
    probability: float = Query(1.0, ge=0.0, le=1.0),
) -> dict[str, Any]:
    if random.random() < probability:  # noqa: S311
        log_event(logging.WARNING, "synthetic error requested", code=code)
        raise HTTPException(status_code=code, detail="synthetic error")
    return {"status": "lucky", "probability": probability}


def burn_cpu(ms: int) -> int:
    deadline = time.perf_counter() + ms / 1000
    counter = 0
    while time.perf_counter() < deadline:
        counter += 1
    return counter


@api.get("/cpu")
async def cpu(ms: int = Query(200, ge=1, le=2000)) -> dict[str, Any]:
    iterations = await asyncio.to_thread(burn_cpu, ms)
    return {"burned_ms": ms, "iterations": iterations}


app.include_router(api)


# ----------------------------------------------------------------------------
# Chaos-управление (снаружи закрыто nginx: location /admin/ -> 403)
# ----------------------------------------------------------------------------
class ChaosIn(BaseModel):
    error_rate: float = Field(0.5, ge=0.0, le=1.0)
    extra_latency_ms: int = Field(0, ge=0, le=10000)
    duration_s: int = Field(300, ge=1, le=3600)


@app.get("/admin/chaos")
async def chaos_get() -> dict[str, Any]:
    return chaos.as_dict()


@app.post("/admin/chaos")
async def chaos_set(cfg: ChaosIn) -> dict[str, Any]:
    chaos.set(cfg.error_rate, cfg.extra_latency_ms, cfg.duration_s)
    log_event(logging.WARNING, "chaos mode enabled", **cfg.model_dump())
    return chaos.as_dict()


@app.delete("/admin/chaos")
async def chaos_reset() -> dict[str, Any]:
    chaos.reset()
    log_event(logging.WARNING, "chaos mode disabled")
    return chaos.as_dict()


class CardinalityIn(BaseModel):
    # Верхняя граница защищает сам demo-app: 20000 рядов ≈ 1.5 МБ ответа /metrics.
    series: int = Field(5000, ge=1, le=20000)
    duration_s: int = Field(300, ge=1, le=3600)


@app.post("/admin/chaos/cardinality")
async def chaos_cardinality_set(cfg: CardinalityIn) -> dict[str, Any]:
    chaos.set_cardinality(cfg.series, cfg.duration_s)
    log_event(logging.WARNING, "chaos: cardinality explosion enabled", **cfg.model_dump())
    return chaos.as_dict()


@app.delete("/admin/chaos/cardinality")
async def chaos_cardinality_reset() -> dict[str, Any]:
    chaos.clear_cardinality()
    log_event(logging.WARNING, "chaos: cardinality series removed")
    return chaos.as_dict()


if __name__ == "__main__":
    uvicorn.run(
        app,
        host="0.0.0.0",  # noqa: S104 - внутри контейнера
        port=int(os.getenv("PORT", "8000")),
        log_config=None,
        access_log=False,
        proxy_headers=True,
        forwarded_allow_ips="*",
        server_header=False,
        workers=1,
    )
```

</details>

<details>
<summary><code>app/requirements.txt</code></summary>

```text
# Зависимости демо-приложения (точные версии; обновление: Renovate, см. renovate.json).
fastapi==0.116.1
pydantic==2.11.7
uvicorn==0.35.0
psycopg[binary]==3.2.9
psycopg-pool==3.2.6
prometheus-client==0.22.1
# OpenTelemetry (трейсы -> Alloy OTLP/HTTP -> VictoriaTraces).
# Ядро (api/sdk/exporter) и contrib-инструментация выпускаются парами:
# 1.46.1 <-> 0.67b1 (opentelemetry-semantic-conventions закреплён этими пакетами).
opentelemetry-api==1.46.1
opentelemetry-sdk==1.46.1
opentelemetry-exporter-otlp-proto-http==1.46.1
opentelemetry-instrumentation-fastapi==0.67b1
```

</details>

<details>
<summary><code>ci/detection-jobs.txt</code></summary>

```text
# =============================================================================
# ci/detection-jobs.txt — job-ы для алертов, у которых scripts/detection-model.sh
# не может разрешить job ни в выражении, ни через recording rules. Без записи
# здесь модель падает (make lint: model) вместо того, чтобы молча подставить
# глобальный scrape_interval и занизить границу (ревью 1.3).
# Формат: Алерт  job[,job2]|-|*vmagent  # почему
#   -        — scrape нет (данные пишутся прямо в TSDB);
#   *vmagent — все job-ы vmagent.yml (служебные метрики есть у каждой цели); S — худший интервал.
# Лучший фикс — назвать job в селекторе правила; запись здесь — только когда это невозможно.
# =============================================================================
ChaosE2ETest                     -  # триггер obs_chaos_e2e_trigger пишет chaos-test.sh через import API
VMComponentErrorLogs             victoriametrics,vmagent,vmalert,vmalert-logs,victorialogs,victoriatraces  # vm_log_messages_total отдают все компоненты Victoria*
ScrapeTargetSeriesLimitExceeded  *vmagent  # scrape_series_* vmagent создаёт для каждой цели
ScrapeTargetSeriesNearLimit      *vmagent  # то же
TlsCertExpiringSoon              blackbox-http,blackbox-http-auth  # probe_ssl_* — у HTTP-проб; scope="external" правило исключает
```

</details>

<details>
<summary><code>ci/label-allowlist.txt</code></summary>

```text
# ci/label-allowlist.txt — метки с неограниченным доменом, разрешённые осознанно.
# Формат: источник метка  # почему это безопасно (scripts/label-lint.sh)
app:app_chaos_cardinality_series series_id  # только для make chaos-cardinality: взрыв кардинальности намеренный, его ограничивает series_limit: 2000 у job demo-app
```

</details>

<details>
<summary><code>ci/label-baseline.txt</code></summary>

```text
# ci/label-baseline.txt — известные измерения меток (scripts/label-lint.sh --update).
# Новая строка в диффе = новое измерение: ревьюер проверяет, что домен значений ограничен.
alloy	compose_project
alloy	container
alloy	detected_level
alloy	host
alloy	job
alloy	service
alloy	stream
alloy	syslog_identifier
alloy	unit
app:app_chaos_cardinality_series	series_id
app:app_db_query_duration_seconds	operation
app:app_info	version
app:http_request_duration_seconds	method
app:http_request_duration_seconds	route
app:http_requests_in_progress	method
app:http_requests_total	method
app:http_requests_total	route
app:http_requests_total	status
rules:alerts-app.yml	service
rules:alerts-app.yml	severity
rules:alerts-blackbox.yml	severity
rules:alerts-chaos.yml	chaos
rules:alerts-chaos.yml	severity
rules:alerts-containers.yml	severity
rules:alerts-host.yml	severity
rules:alerts-postgres.yml	severity
rules:alerts-selfmon.yml	service
rules:alerts-selfmon.yml	severity
rules:alerts-selfmon.yml	window
rules:logs-alerts.yml	service
rules:logs-alerts.yml	severity
rules:slo-demo-app.yml	service
rules:slo-demo-app.yml	severity
rules:slo-demo-app.yml	slo
vmagent:alertmanager	service
vmagent:alloy	service
vmagent:blackbox-dns	scope
vmagent:blackbox-dns	service
vmagent:blackbox-exporter	service
vmagent:blackbox-http	instance
vmagent:blackbox-http	service
vmagent:blackbox-http-auth	service
vmagent:blackbox-http-external	scope
vmagent:blackbox-http-external	service
vmagent:blackbox-icmp	scope
vmagent:blackbox-icmp	service
vmagent:blackbox-tcp	scope
vmagent:blackbox-tcp	service
vmagent:cadvisor	service
vmagent:demo-app	service
vmagent:grafana	service
vmagent:node	instance
vmagent:node	service
vmagent:postgres	service
vmagent:victorialogs	service
vmagent:victoriametrics	service
vmagent:victoriatraces	service
vmagent:vmagent	service
vmagent:vmalert	service
vmagent:vmalert-logs	service
```

</details>

<details>
<summary><code>ci/tool-versions.env</code></summary>

```dotenv
# =============================================================================
# ci/tool-versions.env — версии образов инструментов статических проверок.
# Используется scripts/lint.sh (локально, make lint) и продублирован в
# .gitlab-ci.yml (variables). Совпадение проверяет `scripts/lint.sh versions`.
# Образы самого стека (vmalert, alertmanager, alloy, nginx) берутся из
# docker-compose.yml — там единственный источник их версий.
# VMALERT_TOOL_IMAGE обязан иметь тот же тег, что VictoriaMetrics-компоненты
# в docker-compose.yml (проверяет `scripts/lint.sh versions`).
# Trivy закреплён точной версией: в марте 2026 были скомпрометированы релизы
# 0.69.4-0.69.6 и тег latest — никогда не используйте плавающие теги сканеров.
# =============================================================================
TERRAFORM_IMAGE=hashicorp/terraform:1.12.2
TFLINT_IMAGE=ghcr.io/terraform-linters/tflint:v0.58.0
SHELLCHECK_IMAGE=koalaman/shellcheck-alpine:v0.11.0
PYTHON_IMAGE=python:3.12.11-slim-bookworm
YAMLLINT_VERSION=1.37.1
DOCKER_CLI_IMAGE=docker:28.3.3-cli
ALPINE_IMAGE=alpine:3.22.2
NGINX_CI_IMAGE=nginx:1.30.6-alpine
VMALERT_TOOL_IMAGE=victoriametrics/vmalert-tool:v1.158.0
TRIVY_IMAGE=aquasec/trivy:0.77.0
GITLEAKS_IMAGE=ghcr.io/gitleaks/gitleaks:v8.30.1
```

</details>

<details>
<summary><code>cloud-init/meta-data</code></summary>

```yaml
instance-id: obs-lab-001
local-hostname: obs-lab
```

</details>

<details>
<summary><code>cloud-init/network-config.example</code></summary>

```yaml
# =============================================================================
# cloud-init/network-config.example — Netplan v2 для NoCloud.
# Схема по умолчанию: 2 сетевых адаптера VM.
#   1) NAT       — выход в интернет (DHCP), в VirtualBox обычно enp0s3;
#   2) Host-Only — статический IP 192.168.56.10/24, в VirtualBox обычно enp0s8.
# В KVM/libvirt имена другие (enp1s0, enp2s0) — проверьте `ip -br link` и
# замените имена интерфейсов ниже. Для Bridged-режима оставьте один адаптер
# со статическим адресом из вашей LAN + gateway и nameservers.
# ГДЕ МЕНЯТЬ IP: здесь + terraform/terraform.tfvars (vm_host) + make.env (VM_IP).
# =============================================================================
version: 2
ethernets:
  enp0s3:
    dhcp4: true
    dhcp4-overrides:
      route-metric: 100
  enp0s8:
    dhcp4: false
    addresses:
      - 192.168.56.10/24
```

</details>

<details>
<summary><code>cloud-init/user-data.example</code></summary>

```yaml
#cloud-config
# =============================================================================
# cloud-init/user-data.example — NoCloud user-data для автоматической
# инициализации Ubuntu Server 24.04 LTS (cloud image) под Observability Lab.
#
# Что делает:
#   * задаёт hostname/часовой пояс;
#   * создаёт пользователя ops (sudo, вход ТОЛЬКО по SSH-ключу);
#   * отключает парольный вход по SSH и вход root;
#   * ставит минимальный набор пакетов (дальше работает scripts/vm-bootstrap.sh).
#
# ПЕРЕД ИСПОЛЬЗОВАНИЕМ: замените строку CHANGE_ME_PASTE_YOUR_PUBLIC_KEY
# на содержимое ~/.ssh/obs-lab_ed25519.pub с хост-машины.
# Сборка seed-ISO и примеры для KVM / VirtualBox / Multipass — см. README.md.
# =============================================================================
hostname: obs-lab
# fqdn не задаём: имя VM не зависит от lab_domain (его можно сменить, Troubleshooting 9.3),
# а имена стенда (grafana.<домен> и т.д.) обслуживает nginx, не hostname.
manage_etc_hosts: true
timezone: UTC
locale: en_US.UTF-8

ssh_pwauth: false
disable_root: true

users:
  - name: ops
    gecos: Observability Lab Operator
    groups: [sudo]
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    lock_passwd: true
    ssh_authorized_keys:
      - "ssh-ed25519 CHANGE_ME_PASTE_YOUR_PUBLIC_KEY obs-lab"

package_update: true
package_upgrade: false
packages:
  - ca-certificates
  - curl
  - git
  - jq
  - make
  - rsync

write_files:
  - path: /etc/obs-lab/cloud-init.info
    owner: root:root
    permissions: "0644"
    content: |
      Этот хост инициализирован cloud-init (cloud-init/user-data.example).
      Следующий шаг: make bootstrap BOOTSTRAP_USER=ops (с хост-машины).

# SSH включён в облачном образе по умолчанию (на Ubuntu 24.04 — через ssh.socket);
# порт и жёсткие настройки задаёт vm-bootstrap.sh с учётом socket activation.
runcmd:
  - [sh, -c, "echo obs-lab: cloud-init runcmd выполнен > /var/log/obs-lab-cloud-init.log"]

final_message: "obs-lab: cloud-init завершён за $UPTIME секунд"
```

</details>

<details>
<summary><code>configs/alertmanager/alertmanager.offline.yml</code></summary>

```yaml
# =============================================================================
# alertmanager.offline.yml — полностью офлайн-режим (ALERTMANAGER_CONFIG=
# alertmanager.offline.yml, профиль Compose "offline"). Уведомления уходят по
# SMTP в локальный Mailpit; просмотр: https://alerts.<домен>/mailpit/
# Маршрутизация и inhibit_rules — те же, что в режиме telegram.
# =============================================================================
global:
  resolve_timeout: 5m
  smtp_smarthost: "mailpit:1025"
  # Адреса офлайн-режима не зависят от LAB_DOMAIN: Mailpit принимает любые, а зона
  # .invalid зарезервирована (RFC 2606) — даже при ошибочном smarthost письмо наружу не уйдёт.
  smtp_from: "alertmanager@obs-lab.invalid"
  smtp_hello: "alertmanager.obs-lab.invalid"
  smtp_require_tls: false

templates:
  - /etc/alertmanager/templates/*.tmpl

route:
  receiver: mail-warning
  group_by: ["alertname", "service", "severity"]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - receiver: blackhole
      matchers:
        - alertname=~"Watchdog|LogsWatchdog"

    - receiver: mail-warning
      matchers:
        - alertname="ChaosE2ETest"
      group_by: ["alertname", "test_id"]
      group_wait: 5s
      group_interval: 15s
      repeat_interval: 1h

    - receiver: mail-critical
      matchers:
        - severity="critical"
      group_wait: 10s
      group_interval: 2m
      repeat_interval: 1h

    - receiver: mail-warning
      matchers:
        - severity="warning"

    # info не будит ночью и в выходные (mute_time_intervals): алерты копятся
    # и уходят после окончания тихих часов, если всё ещё активны.
    - receiver: mail-info
      matchers:
        - severity="info"
      group_interval: 15m
      repeat_interval: 24h
      mute_time_intervals:
        - quiet-hours

# Тихие часы по локальному времени контейнера Alertmanager (переменная TZ из .env;
# если в образе нет данных о зоне TZ, Go использует UTC — см. README, Troubleshooting).
time_intervals:
  - name: quiet-hours
    time_intervals:
      - times:
          - start_time: "22:00"
            end_time: "24:00"
          - start_time: "00:00"
            end_time: "08:00"
        location: Local
      - weekdays: ["saturday", "sunday"]
        location: Local

inhibit_rules:
  - source_matchers:
      - severity="critical"
    target_matchers:
      - severity=~"warning|info"
    equal: ["alertname", "instance", "service", "mountpoint"]

  - source_matchers:
      - alertname="DemoAppDown"
    target_matchers:
      - service="demo-app"
      - alertname!="DemoAppDown"

  - source_matchers:
      - alertname="PostgresDown"
    target_matchers:
      - alertname=~"DemoAppDbUnhealthy|DemoAppHigh5xxRate|DemoAppHighLatencyP95|PostgresTooManyConnections|PostgresLowCacheHitRatio"

  - source_matchers:
      - alertname="HostExporterDown"
    target_matchers:
      - alertname=~"Host.+"
      - alertname!="HostExporterDown"

  - source_matchers:
      - alertname="InternetEgressDown"
    target_matchers:
      - alertname=~"ExternalEndpointUnreachable|ExternalDnsProbeFailed"

receivers:
  - name: blackhole

  - name: mail-critical
    email_configs:
      - to: "oncall-critical@obs-lab.invalid"
        send_resolved: true
        headers:
          Subject: '{{ template "email.obs.subject" . }}'
        html: '{{ template "email.obs.html" . }}'
        text: '{{ template "email.obs.text" . }}'

  - name: mail-warning
    email_configs:
      - to: "oncall-warning@obs-lab.invalid"
        send_resolved: true
        headers:
          Subject: '{{ template "email.obs.subject" . }}'
        html: '{{ template "email.obs.html" . }}'
        text: '{{ template "email.obs.text" . }}'

  - name: mail-info
    email_configs:
      - to: "oncall-info@obs-lab.invalid"
        send_resolved: true
        headers:
          Subject: '{{ template "email.obs.subject" . }}'
        html: '{{ template "email.obs.html" . }}'
        text: '{{ template "email.obs.text" . }}'
```

</details>

<details>
<summary><code>configs/alertmanager/alertmanager.yml</code></summary>

```yaml
# =============================================================================
# alertmanager.yml — режим telegram (ALERTMANAGER_CONFIG=alertmanager.yml).
# Токен и chat_id читаются из Docker secrets (bot_token_file / chat_id_file,
# Alertmanager >= 0.31). Работает через обычный исходящий NAT VM:
# белый IP и проброс портов НЕ нужны (Alertmanager сам ходит в api.telegram.org).
# Проверка: make lint (amtool check-config).
# =============================================================================
global:
  resolve_timeout: 5m
  telegram_api_url: "https://api.telegram.org"

templates:
  - /etc/alertmanager/templates/*.tmpl

route:
  receiver: telegram-warning
  group_by: ["alertname", "service", "severity"]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    # Heartbeat-алерты никуда не шлём (alerts-selfmon.yml, rules-logs/logs-alerts.yml).
    - receiver: blackhole
      matchers:
        - alertname=~"Watchdog|LogsWatchdog"

    # Сквозной тест доставки: быстрые тайминги, чтобы resolved пришёл за ~30 с.
    - receiver: telegram-warning
      matchers:
        - alertname="ChaosE2ETest"
      group_by: ["alertname", "test_id"]
      group_wait: 5s
      group_interval: 15s
      repeat_interval: 1h

    - receiver: telegram-critical
      matchers:
        - severity="critical"
      group_wait: 10s
      group_interval: 2m
      repeat_interval: 1h

    - receiver: telegram-warning
      matchers:
        - severity="warning"

    # info не будит ночью и в выходные (mute_time_intervals): алерты копятся
    # и уходят после окончания тихих часов, если всё ещё активны.
    - receiver: telegram-info
      matchers:
        - severity="info"
      group_interval: 15m
      repeat_interval: 24h
      mute_time_intervals:
        - quiet-hours

# Тихие часы по локальному времени контейнера Alertmanager (переменная TZ из .env;
# если в образе нет данных о зоне TZ, Go использует UTC — см. README, Troubleshooting).
time_intervals:
  - name: quiet-hours
    time_intervals:
      - times:
          - start_time: "22:00"
            end_time: "24:00"
          - start_time: "00:00"
            end_time: "08:00"
        location: Local
      - weekdays: ["saturday", "sunday"]
        location: Local

inhibit_rules:
  # critical подавляет warning/info с тем же именем алерта и объектом.
  - source_matchers:
      - severity="critical"
    target_matchers:
      - severity=~"warning|info"
    equal: ["alertname", "instance", "service", "mountpoint"]

  # Приложение лежит целиком -> симптомы (5xx, latency, пробы, БД из приложения) не шлём.
  - source_matchers:
      - alertname="DemoAppDown"
    target_matchers:
      - service="demo-app"
      - alertname!="DemoAppDown"

  # БД недоступна -> ошибки приложения являются следствием.
  - source_matchers:
      - alertname="PostgresDown"
    target_matchers:
      - alertname=~"DemoAppDbUnhealthy|DemoAppHigh5xxRate|DemoAppHighLatencyP95|PostgresTooManyConnections|PostgresLowCacheHitRatio"

  # Нет метрик хоста -> остальные Host*-алерты недостоверны.
  - source_matchers:
      - alertname="HostExporterDown"
    target_matchers:
      - alertname=~"Host.+"
      - alertname!="HostExporterDown"

  # Нет выхода в интернет -> недоступность Telegram/DNS — следствие.
  - source_matchers:
      - alertname="InternetEgressDown"
    target_matchers:
      - alertname=~"ExternalEndpointUnreachable|ExternalDnsProbeFailed"

receivers:
  - name: blackhole

  - name: telegram-critical
    telegram_configs:
      - bot_token_file: /run/secrets/telegram_bot_token
        chat_id_file: /run/secrets/telegram_chat_id
        parse_mode: HTML
        message: '{{ template "telegram.obs.message" . }}'
        send_resolved: true
        disable_notifications: false

  - name: telegram-warning
    telegram_configs:
      - bot_token_file: /run/secrets/telegram_bot_token
        chat_id_file: /run/secrets/telegram_chat_id
        parse_mode: HTML
        message: '{{ template "telegram.obs.message" . }}'
        send_resolved: true
        disable_notifications: false

  # info — без звука (disable_notifications).
  - name: telegram-info
    telegram_configs:
      - bot_token_file: /run/secrets/telegram_bot_token
        chat_id_file: /run/secrets/telegram_chat_id
        parse_mode: HTML
        message: '{{ template "telegram.obs.message" . }}'
        send_resolved: true
        disable_notifications: true
```

</details>

<details>
<summary><code>configs/alertmanager/templates/email.tmpl</code></summary>

```gotemplate
{{/* configs/alertmanager/templates/email.tmpl — письма офлайн-режима (Mailpit). */}}

{{ define "email.obs.subject" -}}
[{{ .Status | toUpper }}{{ if eq .Status "firing" }}:{{ .Alerts.Firing | len }}{{ end }}] {{ .CommonLabels.alertname }}{{ with .CommonLabels.severity }} ({{ . }}){{ end }}{{ with .CommonLabels.test_id }} test_id={{ . }}{{ end }}
{{- end }}

{{ define "email.obs.text" -}}
Status: {{ .Status | toUpper }}
Alert:  {{ .CommonLabels.alertname }}
{{ range .Alerts -}}
----------------------------------------
[{{ .Status | toUpper }}] {{ .Annotations.summary }}
{{ .Annotations.description }}
Labels:
{{ range .Labels.SortedPairs }}  {{ .Name }} = {{ .Value }}
{{ end -}}
Since:  {{ .StartsAt.Format "2006-01-02 15:04:05 MST" }}
{{ if eq .Status "resolved" }}Resolved: {{ .EndsAt.Format "2006-01-02 15:04:05 MST" }}
{{ end -}}
Runbook: {{ .Annotations.runbook }}
{{ with .Annotations.runbook_url }}Runbook URL: {{ . }}
{{ end -}}
Source:  {{ .GeneratorURL }}
{{ end -}}
Alertmanager: {{ .ExternalURL }}
{{- end }}

{{ define "email.obs.html" -}}
<!DOCTYPE html>
<html><body style="font-family: sans-serif;">
<h2 style="color: {{ if eq .Status "firing" }}#c0392b{{ else }}#27ae60{{ end }};">
  [{{ .Status | toUpper }}] {{ .CommonLabels.alertname }}
</h2>
{{ range .Alerts }}
<hr>
<p><b>{{ .Annotations.summary }}</b><br>{{ .Annotations.description }}</p>
<table border="1" cellpadding="4" cellspacing="0">
{{ range .Labels.SortedPairs }}<tr><td>{{ .Name }}</td><td>{{ .Value }}</td></tr>
{{ end }}
</table>
<p>Since: {{ .StartsAt.Format "2006-01-02 15:04:05 MST" }}{{ if eq .Status "resolved" }}<br>Resolved: {{ .EndsAt.Format "2006-01-02 15:04:05 MST" }}{{ end }}</p>
<p>Runbook: {{ .Annotations.runbook }}{{ with .Annotations.runbook_url }}<br><a href="{{ . }}">Runbook (подробно)</a>{{ end }}<br><a href="{{ .GeneratorURL }}">Source</a></p>
{{ end }}
<p><a href="{{ .ExternalURL }}">Alertmanager</a></p>
</body></html>
{{- end }}
```

</details>

<details>
<summary><code>configs/alertmanager/templates/telegram.tmpl</code></summary>

```gotemplate
{{/*
  configs/alertmanager/templates/telegram.tmpl — сообщения Telegram (parse_mode: HTML).
  Все пользовательские значения экранируются через html.
  Ссылка на Grafana выводится из ExternalURL Alertmanager: alerts.<домен> -> grafana.<домен>.
  Лимит Telegram — 4096 символов: в сообщение попадают первые 10 алертов группы,
  остальные видны в Alertmanager (Alertmanager обрезает длинный текст сам, но обрезка
  посреди HTML-тега ломает разметку — поэтому ограничиваем заранее).
*/}}

{{ define "telegram.obs.severity_icon" -}}
{{- if eq . "critical" }}🟥{{ else if eq . "warning" }}🟧{{ else if eq . "info" }}🟦{{ else }}⬜{{ end -}}
{{- end }}

{{ define "telegram.obs.message" -}}
{{- $grafana := reReplaceAll "://alerts\\." "://grafana." .ExternalURL -}}
{{ if eq .Status "firing" }}🔥 <b>FIRING</b>{{ else }}✅ <b>RESOLVED</b>{{ end }} · <b>{{ .CommonLabels.alertname | html }}</b> ({{ len .Alerts }})
{{- with .CommonLabels.severity }}
Severity: {{ template "telegram.obs.severity_icon" . }} <code>{{ . | html }}</code>{{ end }}
{{- with .CommonLabels.env }} · env: <code>{{ . | html }}</code>{{ end }}
{{- with .CommonLabels.slo }} · SLO: <code>{{ . | html }}</code>{{ end }}
{{ range $i, $alert := .Alerts }}{{ if lt $i 10 }}
━━━━━━━━━━━━
{{ if eq $alert.Status "firing" }}🔥{{ else }}✅{{ end }} <b>{{ $alert.Annotations.summary | html }}</b>
{{- with $alert.Annotations.description }}
{{ . | html }}{{ end }}
{{- with $alert.Labels.instance }}
• instance: <code>{{ . | html }}</code>{{ end }}
{{- with $alert.Labels.service }}
• service: <code>{{ . | html }}</code>{{ end }}
{{- with $alert.Labels.test_id }}
• test_id: <code>{{ . | html }}</code>{{ end }}
• since: {{ $alert.StartsAt.Format "2006-01-02 15:04:05 MST" }}
{{- if eq $alert.Status "resolved" }}
• resolved: {{ $alert.EndsAt.Format "2006-01-02 15:04:05 MST" }}{{ end }}
{{- with $alert.Annotations.runbook }}
🛠 {{ . | html }}{{ end }}
{{- with $alert.Annotations.runbook_url }}
📘 <a href="{{ . | html }}">Runbook</a>{{ end }}
{{- if $alert.Annotations.dashboard_uid }}
📊 <a href="{{ $grafana }}/d/{{ $alert.Annotations.dashboard_uid | urlquery }}">Dashboard</a>{{ end }}
🔎 <a href="{{ $alert.GeneratorURL | html }}">Source</a>
{{- end }}{{ end }}
{{- if gt (len .Alerts) 10 }}

… показаны 10 из {{ len .Alerts }} алертов группы — полный список в Alertmanager.
{{- end }}

🔕 <a href="{{ .ExternalURL }}/#/silences/new?filter=%7Balertname%3D%22{{ .CommonLabels.alertname | urlquery }}%22%7D">Silence</a>
{{- end }}
```

</details>

<details>
<summary><code>configs/alloy/config.alloy</code></summary>

```hcl
// =============================================================================
// configs/alloy/config.alloy — сбор логов в VictoriaLogs (Loki push API)
// и приём трейсов OTLP с отправкой в VictoriaTraces.
//
// Источники логов:
//   1. Docker-контейнеры — через docker-socket-proxy (только GET /containers*),
//      метки: service (Compose), container, stream, compose_project, host.
//   2. systemd journald VM (включая sshd/sudo — аналог auth.log): unit,
//      syslog_identifier, detected_level, host.
// Обработка: JSON-парсинг (stage.json) и logfmt-regex -> метка detected_level;
// отброс шумных health-check строк nginx.
// VictoriaLogs сам разбирает JSON-строку сообщения в отдельные поля
// (request_id, trace_id, status, duration_ms и другие), метки Loki — stream-поля.
//
// Трейсы: OTLP gRPC :4317 / HTTP :4318 (demo-app в сети app) -> memory_limiter ->
// batch -> OTLP/HTTP в VictoriaTraces (/insert/opentelemetry/v1/traces).
// Все компоненты — уровня generally-available (--stability.level в compose).
// =============================================================================

logging {
  level  = "info"
  format = "json"
}

// ----------------------------- Docker --------------------------------------
discovery.docker "containers" {
  host             = "tcp://docker-socket-proxy:2375"
  refresh_interval = "15s"
}

discovery.relabel "containers" {
  targets = []

  rule {
    source_labels = ["__meta_docker_container_name"]
    regex         = "/(.*)"
    target_label  = "container"
  }

  rule {
    source_labels = ["__meta_docker_container_label_com_docker_compose_service"]
    target_label  = "service"
  }

  rule {
    source_labels = ["__meta_docker_container_label_com_docker_compose_project"]
    target_label  = "compose_project"
  }

  rule {
    source_labels = ["__meta_docker_container_log_stream"]
    target_label  = "stream"
  }
}

loki.source.docker "containers" {
  host             = "tcp://docker-socket-proxy:2375"
  targets          = discovery.docker.containers.targets
  relabel_rules    = discovery.relabel.containers.rules
  labels           = { "job" = "docker", "host" = sys.env("STACK_PREFIX") + "-vm" }
  refresh_interval = "15s"
  forward_to       = [loki.process.docker.receiver]
}

loki.process "docker" {
  // Шумные строки healthcheck nginx не храним.
  stage.drop {
    expression          = ".*\"uri\":\"/nginx-health\".*"
    drop_counter_reason = "nginx_healthcheck"
  }

  // JSON-логи (demo-app, nginx access, VictoriaMetrics/VictoriaLogs/Grafana/Alloy).
  stage.json {
    expressions = { json_level = "level", json_lvl = "lvl" }
  }

  // logfmt-логи (Alertmanager, exporter'ы): level=info.
  stage.regex {
    expression = "(?:^|\\s)level=(?P<logfmt_level>[a-zA-Z]+)"
  }

  // Первый найденный уровень -> detected_level (только стандартный text/template).
  stage.template {
    source   = "detected_level"
    template = "{{ if .json_level }}{{ .json_level }}{{ else if .json_lvl }}{{ .json_lvl }}{{ else if .logfmt_level }}{{ .logfmt_level }}{{ else }}unknown{{ end }}"
  }

  // Нормализация: нижний регистр и единые имена уровней.
  stage.template {
    source   = "detected_level"
    template = "{{ $l := ToLower .Value }}{{ if eq $l \"warning\" }}warn{{ else if eq $l \"err\" }}error{{ else if eq $l \"critical\" }}fatal{{ else }}{{ $l }}{{ end }}"
  }

  stage.labels {
    values = { detected_level = "" }
  }

  // nginx access-лог: ответы 5xx помечаем как error (перекрывает level=info).
  stage.match {
    selector = "{service=\"nginx\"} |~ \"\\\"status\\\":5\""

    stage.static_labels {
      values = { detected_level = "error" }
    }
  }

  forward_to = [loki.write.victorialogs.receiver]
}

// ----------------------------- journald -------------------------------------
loki.relabel "journal" {
  forward_to = []

  rule {
    source_labels = ["__journal__systemd_unit"]
    target_label  = "unit"
  }

  rule {
    source_labels = ["__journal_syslog_identifier"]
    target_label  = "syslog_identifier"
  }

  rule {
    source_labels = ["__journal_priority_keyword"]
    target_label  = "detected_level"
  }

  rule {
    source_labels = ["__journal__hostname"]
    target_label  = "host"
  }
}

loki.source.journal "system" {
  path          = "/var/log/journal"
  max_age       = "12h"
  relabel_rules = loki.relabel.journal.rules
  labels        = { "job" = "systemd-journal" }
  forward_to    = [loki.process.journal.receiver]
}

// Уровни journald (err, warning, crit, notice...) -> те же имена, что у Docker-логов
// (error, warn, fatal, info): одинаковые фильтры detected_level в дашбордах и
// LogsQL-алертах (configs/vmalert/rules-logs). Уровень уже стоит в МЕТКЕ (relabel
// выше), поэтому переименование — stage.match по метке + static_labels.
loki.process "journal" {
  stage.match {
    selector = "{detected_level=\"err\"}"

    stage.static_labels {
      values = { detected_level = "error" }
    }
  }

  stage.match {
    selector = "{detected_level=\"warning\"}"

    stage.static_labels {
      values = { detected_level = "warn" }
    }
  }

  stage.match {
    selector = "{detected_level=~\"crit|alert|emerg\"}"

    stage.static_labels {
      values = { detected_level = "fatal" }
    }
  }

  stage.match {
    selector = "{detected_level=\"notice\"}"

    stage.static_labels {
      values = { detected_level = "info" }
    }
  }

  // Записи без PRIORITY (метки нет) — info, как раньше в шаблоне Docker-логов.
  stage.match {
    selector = "{job=\"systemd-journal\", detected_level=\"\"}"

    stage.static_labels {
      values = { detected_level = "info" }
    }
  }

  forward_to = [loki.write.victorialogs.receiver]
}

// ----------------------------- VictoriaLogs ---------------------------------
// _msg_field: какое поле разобранного JSON станет сообщением (_msg); для
// не-JSON строк остаётся исходный текст (_msg). Без этого записи без поля
// _msg получили бы заглушку -defaultMsgValue.
loki.write "victorialogs" {
  endpoint {
    url                 = "http://victorialogs:9428/insert/loki/api/v1/push?_msg_field=msg,message,log,_msg"
    batch_wait          = "2s"
    batch_size          = "1MiB"
    min_backoff_period  = "500ms"
    max_backoff_period  = "1m"
    max_backoff_retries = 20
  }
}

// ----------------------------- Трейсы (OTLP) --------------------------------
otelcol.receiver.otlp "default" {
  grpc {
    endpoint = "0.0.0.0:4317"
  }

  http {
    endpoint = "0.0.0.0:4318"
  }

  output {
    traces = [otelcol.processor.memory_limiter.default.input]
  }
}

// Защита Alloy от OOM при всплеске спанов (mem_limit контейнера — 384m).
otelcol.processor.memory_limiter "default" {
  check_interval = "1s"
  limit          = "160MiB"
  spike_limit    = "48MiB"

  output {
    traces = [otelcol.processor.batch.default.input]
  }
}

otelcol.processor.batch "default" {
  timeout         = "2s"
  send_batch_size = 512

  output {
    traces = [otelcol.exporter.otlphttp.victoriatraces.input]
  }
}

// Экспортер добавляет к endpoint путь /v1/traces.
otelcol.exporter.otlphttp "victoriatraces" {
  client {
    endpoint = "http://victoriatraces:10428/insert/opentelemetry"
  }
}
```

</details>

<details>
<summary><code>configs/blackbox/blackbox.yml</code></summary>

```yaml
# =============================================================================
# configs/blackbox/blackbox.yml — модули проб blackbox_exporter.
# CA для проверки локальных сертификатов монтируется из .generated/tls/ca.crt.
# Цели и выбор модулей — в configs/vmagent/vmagent.yml и targets/*.yml.
# =============================================================================
modules:
  # HTTPS через nginx, ожидаем 2xx, цепочка проверяется до локального Root CA.
  https_2xx:
    prober: http
    timeout: 5s
    http:
      method: GET
      preferred_ip_protocol: ip4
      ip_protocol_fallback: false
      fail_if_not_ssl: true
      follow_redirects: false
      tls_config:
        ca_file: /etc/blackbox/ca.crt

  # UI за Basic Auth: без учётных данных корректный ответ — 401 (TLS всё равно проверяется).
  https_401:
    prober: http
    timeout: 5s
    http:
      method: GET
      valid_status_codes: [401]
      preferred_ip_protocol: ip4
      ip_protocol_fallback: false
      fail_if_not_ssl: true
      follow_redirects: false
      tls_config:
        ca_file: /etc/blackbox/ca.crt

  # Внешний HTTPS (Telegram Bot API) — системные CA, редиректы разрешены.
  http_2xx_external:
    prober: http
    timeout: 10s
    http:
      method: GET
      preferred_ip_protocol: ip4
      ip_protocol_fallback: false
      fail_if_not_ssl: true
      follow_redirects: true

  tcp_connect:
    prober: tcp
    timeout: 5s
    tcp:
      preferred_ip_protocol: ip4

  # Непривилегированный ICMP: в compose задан sysctl net.ipv4.ping_group_range.
  icmp_ping:
    prober: icmp
    timeout: 5s
    icmp:
      preferred_ip_protocol: ip4

  # Встроенный DNS Docker (127.0.0.11) должен резолвить имена сервисов стека.
  dns_docker_internal:
    prober: dns
    timeout: 5s
    dns:
      query_name: victoriametrics
      query_type: A
      transport_protocol: udp
      preferred_ip_protocol: ip4
      valid_rcodes: [NOERROR]

  # Внешний DNS: имя, нужное для доставки алертов в Telegram.
  dns_external:
    prober: dns
    timeout: 5s
    dns:
      query_name: api.telegram.org
      query_type: A
      transport_protocol: udp
      preferred_ip_protocol: ip4
      valid_rcodes: [NOERROR]
```

</details>

<details>
<summary><code>configs/grafana/dashboards/Applications/demo-app-red.json</code></summary>

```json
{
  "uid": "obs-demo-red",
  "title": "Demo App — RED metrics",
  "description": "Rate / Errors / Duration демо-приложения, БД и ошибки из VictoriaLogs.",
  "tags": ["obs-lab", "red", "demo-app", "postgres"],
  "timezone": "browser",
  "schemaVersion": 39,
  "version": 1,
  "editable": false,
  "graphTooltip": 1,
  "refresh": "30s",
  "time": { "from": "now-1h", "to": "now" },
  "links": [
    { "title": "Lab Overview", "type": "link", "url": "/d/obs-lab-overview", "icon": "dashboard" },
    { "title": "Logs Explorer", "type": "link", "url": "/d/obs-logs-explorer", "icon": "doc" },
    { "title": "SLO & error budget", "type": "link", "url": "/d/obs-demo-slo", "icon": "dashboard" }
  ],
  "templating": {
    "list": [
      {
        "name": "route",
        "label": "Route",
        "type": "query",
        "datasource": { "type": "prometheus", "uid": "victoriametrics" },
        "query": { "query": "label_values(http_requests_total{job=\"demo-app\"}, route)", "refId": "route" },
        "definition": "label_values(http_requests_total{job=\"demo-app\"}, route)",
        "refresh": 2,
        "multi": true,
        "includeAll": true,
        "allValue": ".*",
        "current": { "text": ["All"], "value": ["$__all"] },
        "sort": 1
      }
    ]
  },
  "annotations": {
    "list": [
      {
        "builtIn": 1,
        "datasource": { "type": "grafana", "uid": "-- Grafana --" },
        "enable": true,
        "hide": true,
        "iconColor": "rgba(0, 211, 255, 1)",
        "name": "Annotations & Alerts",
        "type": "dashboard"
      },
      {
        "name": "Chaos mode",
        "datasource": { "type": "prometheus", "uid": "victoriametrics" },
        "enable": true,
        "iconColor": "purple",
        "expr": "max(app_chaos_error_rate{job=\"demo-app\"}) > 0",
        "titleFormat": "chaos mode",
        "step": "30s"
      },
      {
        "name": "Deployments",
        "datasource": { "type": "grafana", "uid": "-- Grafana --" },
        "enable": true,
        "iconColor": "blue",
        "target": { "type": "tags", "tags": ["deploy"], "limit": 100, "matchAny": true }
      }
    ]
  },
  "panels": [
    {
      "id": 1, "type": "stat", "title": "Requests / s",
      "gridPos": { "h": 4, "w": 4, "x": 0, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "sum(rate(http_requests_total{job=\"demo-app\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "reqps", "decimals": 2, "color": { "mode": "fixed", "fixedColor": "blue" } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "area", "textMode": "value" }
    },
    {
      "id": 2, "type": "stat", "title": "5xx ratio",
      "gridPos": { "h": 4, "w": 4, "x": 4, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "sum(rate(http_requests_total{job=\"demo-app\", status=~\"5..\"}[$__rate_interval])) / sum(rate(http_requests_total{job=\"demo-app\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "decimals": 2,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.05 }, { "color": "red", "value": 0.2 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "background", "graphMode": "area", "textMode": "value" }
    },
    {
      "id": 3, "type": "stat", "title": "Latency p95",
      "gridPos": { "h": 4, "w": 4, "x": 8, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{job=\"demo-app\"}[$__rate_interval])))" } ],
      "fieldConfig": { "defaults": { "unit": "s", "decimals": 3,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.5 }, { "color": "red", "value": 1.5 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "area", "textMode": "value" }
    },
    {
      "id": 4, "type": "stat", "title": "In-flight requests",
      "gridPos": { "h": 4, "w": 4, "x": 12, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "sum(http_requests_in_progress{job=\"demo-app\"})" } ],
      "fieldConfig": { "defaults": { "unit": "none", "color": { "mode": "fixed", "fixedColor": "purple" } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "area", "textMode": "value" }
    },
    {
      "id": 5, "type": "stat", "title": "Database (app view)",
      "gridPos": { "h": 4, "w": 4, "x": 16, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "min(app_db_up{job=\"demo-app\"})" } ],
      "fieldConfig": { "defaults": {
        "mappings": [ { "type": "value", "options": { "0": { "text": "DOWN", "color": "red" }, "1": { "text": "UP", "color": "green" } } } ],
        "thresholds": { "mode": "absolute", "steps": [ { "color": "red", "value": null }, { "color": "green", "value": 1 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "background", "graphMode": "none", "textMode": "value" }
    },
    {
      "id": 6, "type": "stat", "title": "Chaos: injected error rate",
      "gridPos": { "h": 4, "w": 4, "x": 20, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "max(app_chaos_error_rate{job=\"demo-app\"})" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit",
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "red", "value": 0.0001 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "none", "textMode": "value" }
    },
    {
      "id": 7, "type": "timeseries", "title": "Rate: requests by route",
      "gridPos": { "h": 8, "w": 12, "x": 0, "y": 4 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{route}}",
        "expr": "sum by (route) (rate(http_requests_total{job=\"demo-app\", route=~\"$route\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "reqps", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "table", "placement": "right", "showLegend": true, "calcs": ["mean"] }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 8, "type": "timeseries", "title": "Rate: requests by status",
      "gridPos": { "h": 8, "w": 12, "x": 12, "y": 4 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{status}}",
        "expr": "sum by (status) (rate(http_requests_total{job=\"demo-app\", route=~\"$route\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "reqps", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 20, "lineWidth": 1, "showPoints": "never", "stacking": { "mode": "normal", "group": "A" } } },
        "overrides": [
          { "matcher": { "id": "byRegexp", "options": "^5.." }, "properties": [ { "id": "color", "value": { "mode": "fixed", "fixedColor": "red" } } ] },
          { "matcher": { "id": "byRegexp", "options": "^4.." }, "properties": [ { "id": "color", "value": { "mode": "fixed", "fixedColor": "orange" } } ] }
        ] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 9, "type": "timeseries", "title": "Errors: 5xx ratio by route",
      "gridPos": { "h": 8, "w": 12, "x": 0, "y": 12 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{route}}",
        "expr": "sum by (route) (rate(http_requests_total{job=\"demo-app\", route=~\"$route\", status=~\"5..\"}[$__rate_interval])) / sum by (route) (rate(http_requests_total{job=\"demo-app\", route=~\"$route\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never",
          "thresholdsStyle": { "mode": "line" } },
        "thresholds": { "mode": "absolute", "steps": [ { "color": "transparent", "value": null }, { "color": "orange", "value": 0.05 }, { "color": "red", "value": 0.2 } ] } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 10, "type": "timeseries", "title": "Duration: p50 / p95 / p99",
      "gridPos": { "h": 8, "w": 12, "x": 12, "y": 12 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "p50", "expr": "histogram_quantile(0.50, sum by (le) (rate(http_request_duration_seconds_bucket{job=\"demo-app\", route=~\"$route\"}[$__rate_interval])))" },
        { "refId": "B", "legendFormat": "p95", "expr": "histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{job=\"demo-app\", route=~\"$route\"}[$__rate_interval])))" },
        { "refId": "C", "legendFormat": "p99", "expr": "histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket{job=\"demo-app\", route=~\"$route\"}[$__rate_interval])))" }
      ],
      "fieldConfig": { "defaults": { "unit": "s", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 0, "lineWidth": 2, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 11, "type": "heatmap", "title": "Duration distribution (histogram buckets)",
      "gridPos": { "h": 8, "w": 12, "x": 0, "y": 20 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "format": "heatmap", "legendFormat": "{{le}}",
        "expr": "sum by (le) (increase(http_request_duration_seconds_bucket{job=\"demo-app\", route=~\"$route\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": {}, "overrides": [] },
      "options": { "calculate": false, "cellGap": 1, "yAxis": { "axisPlacement": "left", "unit": "s" },
        "color": { "mode": "scheme", "scheme": "Oranges", "steps": 64 }, "legend": { "show": true }, "tooltip": { "mode": "single", "yHistogram": false } }
    },
    {
      "id": 12, "type": "timeseries", "title": "DB query p95 by operation",
      "gridPos": { "h": 8, "w": 12, "x": 12, "y": 20 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{operation}}",
        "expr": "histogram_quantile(0.95, sum by (le, operation) (rate(app_db_query_duration_seconds_bucket{job=\"demo-app\"}[$__rate_interval])))" } ],
      "fieldConfig": { "defaults": { "unit": "s", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 0, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 13, "type": "timeseries", "title": "Process CPU (cores)",
      "gridPos": { "h": 8, "w": 6, "x": 0, "y": 28 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{instance}}", "expr": "rate(process_cpu_seconds_total{job=\"demo-app\"}[$__rate_interval])" } ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 14, "type": "timeseries", "title": "Process RSS",
      "gridPos": { "h": 8, "w": 6, "x": 6, "y": 28 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{instance}}", "expr": "process_resident_memory_bytes{job=\"demo-app\"}" } ],
      "fieldConfig": { "defaults": { "unit": "bytes", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 15, "type": "timeseries", "title": "PostgreSQL demo: TPS, backends, cache hit",
      "gridPos": { "h": 8, "w": 12, "x": 12, "y": 28 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "commits/s", "expr": "sum(rate(pg_stat_database_xact_commit{job=\"postgres\", datname=\"demo\"}[$__rate_interval]))" },
        { "refId": "B", "legendFormat": "rollbacks/s", "expr": "sum(rate(pg_stat_database_xact_rollback{job=\"postgres\", datname=\"demo\"}[$__rate_interval]))" },
        { "refId": "C", "legendFormat": "backends", "expr": "sum(pg_stat_database_numbackends{job=\"postgres\", datname=\"demo\"})" },
        { "refId": "D", "legendFormat": "cache hit ratio", "expr": "datname:pg_cache_hit:ratio_rate5m{datname=\"demo\"}" }
      ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 0, "lineWidth": 1, "showPoints": "never" } },
        "overrides": [
          { "matcher": { "id": "byName", "options": "cache hit ratio" }, "properties": [
            { "id": "unit", "value": "percentunit" }, { "id": "max", "value": 1 },
            { "id": "custom.axisPlacement", "value": "right" } ] }
        ] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 16, "type": "logs", "title": "demo-app: errors & warnings (VictoriaLogs)",
      "description": "Кликните строку -> поле request_id -> скопируйте и вставьте в Logs Explorer (переменная request_id), чтобы увидеть всю цепочку nginx -> demo-app.",
      "gridPos": { "h": 10, "w": 24, "x": 0, "y": 36 },
      "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
      "targets": [ { "refId": "A", "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
        "expr": "{service=\"demo-app\", detected_level=~\"error|warn\"}" } ],
      "options": { "showTime": true, "wrapLogMessage": true, "sortOrder": "Descending", "enableLogDetails": true, "dedupStrategy": "none", "prettifyLogMessage": false, "showLabels": false, "showCommonLabels": false }
    },
    {
      "id": 17, "type": "table", "title": "Последние трейсы demo-app (VictoriaTraces)",
      "description": "Клик по Trace ID открывает трейс: серверный спан FastAPI и спаны запросов к PostgreSQL. Из спана — кнопка Logs (логи этого трейса в VictoriaLogs).",
      "gridPos": { "h": 9, "w": 12, "x": 0, "y": 46 },
      "datasource": { "type": "jaeger", "uid": "victoriatraces" },
      "targets": [ { "refId": "A", "datasource": { "type": "jaeger", "uid": "victoriatraces" },
        "queryType": "search", "service": "demo-app", "limit": 20 } ],
      "options": { "showHeader": true, "cellHeight": "sm" }
    },
    {
      "id": 18, "type": "table", "title": "Медленные трейсы demo-app (> 250 мс)",
      "description": "Те же трейсы с фильтром minDuration — кандидаты на нарушение SLO задержки.",
      "gridPos": { "h": 9, "w": 12, "x": 12, "y": 46 },
      "datasource": { "type": "jaeger", "uid": "victoriatraces" },
      "targets": [ { "refId": "A", "datasource": { "type": "jaeger", "uid": "victoriatraces" },
        "queryType": "search", "service": "demo-app", "minDuration": "250ms", "limit": 20 } ],
      "options": { "showHeader": true, "cellHeight": "sm" }
    }
  ]
}
```

</details>

<details>
<summary><code>configs/grafana/dashboards/Applications/demo-app-slo.json</code></summary>

```json
{
  "uid": "obs-demo-slo",
  "title": "Demo App — SLO & error budget",
  "description": "SLO доступности и задержки Items API: SLI, остаток error budget, burn rate по окнам multi-window алертов.",
  "tags": [
    "obs-lab",
    "slo",
    "demo-app"
  ],
  "timezone": "browser",
  "schemaVersion": 39,
  "version": 1,
  "editable": false,
  "graphTooltip": 1,
  "refresh": "1m",
  "time": {
    "from": "now-6h",
    "to": "now"
  },
  "links": [
    {
      "title": "Demo App RED",
      "type": "link",
      "url": "/d/obs-demo-red",
      "icon": "dashboard"
    },
    {
      "title": "Logs Explorer",
      "type": "link",
      "url": "/d/obs-logs-explorer",
      "icon": "doc"
    }
  ],
  "templating": {
    "list": []
  },
  "annotations": {
    "list": [
      {
        "builtIn": 1,
        "datasource": {
          "type": "grafana",
          "uid": "-- Grafana --"
        },
        "enable": true,
        "hide": true,
        "iconColor": "rgba(0, 211, 255, 1)",
        "name": "Annotations & Alerts",
        "type": "dashboard"
      },
      {
        "name": "Chaos mode",
        "datasource": {
          "type": "prometheus",
          "uid": "victoriametrics"
        },
        "enable": true,
        "iconColor": "purple",
        "expr": "max(app_chaos_error_rate{job=\"demo-app\"}) > 0 or max(app_chaos_extra_latency_seconds{job=\"demo-app\"}) > 0",
        "titleFormat": "chaos mode",
        "step": "30s"
      },
      {
        "name": "SLO alerts firing",
        "datasource": {
          "type": "prometheus",
          "uid": "victoriametrics"
        },
        "enable": true,
        "iconColor": "red",
        "expr": "max by (alertname, slo) (ALERTS{alertname=~\"SLOErrorBudgetBurn.*\", alertstate=\"firing\"})",
        "titleFormat": "{{alertname}}",
        "textFormat": "{{slo}}",
        "step": "60s"
      },
      {
        "name": "Deployments",
        "datasource": {
          "type": "grafana",
          "uid": "-- Grafana --"
        },
        "enable": true,
        "iconColor": "blue",
        "target": {
          "type": "tags",
          "tags": [
            "deploy"
          ],
          "limit": 100,
          "matchAny": true
        }
      }
    ]
  },
  "panels": [
    {
      "id": 1,
      "type": "stat",
      "title": "Availability SLI (30d)",
      "description": "Доля запросов Items API без 5xx за 30 дней (или за всё время жизни стенда, если оно меньше). Цель — 99.5%.",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 0,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "1 - slo:sli_error:ratio_rate30d{slo=\"demo-app-availability\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "decimals": 3,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "orange",
                "value": 0.99
              },
              {
                "color": "green",
                "value": 0.995
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 2,
      "type": "stat",
      "title": "Error budget left — availability",
      "description": "1 = бюджет не тронут, 0 = исчерпан, < 0 = SLO нарушен.",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 4,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:error_budget_remaining:ratio{slo=\"demo-app-availability\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "decimals": 1,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "orange",
                "value": 0
              },
              {
                "color": "yellow",
                "value": 0.25
              },
              {
                "color": "green",
                "value": 0.5
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 3,
      "type": "stat",
      "title": "Burn rate 1h — availability",
      "description": "Во сколько раз быстрее допустимого тратится бюджет. 1 = ровно за 30 дней; 14.4 = 2% бюджета за час (порог page).",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 8,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:burn_rate:ratio_rate1h{slo=\"demo-app-availability\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "none",
          "decimals": 2,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "green",
                "value": null
              },
              {
                "color": "yellow",
                "value": 1
              },
              {
                "color": "orange",
                "value": 6
              },
              {
                "color": "red",
                "value": 14.4
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 4,
      "type": "stat",
      "title": "Latency SLI (30d)",
      "description": "Доля запросов Items API быстрее 250 мс. Цель — 99%.",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 12,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "1 - slo:sli_error:ratio_rate30d{slo=\"demo-app-latency\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "decimals": 3,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "orange",
                "value": 0.98
              },
              {
                "color": "green",
                "value": 0.99
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 5,
      "type": "stat",
      "title": "Error budget left — latency",
      "description": "",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 16,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:error_budget_remaining:ratio{slo=\"demo-app-latency\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "decimals": 1,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "orange",
                "value": 0
              },
              {
                "color": "yellow",
                "value": 0.25
              },
              {
                "color": "green",
                "value": 0.5
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 6,
      "type": "stat",
      "title": "Burn rate 1h — latency",
      "description": "",
      "gridPos": {
        "h": 5,
        "w": 4,
        "x": 20,
        "y": 0
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:burn_rate:ratio_rate1h{slo=\"demo-app-latency\"}",
          "instant": true
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "none",
          "decimals": 2,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "green",
                "value": null
              },
              {
                "color": "yellow",
                "value": 1
              },
              {
                "color": "orange",
                "value": 6
              },
              {
                "color": "red",
                "value": 14.4
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "reduceOptions": {
          "calcs": [
            "lastNotNull"
          ],
          "fields": "",
          "values": false
        },
        "colorMode": "background",
        "graphMode": "none",
        "textMode": "value"
      }
    },
    {
      "id": 7,
      "type": "timeseries",
      "title": "Burn rate: 1h / 6h / 3d",
      "description": "Пороги multi-window алертов: 14.4 (1h, page), 6 (6h, page), 3 (1d, ticket), 1 (3d, ticket).",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 0,
        "y": 5
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:burn_rate:ratio_rate1h",
          "legendFormat": "{{slo}} 1h"
        },
        {
          "refId": "B",
          "expr": "slo:burn_rate:ratio_rate6h",
          "legendFormat": "{{slo}} 6h"
        },
        {
          "refId": "C",
          "expr": "slo:burn_rate:ratio_rate3d",
          "legendFormat": "{{slo}} 3d"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "none",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true,
            "thresholdsStyle": {
              "mode": "line+area"
            }
          },
          "min": 0,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "green",
                "value": null
              },
              {
                "color": "yellow",
                "value": 1
              },
              {
                "color": "orange",
                "value": 6
              },
              {
                "color": "red",
                "value": 14.4
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 8,
      "type": "timeseries",
      "title": "Error budget remaining (30d)",
      "description": "Остаток бюджета ошибок на скользящем 30-дневном окне.",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 12,
        "y": 5
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:error_budget_remaining:ratio",
          "legendFormat": "{{slo}}"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true,
            "thresholdsStyle": {
              "mode": "line+area"
            }
          },
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "orange",
                "value": 0
              },
              {
                "color": "yellow",
                "value": 0.25
              },
              {
                "color": "green",
                "value": 0.5
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 9,
      "type": "timeseries",
      "title": "Availability: доля 5xx по окнам",
      "description": "Page срабатывает, когда и длинное, и короткое окно выше порога: 7.2% (1h & 5m) или 3% (6h & 30m).",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 0,
        "y": 13
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:sli_error:ratio_rate5m{slo=\"demo-app-availability\"}",
          "legendFormat": "5m"
        },
        {
          "refId": "B",
          "expr": "slo:sli_error:ratio_rate30m{slo=\"demo-app-availability\"}",
          "legendFormat": "30m"
        },
        {
          "refId": "C",
          "expr": "slo:sli_error:ratio_rate1h{slo=\"demo-app-availability\"}",
          "legendFormat": "1h"
        },
        {
          "refId": "D",
          "expr": "slo:sli_error:ratio_rate6h{slo=\"demo-app-availability\"}",
          "legendFormat": "6h"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true,
            "thresholdsStyle": {
              "mode": "line+area"
            }
          },
          "min": 0,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "green",
                "value": null
              },
              {
                "color": "orange",
                "value": 0.03
              },
              {
                "color": "red",
                "value": 0.072
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 10,
      "type": "timeseries",
      "title": "Latency: доля запросов медленнее 250 мс по окнам",
      "description": "Пороги page: 14.4% (1h & 5m) или 6% (6h & 30m).",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 12,
        "y": 13
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "slo:sli_error:ratio_rate5m{slo=\"demo-app-latency\"}",
          "legendFormat": "5m"
        },
        {
          "refId": "B",
          "expr": "slo:sli_error:ratio_rate30m{slo=\"demo-app-latency\"}",
          "legendFormat": "30m"
        },
        {
          "refId": "C",
          "expr": "slo:sli_error:ratio_rate1h{slo=\"demo-app-latency\"}",
          "legendFormat": "1h"
        },
        {
          "refId": "D",
          "expr": "slo:sli_error:ratio_rate6h{slo=\"demo-app-latency\"}",
          "legendFormat": "6h"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true,
            "thresholdsStyle": {
              "mode": "line+area"
            }
          },
          "min": 0,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "green",
                "value": null
              },
              {
                "color": "orange",
                "value": 0.06
              },
              {
                "color": "red",
                "value": 0.144
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 11,
      "type": "timeseries",
      "title": "Items API: запросы и ошибки 5xx",
      "description": "События SLI (числитель и знаменатель доступности).",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 0,
        "y": 21
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "sum(rate(http_requests_total{job=\"demo-app\", route=~\"/api/items.*\"}[$__rate_interval]))",
          "legendFormat": "все запросы"
        },
        {
          "refId": "B",
          "expr": "sum(rate(http_requests_total{job=\"demo-app\", route=~\"/api/items.*\", status=~\"5..\"}[$__rate_interval]))",
          "legendFormat": "5xx"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "reqps",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true
          },
          "min": 0
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 12,
      "type": "timeseries",
      "title": "Items API: доля запросов быстрее 250 мс",
      "description": "События SLI задержки. Цель — не ниже 99%.",
      "gridPos": {
        "h": 8,
        "w": 12,
        "x": 12,
        "y": 21
      },
      "datasource": {
        "type": "prometheus",
        "uid": "victoriametrics"
      },
      "targets": [
        {
          "refId": "A",
          "expr": "sum(rate(http_request_duration_seconds_bucket{job=\"demo-app\", route=~\"/api/items.*\", le=\"0.25\"}[$__rate_interval])) / sum(rate(http_request_duration_seconds_count{job=\"demo-app\", route=~\"/api/items.*\"}[$__rate_interval]))",
          "legendFormat": "быстрее 250 мс"
        }
      ],
      "fieldConfig": {
        "defaults": {
          "unit": "percentunit",
          "custom": {
            "drawStyle": "line",
            "fillOpacity": 5,
            "lineWidth": 1,
            "showPoints": "never",
            "spanNulls": true,
            "thresholdsStyle": {
              "mode": "line+area"
            }
          },
          "min": 0,
          "max": 1,
          "thresholds": {
            "mode": "absolute",
            "steps": [
              {
                "color": "red",
                "value": null
              },
              {
                "color": "green",
                "value": 0.99
              }
            ]
          }
        },
        "overrides": []
      },
      "options": {
        "legend": {
          "displayMode": "table",
          "placement": "bottom",
          "showLegend": true,
          "calcs": [
            "lastNotNull",
            "max"
          ]
        },
        "tooltip": {
          "mode": "multi",
          "sort": "desc"
        }
      }
    },
    {
      "id": 13,
      "type": "text",
      "title": "Как читать этот дашборд",
      "gridPos": {
        "h": 7,
        "w": 24,
        "x": 0,
        "y": 29
      },
      "options": {
        "mode": "markdown",
        "content": "**SLO стенда** (рекордеры и алерты — `configs/vmalert/rules/slo-demo-app.yml`, runbook — `docs/runbooks/SLOErrorBudgetBurnPage.md`):\n\n| SLO | SLI | Цель (30 дней) | Бюджет |\n|---|---|---|---|\n| `demo-app-availability` | доля ответов Items API без 5xx | 99.5% | 0.5% |\n| `demo-app-latency` | доля ответов Items API быстрее 250 мс | 99% | 1% |\n\n**Burn rate** — во сколько раз быстрее допустимого расходуется бюджет. Алерты срабатывают, только когда порог превышен и в длинном, и в коротком окне:\n`SLOErrorBudgetBurnPage` (critical): 14.4× за 1h и 5m или 6× за 6h и 30m; `SLOErrorBudgetBurnTicket` (warning): 3× за 1d и 2h или 1× за 3d и 6h.\nПроверить вживую: `make chaos-slo` (повышенная доля ошибок, пока не сработает page-алерт)."
      }
    }
  ]
}
```

</details>

<details>
<summary><code>configs/grafana/dashboards/Community/README.md</code></summary>

````markdown
# Community dashboards

Каталог наполняется скриптом `scripts/fetch-dashboards.sh` (дашборды с grafana.com
по ID с закреплёнными ревизиями). JSON-файлы здесь в `.gitignore` — у дашбордов
grafana.com разные лицензии, поэтому они скачиваются, а не хранятся в репозитории.

```bash
# [HOST] (нужны curl и jq), затем синхронизация на VM:
make dashboards && make sync
```

Grafana подхватывает новые файлы за ~60 секунд (updateIntervalSeconds) в папке **Community**.
````

</details>

<details>
<summary><code>configs/grafana/dashboards/Logs/logs-explorer.json</code></summary>

```json
{
  "uid": "obs-logs-explorer",
  "title": "Logs Explorer (VictoriaLogs)",
  "description": "Поиск логов по сервису/уровню, сквозная корреляция по request_id (nginx -> demo-app) и trace_id (логи <-> трейсы), метрики из логов.",
  "tags": ["obs-lab", "logs", "victorialogs", "correlation", "traces"],
  "timezone": "browser",
  "schemaVersion": 39,
  "version": 1,
  "editable": false,
  "graphTooltip": 1,
  "refresh": "",
  "time": { "from": "now-1h", "to": "now" },
  "links": [
    { "title": "Demo App — RED", "type": "link", "url": "/d/obs-demo-red", "icon": "dashboard" },
    { "title": "Lab Overview", "type": "link", "url": "/d/obs-lab-overview", "icon": "dashboard" },
    { "title": "Explore: трейсы (VictoriaTraces)", "type": "link", "url": "/explore?schemaVersion=1&orgId=1&panes=%7B%22a%22:%7B%22datasource%22:%22victoriatraces%22,%22queries%22:%5B%7B%22refId%22:%22A%22,%22queryType%22:%22search%22,%22service%22:%22demo-app%22%7D%5D,%22range%22:%7B%22from%22:%22now-1h%22,%22to%22:%22now%22%7D%7D%7D", "icon": "external link" }
  ],
  "templating": {
    "list": [
      {
        "name": "service",
        "label": "Service",
        "type": "custom",
        "query": "demo-app,nginx,traffic-gen,postgres,postgres-exporter,victoriametrics,vmagent,vmalert,vmalert-logs,alertmanager,victorialogs,victoriatraces,grafana,alloy,blackbox-exporter,cadvisor,node-exporter,docker-socket-proxy,mailpit,minio",
        "multi": true,
        "includeAll": true,
        "allValue": ".*",
        "current": { "text": ["demo-app", "nginx"], "value": ["demo-app", "nginx"] }
      },
      {
        "name": "level",
        "label": "Level (detected_level)",
        "type": "custom",
        "query": "fatal,error,warn,info,debug,unknown",
        "multi": true,
        "includeAll": true,
        "allValue": ".*",
        "current": { "text": ["All"], "value": ["$__all"] }
      },
      {
        "name": "search",
        "label": "LogsQL filter",
        "type": "textbox",
        "query": "*",
        "current": { "text": "*", "value": "*" }
      },
      {
        "name": "request_id",
        "label": "request_id",
        "type": "textbox",
        "query": "paste-request-id-here",
        "current": { "text": "paste-request-id-here", "value": "paste-request-id-here" }
      },
      {
        "name": "trace_id",
        "label": "trace_id",
        "type": "textbox",
        "query": "paste-trace-id-here",
        "current": { "text": "paste-trace-id-here", "value": "paste-trace-id-here" }
      }
    ]
  },
  "annotations": {
    "list": [
      {
        "builtIn": 1,
        "datasource": { "type": "grafana", "uid": "-- Grafana --" },
        "enable": true,
        "hide": true,
        "iconColor": "rgba(0, 211, 255, 1)",
        "name": "Annotations & Alerts",
        "type": "dashboard"
      }
    ]
  },
  "panels": [
    {
      "id": 1, "type": "text", "title": "Как искать",
      "gridPos": { "h": 5, "w": 8, "x": 0, "y": 0 },
      "options": { "mode": "markdown", "content": "**Корреляция по request_id**: возьмите `X-Request-ID` из ответа (`curl -i`), из поля `request_id` лога ошибки или из `scripts/chaos-test.sh correlation` и вставьте в переменную **request_id** — панель покажет все записи nginx и demo-app по этому запросу.\n\n**Трейсы**: у записей demo-app есть поле `trace_id` с кнопкой «Открыть трейс» (VictoriaTraces); из спана — кнопка Logs. Переменная **trace_id** показывает все логи одного трейса.\n\n**LogsQL filter**: `*` — всё; `status:>=500`; `\"database error\"`; `route:=\"/api/items\"`." }
    },
    {
      "id": 2, "type": "timeseries", "title": "Log pipeline throughput",
      "gridPos": { "h": 5, "w": 16, "x": 8, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "VictoriaLogs ingested rows/s", "expr": "sum(rate(vl_rows_ingested_total{job=\"victorialogs\"}[$__rate_interval]))" },
        { "refId": "B", "legendFormat": "Alloy sent entries/s", "expr": "sum(rate(loki_write_sent_entries_total{job=\"alloy\"}[$__rate_interval]))" },
        { "refId": "C", "legendFormat": "Alloy dropped entries/s", "expr": "sum(rate(loki_write_dropped_entries_total{job=\"alloy\"}[$__rate_interval]))" }
      ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 3, "type": "logs", "title": "Logs: $service / $level",
      "gridPos": { "h": 14, "w": 24, "x": 0, "y": 5 },
      "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
      "targets": [ { "refId": "A", "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
        "expr": "{service=~\"${service:regex}\", detected_level=~\"${level:regex}\"} $search" } ],
      "options": { "showTime": true, "wrapLogMessage": true, "sortOrder": "Descending", "enableLogDetails": true, "dedupStrategy": "none", "prettifyLogMessage": false, "showLabels": false, "showCommonLabels": false }
    },
    {
      "id": 4, "type": "logs", "title": "Correlation: all records with request_id = $request_id",
      "gridPos": { "h": 10, "w": 24, "x": 0, "y": 19 },
      "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
      "targets": [ { "refId": "A", "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
        "expr": "request_id:=\"$request_id\"" } ],
      "options": { "showTime": true, "wrapLogMessage": true, "sortOrder": "Ascending", "enableLogDetails": true, "dedupStrategy": "none", "prettifyLogMessage": false, "showLabels": true, "showCommonLabels": false }
    },
    {
      "id": 6, "type": "logs", "title": "Correlation: all records with trace_id = $trace_id",
      "gridPos": { "h": 8, "w": 24, "x": 0, "y": 29 },
      "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
      "targets": [ { "refId": "A", "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
        "expr": "trace_id:=\"$trace_id\"" } ],
      "options": { "showTime": true, "wrapLogMessage": true, "sortOrder": "Ascending", "enableLogDetails": true, "dedupStrategy": "none", "prettifyLogMessage": false, "showLabels": true, "showCommonLabels": false }
    },
    {
      "id": 5, "type": "logs", "title": "VM journald: ssh / sudo / docker / chrony (аналог auth.log + syslog)",
      "gridPos": { "h": 10, "w": 24, "x": 0, "y": 37 },
      "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
      "targets": [ { "refId": "A", "datasource": { "type": "victoriametrics-logs-datasource", "uid": "victorialogs" },
        "expr": "{job=\"systemd-journal\", syslog_identifier=~\"sshd.*|sudo|systemd-logind|dockerd|chronyd|fail2ban.*|obs-backup\"}" } ],
      "options": { "showTime": true, "wrapLogMessage": true, "sortOrder": "Descending", "enableLogDetails": true, "dedupStrategy": "none", "prettifyLogMessage": false, "showLabels": true, "showCommonLabels": false }
    },
    {
      "id": 7, "type": "timeseries", "title": "Метрики из логов: записи в минуту по уровню (vmalert-logs)",
      "description": "Recording-правило logs:entries_by_level:count1m (configs/vmalert/rules-logs) — LogsQL stats -> ряд в VictoriaMetrics.",
      "gridPos": { "h": 8, "w": 8, "x": 0, "y": 47 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{detected_level}}", "expr": "sum by (detected_level) (logs:entries_by_level:count1m)" } ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "bars", "fillOpacity": 60, "lineWidth": 1, "showPoints": "never", "stacking": { "mode": "normal", "group": "A" } } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 8, "type": "timeseries", "title": "Метрики из логов: ответы nginx в минуту по статусу",
      "gridPos": { "h": 8, "w": 8, "x": 8, "y": 47 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{status}}", "expr": "sum by (status) (logs:edge_requests_by_status:count1m)" } ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "bars", "fillOpacity": 60, "lineWidth": 1, "showPoints": "never", "stacking": { "mode": "normal", "group": "A" } } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 9, "type": "timeseries", "title": "Метрики из логов: неудачные входы SSH в минуту",
      "description": "Алерт SSHBruteForceDetected срабатывает от 10 попыток с одного IP за 2 минуты (make chaos-ssh).",
      "gridPos": { "h": 8, "w": 8, "x": 16, "y": 47 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "failures", "expr": "sum(logs:ssh_auth_failures:count1m)" } ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0, "color": { "mode": "fixed", "fixedColor": "red" },
        "custom": { "drawStyle": "bars", "fillOpacity": 60, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    }
  ]
}
```

</details>

<details>
<summary><code>configs/grafana/dashboards/Overview/lab-overview.json</code></summary>

```json
{
  "uid": "obs-lab-overview",
  "title": "Lab Overview — VM & Containers",
  "description": "Хост (node_exporter), контейнеры (cAdvisor), состояние целей и активные алерты.",
  "tags": ["obs-lab", "overview", "node", "containers"],
  "timezone": "browser",
  "schemaVersion": 39,
  "version": 1,
  "editable": false,
  "graphTooltip": 1,
  "refresh": "30s",
  "time": { "from": "now-3h", "to": "now" },
  "links": [
    { "title": "Demo App — RED", "type": "link", "url": "/d/obs-demo-red", "icon": "dashboard" },
    { "title": "Logs Explorer", "type": "link", "url": "/d/obs-logs-explorer", "icon": "doc" },
    { "title": "SLO & error budget", "type": "link", "url": "/d/obs-demo-slo", "icon": "dashboard" }
  ],
  "templating": { "list": [] },
  "annotations": {
    "list": [
      {
        "builtIn": 1,
        "datasource": { "type": "grafana", "uid": "-- Grafana --" },
        "enable": true,
        "hide": true,
        "iconColor": "rgba(0, 211, 255, 1)",
        "name": "Annotations & Alerts",
        "type": "dashboard"
      },
      {
        "name": "Firing alerts",
        "datasource": { "type": "prometheus", "uid": "victoriametrics" },
        "enable": true,
        "iconColor": "red",
        "expr": "ALERTS{alertstate=\"firing\", alertname!~\"Watchdog|LogsWatchdog\"}",
        "titleFormat": "{{alertname}}",
        "textFormat": "{{severity}} {{service}} {{instance}}",
        "useValueForTime": false,
        "step": "60s"
      },
      {
        "name": "Deployments",
        "datasource": { "type": "grafana", "uid": "-- Grafana --" },
        "enable": true,
        "iconColor": "blue",
        "target": { "type": "tags", "tags": ["deploy"], "limit": 100, "matchAny": true }
      }
    ]
  },
  "panels": [
    {
      "id": 1, "type": "stat", "title": "Uptime VM",
      "gridPos": { "h": 4, "w": 4, "x": 0, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "time() - node_boot_time_seconds{job=\"node\"}", "instant": true } ],
      "fieldConfig": { "defaults": { "unit": "dtdurations", "color": { "mode": "fixed", "fixedColor": "blue" } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "none", "textMode": "value" }
    },
    {
      "id": 2, "type": "gauge", "title": "CPU",
      "gridPos": { "h": 4, "w": 4, "x": 4, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "instance:node_cpu_utilisation:ratio" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.7 }, { "color": "red", "value": 0.85 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "showThresholdMarkers": true, "showThresholdLabels": false }
    },
    {
      "id": 3, "type": "gauge", "title": "RAM",
      "gridPos": { "h": 4, "w": 4, "x": 8, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "instance:node_memory_utilisation:ratio" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.8 }, { "color": "red", "value": 0.9 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "showThresholdMarkers": true, "showThresholdLabels": false }
    },
    {
      "id": 4, "type": "gauge", "title": "Root FS used",
      "gridPos": { "h": 4, "w": 4, "x": 12, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "1 - instance:node_filesystem_avail:ratio{mountpoint=\"/\"}" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.85 }, { "color": "red", "value": 0.95 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "showThresholdMarkers": true, "showThresholdLabels": false }
    },
    {
      "id": 5, "type": "stat", "title": "Clock offset (NTP)",
      "description": "Смещение системных часов VM. Скачки после сна/снапшота VM исправляет chrony (makestep).",
      "gridPos": { "h": 4, "w": 4, "x": 16, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "abs(node_timex_offset_seconds{job=\"node\"})" } ],
      "fieldConfig": { "defaults": { "unit": "s", "decimals": 4,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.05 }, { "color": "red", "value": 1 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "value", "graphMode": "area", "textMode": "value" }
    },
    {
      "id": 6, "type": "stat", "title": "Firing alerts",
      "gridPos": { "h": 4, "w": 4, "x": 20, "y": 0 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "count(ALERTS{alertstate=\"firing\", alertname!~\"Watchdog|LogsWatchdog\"}) or vector(0)" } ],
      "fieldConfig": { "defaults": { "unit": "none",
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "red", "value": 1 } ] } }, "overrides": [] },
      "options": { "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false }, "colorMode": "background", "graphMode": "none", "textMode": "value" }
    },
    {
      "id": 7, "type": "timeseries", "title": "CPU by mode",
      "gridPos": { "h": 8, "w": 12, "x": 0, "y": 4 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{mode}}",
        "expr": "sum by (mode) (rate(node_cpu_seconds_total{job=\"node\", mode!=\"idle\"}[$__rate_interval])) / scalar(count(node_cpu_seconds_total{job=\"node\", mode=\"idle\"}))" } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 30, "lineWidth": 1, "showPoints": "never", "stacking": { "mode": "normal", "group": "A" } } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 8, "type": "timeseries", "title": "Memory",
      "gridPos": { "h": 8, "w": 12, "x": 12, "y": 4 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "used", "expr": "node_memory_MemTotal_bytes{job=\"node\"} - node_memory_MemAvailable_bytes{job=\"node\"}" },
        { "refId": "B", "legendFormat": "cache+buffers", "expr": "node_memory_Cached_bytes{job=\"node\"} + node_memory_Buffers_bytes{job=\"node\"}" },
        { "refId": "C", "legendFormat": "available", "expr": "node_memory_MemAvailable_bytes{job=\"node\"}" },
        { "refId": "D", "legendFormat": "swap used", "expr": "node_memory_SwapTotal_bytes{job=\"node\"} - node_memory_SwapFree_bytes{job=\"node\"}" }
      ],
      "fieldConfig": { "defaults": { "unit": "bytes", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 9, "type": "bargauge", "title": "Disk usage by mountpoint",
      "gridPos": { "h": 8, "w": 8, "x": 0, "y": 12 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{mountpoint}}", "expr": "1 - instance:node_filesystem_avail:ratio", "instant": true } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.85 }, { "color": "red", "value": 0.95 } ] } }, "overrides": [] },
      "options": { "displayMode": "gradient", "orientation": "horizontal", "showUnfilled": true,
        "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false } }
    },
    {
      "id": 10, "type": "timeseries", "title": "Disk IO",
      "gridPos": { "h": 8, "w": 8, "x": 8, "y": 12 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "read", "expr": "sum(rate(node_disk_read_bytes_total{job=\"node\"}[$__rate_interval]))" },
        { "refId": "B", "legendFormat": "write", "expr": "sum(rate(node_disk_written_bytes_total{job=\"node\"}[$__rate_interval]))" }
      ],
      "fieldConfig": { "defaults": { "unit": "Bps", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 11, "type": "timeseries", "title": "Network (physical NICs)",
      "gridPos": { "h": 8, "w": 8, "x": 16, "y": 12 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "rx {{device}}", "expr": "sum by (device) (rate(node_network_receive_bytes_total{job=\"node\"}[$__rate_interval]))" },
        { "refId": "B", "legendFormat": "tx {{device}}", "expr": "sum by (device) (rate(node_network_transmit_bytes_total{job=\"node\"}[$__rate_interval]))" }
      ],
      "fieldConfig": { "defaults": { "unit": "Bps", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 12, "type": "timeseries", "title": "Load average",
      "gridPos": { "h": 8, "w": 8, "x": 0, "y": 20 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [
        { "refId": "A", "legendFormat": "load1", "expr": "node_load1{job=\"node\"}" },
        { "refId": "B", "legendFormat": "load5", "expr": "node_load5{job=\"node\"}" },
        { "refId": "C", "legendFormat": "load15", "expr": "node_load15{job=\"node\"}" },
        { "refId": "D", "legendFormat": "vCPU", "expr": "count(node_cpu_seconds_total{job=\"node\", mode=\"idle\"})" }
      ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 0, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "list", "placement": "bottom", "showLegend": true }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 13, "type": "timeseries", "title": "Container CPU (cores) by service",
      "gridPos": { "h": 8, "w": 8, "x": 8, "y": 20 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{service}}",
        "expr": "sum by (service) (rate(container_cpu_usage_seconds_total{job=\"cadvisor\", service!=\"\"}[$__rate_interval]))" } ],
      "fieldConfig": { "defaults": { "unit": "short", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "table", "placement": "right", "showLegend": true, "calcs": ["mean", "max"] }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 14, "type": "timeseries", "title": "Container memory (working set)",
      "gridPos": { "h": 8, "w": 8, "x": 16, "y": 20 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{service}}", "expr": "service:container_memory_working_set:bytes" } ],
      "fieldConfig": { "defaults": { "unit": "bytes", "min": 0,
        "custom": { "drawStyle": "line", "fillOpacity": 10, "lineWidth": 1, "showPoints": "never" } }, "overrides": [] },
      "options": { "legend": { "displayMode": "table", "placement": "right", "showLegend": true, "calcs": ["lastNotNull", "max"] }, "tooltip": { "mode": "multi", "sort": "desc" } }
    },
    {
      "id": 15, "type": "bargauge", "title": "Container memory vs mem_limit",
      "gridPos": { "h": 9, "w": 12, "x": 0, "y": 28 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "legendFormat": "{{service}}", "expr": "service:container_memory_limit:ratio", "instant": true } ],
      "fieldConfig": { "defaults": { "unit": "percentunit", "min": 0, "max": 1,
        "thresholds": { "mode": "absolute", "steps": [ { "color": "green", "value": null }, { "color": "orange", "value": 0.75 }, { "color": "red", "value": 0.9 } ] } }, "overrides": [] },
      "options": { "displayMode": "gradient", "orientation": "horizontal", "showUnfilled": true,
        "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false } }
    },
    {
      "id": 16, "type": "table", "title": "Scrape targets",
      "gridPos": { "h": 9, "w": 12, "x": 12, "y": 28 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "up", "format": "table", "instant": true } ],
      "transformations": [
        { "id": "organize", "options": { "excludeByName": { "Time": true, "__name__": true, "env": true, "lab": true }, "renameByName": { "Value": "state" } } },
        { "id": "sortBy", "options": { "sort": [ { "field": "state", "desc": false } ] } }
      ],
      "fieldConfig": { "defaults": {}, "overrides": [
        { "matcher": { "id": "byName", "options": "state" }, "properties": [
          { "id": "mappings", "value": [ { "type": "value", "options": { "0": { "text": "DOWN", "color": "red" }, "1": { "text": "UP", "color": "green" } } } ] },
          { "id": "custom.cellOptions", "value": { "type": "color-background" } }
        ] }
      ] },
      "options": { "showHeader": true, "cellHeight": "sm" }
    },
    {
      "id": 17, "type": "table", "title": "Firing alerts (vmalert -> ALERTS)",
      "gridPos": { "h": 8, "w": 24, "x": 0, "y": 37 },
      "datasource": { "type": "prometheus", "uid": "victoriametrics" },
      "targets": [ { "refId": "A", "expr": "ALERTS{alertstate=\"firing\", alertname!~\"Watchdog|LogsWatchdog\"}", "format": "table", "instant": true } ],
      "transformations": [
        { "id": "organize", "options": { "excludeByName": { "Time": true, "Value": true, "__name__": true, "alertstate": true, "lab": true } } }
      ],
      "fieldConfig": { "defaults": {}, "overrides": [
        { "matcher": { "id": "byName", "options": "severity" }, "properties": [
          { "id": "mappings", "value": [ { "type": "value", "options": { "critical": { "color": "red" }, "warning": { "color": "orange" }, "info": { "color": "blue" } } } ] },
          { "id": "custom.cellOptions", "value": { "type": "color-text" } }
        ] }
      ] },
      "options": { "showHeader": true, "cellHeight": "sm" }
    }
  ]
}
```

</details>

<details>
<summary><code>configs/grafana/provisioning/alerting/contact-points.yml</code></summary>

```yaml
# =============================================================================
# Grafana Alerting as code: контактная точка и политика уведомлений.
# Основной алертинг стенда — vmalert -> Alertmanager. Если кто-то создаст
# Grafana-managed алерт в UI, он тоже уйдёт в тот же Alertmanager (и дальше
# по тем же маршрутам: Telegram или Mailpit) — единая точка доставки.
# =============================================================================
apiVersion: 1

contactPoints:
  - orgId: 1
    name: obs-lab-alertmanager
    receivers:
      - uid: obs-lab-alertmanager
        type: prometheus-alertmanager
        settings:
          url: http://alertmanager:9093
        disableResolveMessage: false

policies:
  - orgId: 1
    receiver: obs-lab-alertmanager
    group_by: ["grafana_folder", "alertname"]
    group_wait: 30s
    group_interval: 5m
    repeat_interval: 4h
```

</details>

<details>
<summary><code>configs/grafana/provisioning/dashboards/dashboards.yml</code></summary>

```yaml
# =============================================================================
# Provisioning дашбордов из файлов. Папки Grafana = подкаталоги
# configs/grafana/dashboards/ (Overview, Applications, Logs, Community).
# Community/ наполняет scripts/fetch-dashboards.sh (дашборды grafana.com по ID).
# allowUiUpdates: false — дашборды as code, правки через Git.
# =============================================================================
apiVersion: 1

providers:
  - name: obs-lab
    orgId: 1
    type: file
    disableDeletion: true
    allowUiUpdates: false
    updateIntervalSeconds: 60
    options:
      path: /var/lib/grafana-dashboards
      foldersFromFilesStructure: true
```

</details>

<details>
<summary><code>configs/grafana/provisioning/datasources/datasources.yml</code></summary>

```yaml
# =============================================================================
# Provisioning источников данных Grafana (UID фиксированы — на них ссылаются
# дашборды и scripts/fetch-dashboards.sh). editable: false — правки только в Git.
# =============================================================================
apiVersion: 1

datasources:
  # VictoriaMetrics совместима с Prometheus API -> встроенный тип prometheus.
  # manageAlerts: правила vmalert видны в Grafana Alerting (только чтение,
  # VictoriaMetrics проксирует /api/v1/rules в vmalert через -vmalert.proxyURL).
  - name: VictoriaMetrics
    uid: victoriametrics
    type: prometheus
    access: proxy
    url: http://victoriametrics:8428
    isDefault: true
    editable: false
    jsonData:
      httpMethod: POST
      timeInterval: 15s
      prometheusType: Prometheus
      prometheusVersion: 2.24.0
      manageAlerts: true
      alertmanagerUid: alertmanager

  # Плагин victoriametrics-logs-datasource ставится через GF_PLUGINS_PREINSTALL.
  # derivedFields: поле trace_id в записи лога -> кнопка "Открыть трейс"
  # (VictoriaTraces). "$$" — экранирование "$" от подстановки переменных окружения
  # при provisioning: в Grafana попадёт ${__value.raw}.
  - name: VictoriaLogs
    uid: victorialogs
    type: victoriametrics-logs-datasource
    access: proxy
    url: http://victorialogs:9428
    editable: false
    jsonData:
      maxLines: 1000
      derivedFields:
        - name: trace_id
          matcherType: label
          matcherRegex: trace_id
          datasourceUid: victoriatraces
          url: "$${__value.raw}"
          urlDisplayLabel: "Открыть трейс"

  # VictoriaTraces отдаёт Jaeger Query API -> встроенный тип jaeger.
  # tracesToLogsV2: из спана — в логи этого же трейса (VictoriaLogs, Grafana >= 12.2).
  - name: VictoriaTraces
    uid: victoriatraces
    type: jaeger
    access: proxy
    url: http://victoriatraces:10428/select/jaeger
    editable: false
    jsonData:
      nodeGraph:
        enabled: true
      traceQuery:
        timeShiftEnabled: true
        spanStartTimeShift: "-5m"
        spanEndTimeShift: "5m"
      tracesToLogsV2:
        datasourceUid: victorialogs
        spanStartTimeShift: "-5m"
        spanEndTimeShift: "5m"
        filterByTraceID: false
        filterBySpanID: false
        customQuery: true
        query: 'trace_id:="$${__trace.traceId}"'

  # Просмотр/создание silence в Grafana (Alerting -> Silences, выбрать Alertmanager).
  - name: Alertmanager
    uid: alertmanager
    type: alertmanager
    access: proxy
    url: http://alertmanager:9093
    editable: false
    jsonData:
      implementation: prometheus
      handleGrafanaManagedAlerts: false
```

</details>

<details>
<summary><code>configs/nginx/nginx.conf</code></summary>

```nginx
# =============================================================================
# configs/nginx/nginx.conf — edge reverse proxy (nginxinc/nginx-unprivileged,
# UID 101, read-only rootfs: pid и temp-каталоги в /tmp (tmpfs)).
# Виртуальные хосты — configs/nginx/templates/lab.conf.template (envsubst).
# =============================================================================
worker_processes auto;
pid /tmp/nginx.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;
    server_tokens off;

    sendfile          on;
    tcp_nopush        on;
    keepalive_timeout 65;
    client_max_body_size    10m;
    client_body_buffer_size 128k;

    client_body_temp_path /tmp/client_temp;
    proxy_temp_path       /tmp/proxy_temp;
    fastcgi_temp_path     /tmp/fastcgi_temp;
    uwsgi_temp_path       /tmp/uwsgi_temp;
    scgi_temp_path        /tmp/scgi_temp;

    # Корреляция: используем X-Request-ID клиента либо генерируем свой ($request_id).
    map $http_x_request_id $req_id {
        default $http_x_request_id;
        ""      $request_id;
    }

    map $http_upgrade $connection_upgrade {
        default upgrade;
        ""      close;
    }

    # JSON access-лог: VictoriaLogs разбирает поля автоматически (request_id, status и т.д.).
    # Поле называется http_host, а не host: "host" — метка потока Alloy (имя VM),
    # одинаковое имя поля и метки дало бы дубль в записи VictoriaLogs.
    log_format json_access escape=json
        '{"time":"$time_iso8601","level":"info","logger":"nginx.access",'
        '"msg":"$request_method $host$request_uri -> $status",'
        '"request_id":"$req_id","remote_addr":"$remote_addr","http_host":"$host",'
        '"method":"$request_method","uri":"$request_uri","status":$status,'
        '"body_bytes_sent":$body_bytes_sent,"request_time":$request_time,'
        '"upstream_addr":"$upstream_addr","upstream_status":"$upstream_status",'
        '"upstream_response_time":"$upstream_response_time",'
        '"http_user_agent":"$http_user_agent","ssl_protocol":"$ssl_protocol"}';
    access_log /dev/stdout json_access;

    # Встроенный DNS Docker: upstream-ы резолвятся при запросе, поэтому nginx
    # стартует, даже если какой-то backend (например, mailpit) не запущен.
    resolver 127.0.0.11 valid=10s ipv6=off;
    resolver_timeout 5s;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305;
    ssl_session_cache   shared:SSL:10m;
    ssl_session_timeout 1d;
    ssl_session_tickets off;

    # geo-блок $lab_allowed — IP allowlist, генерирует Terraform.
    include /etc/nginx/lab/allowlist.conf;

    include /etc/nginx/conf.d/*.conf;
}
```

</details>

<details>
<summary><code>configs/nginx/snippets/proxy-common.conf</code></summary>

```nginx
# Общие параметры проксирования.
# proxy_read_timeout здесь НЕ задаётся (по умолчанию 60s): location-ы, которым
# нужен другой таймаут, задают его сами — иначе nginx -t: "directive is duplicate".
proxy_http_version 1.1;
proxy_set_header Host              $host;
proxy_set_header X-Real-IP         $remote_addr;
proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Forwarded-Host  $host;
proxy_set_header X-Request-ID      $req_id;
proxy_connect_timeout 5s;
proxy_send_timeout    60s;
proxy_hide_header X-Frame-Options;
proxy_hide_header X-Content-Type-Options;
proxy_hide_header X-Powered-By;
# X-Request-ID отдаёт сам nginx (security-headers.conf); копия от upstream дала бы два значения.
proxy_hide_header X-Request-ID;
```

</details>

<details>
<summary><code>configs/nginx/snippets/security-headers.conf</code></summary>

```nginx
# Заголовки безопасности (уровень server; в location add_header не используются,
# поэтому наследование не ломается). Одноимённые заголовки upstream скрываются
# в proxy-common.conf, чтобы не было дублей.
add_header Strict-Transport-Security "max-age=31536000" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "SAMEORIGIN" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
add_header Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=()" always;
add_header Cross-Origin-Opener-Policy "same-origin" always;
add_header X-Request-ID $req_id always;
```

</details>

<details>
<summary><code>configs/nginx/snippets/tls.conf</code></summary>

```nginx
# Серверный сертификат от локального Root CA (terraform/tls.tf -> .generated/tls).
ssl_certificate     /etc/nginx/tls/lab.crt;
ssl_certificate_key /etc/nginx/tls/lab.key;
```

</details>

<details>
<summary><code>configs/nginx/templates/lab.conf.template</code></summary>

```nginx
# =============================================================================
# configs/nginx/templates/lab.conf.template
# Рендерится entrypoint'ом nginx (envsubst) в /etc/nginx/conf.d/lab.conf.
# Подставляются ТОЛЬКО переменные окружения контейнера: LAB_DOMAIN,
# NGINX_RATE_LIMIT_RPS. Переменные nginx ($host и т.п.) не затрагиваются.
#
# Хосты:  grafana.* (своя аутентификация Grafana + allowlist)
#         app.*     (демо-приложение, без Basic Auth, /admin закрыт)
#         alerts.*  (Alertmanager + /mailpit/, Basic Auth + allowlist)
#         vm.*      (VMUI + /vmalert/, Basic Auth + allowlist, запись закрыта)
#         logs.*    (VictoriaLogs UI, Basic Auth + allowlist, запись закрыта)
# =============================================================================
limit_req_zone  $binary_remote_addr zone=req_per_ip:10m rate=${NGINX_RATE_LIMIT_RPS}r/s;
limit_req_zone  $binary_remote_addr zone=login_per_ip:10m rate=10r/m;
limit_conn_zone $binary_remote_addr zone=conn_per_ip:10m;
limit_req_status  429;
limit_conn_status 429;

# ----------------------------- HTTP -----------------------------------------
server {
    listen 80 default_server;
    server_name _;

    location = /nginx-health {
        access_log off;
        default_type text/plain;
        return 200 "ok\n";
    }

    location / {
        return 301 https://$host$request_uri;
    }
}

# ----------------------------- HTTPS: неизвестные хосты ---------------------
server {
    listen 443 ssl default_server;
    http2 on;
    server_name _;
    include /etc/nginx/snippets/tls.conf;
    return 444;
}

# ----------------------------- Grafana --------------------------------------
server {
    listen 443 ssl;
    http2 on;
    server_name grafana.${LAB_DOMAIN};
    include /etc/nginx/snippets/tls.conf;
    include /etc/nginx/snippets/security-headers.conf;

    if ($lab_allowed = 0) {
        return 403;
    }
    limit_conn conn_per_ip 50;
    set $upstream_grafana http://grafana:3000;

    location = /metrics {
        return 404;
    }

    # Runbooks (docs/runbooks/*.md): на них ведут аннотации runbook_url алертов
    # ({{ $externalURL }}/runbooks/<Алерт>.md, -external.url vmalert = https://grafana.<домен>).
    # Markdown отдаётся как text/plain в UTF-8 и читается в браузере без рендера.
    # Доступ — тот же IP allowlist, что и к Grafana; секретов в runbooks нет.
    location /runbooks/ {
        alias /usr/share/nginx/runbooks/;
        autoindex on;
        charset utf-8;
        types {
            text/plain md;
        }
        default_type text/plain;
    }

    location = /login {
        limit_req zone=login_per_ip burst=5 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_pass $upstream_grafana;
    }

    location /api/live/ {
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_read_timeout 1h;
        proxy_pass $upstream_grafana;
    }

    location / {
        limit_req zone=req_per_ip burst=100 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_pass $upstream_grafana;
    }
}

# ----------------------------- Demo app -------------------------------------
server {
    listen 443 ssl;
    http2 on;
    server_name app.${LAB_DOMAIN};
    include /etc/nginx/snippets/tls.conf;
    include /etc/nginx/snippets/security-headers.conf;

    limit_conn conn_per_ip 50;
    set $upstream_app http://demo-app:8000;

    # Управление chaos-режимом и метрики снаружи недоступны.
    location ^~ /admin/ {
        return 403;
    }

    location = /metrics {
        return 404;
    }

    location / {
        limit_req zone=req_per_ip burst=40 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_pass $upstream_app;
    }
}

# ----------------------------- Alertmanager (+ Mailpit) ---------------------
server {
    listen 443 ssl;
    http2 on;
    server_name alerts.${LAB_DOMAIN};
    include /etc/nginx/snippets/tls.conf;
    include /etc/nginx/snippets/security-headers.conf;

    if ($lab_allowed = 0) {
        return 403;
    }
    auth_basic "obs-lab: alerts";
    auth_basic_user_file /etc/nginx/lab/htpasswd;
    limit_conn conn_per_ip 50;
    set $upstream_alertmanager http://alertmanager:9093;
    set $upstream_mailpit http://mailpit:8025;

    # Mailpit (профиль offline). Если профиль выключен — ответ 502.
    location /mailpit/ {
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_read_timeout 1h;
        proxy_pass $upstream_mailpit;
    }

    location / {
        limit_req zone=req_per_ip burst=50 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_pass $upstream_alertmanager;
    }
}

# ----------------------------- VictoriaMetrics (VMUI + vmalert) -------------
server {
    listen 443 ssl;
    http2 on;
    server_name vm.${LAB_DOMAIN};
    include /etc/nginx/snippets/tls.conf;
    include /etc/nginx/snippets/security-headers.conf;

    if ($lab_allowed = 0) {
        return 403;
    }
    auth_basic "obs-lab: victoriametrics";
    auth_basic_user_file /etc/nginx/lab/htpasswd;
    limit_conn conn_per_ip 50;
    set $upstream_vm http://victoriametrics:8428;

    location = / {
        return 302 /vmui/;
    }

    # Снаружи — только чтение: запись, импорт, снапшоты и админка закрыты.
    location ~ ^/(api/v1/(admin|import|write)|prometheus/api/v1/(admin|import|write)|snapshot|internal|-/reload|debug/pprof|influx|write|api/put|datadog|opentelemetry|newrelic) {
        return 403;
    }

    location / {
        limit_req zone=req_per_ip burst=100 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_read_timeout 120s;
        proxy_pass $upstream_vm;
    }
}

# ----------------------------- VictoriaLogs ---------------------------------
server {
    listen 443 ssl;
    http2 on;
    server_name logs.${LAB_DOMAIN};
    include /etc/nginx/snippets/tls.conf;
    include /etc/nginx/snippets/security-headers.conf;

    if ($lab_allowed = 0) {
        return 403;
    }
    auth_basic "obs-lab: victorialogs";
    auth_basic_user_file /etc/nginx/lab/htpasswd;
    limit_conn conn_per_ip 50;
    set $upstream_vl http://victorialogs:9428;

    location = / {
        return 302 /select/vmui/;
    }

    location ~ ^/(insert|internal|debug/pprof|-/reload) {
        return 403;
    }

    # Live tailing: без буферизации, длинный таймаут.
    location /select/logsql/tail {
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_buffering off;
        proxy_read_timeout 1h;
        proxy_pass $upstream_vl;
    }

    location / {
        limit_req zone=req_per_ip burst=100 nodelay;
        include /etc/nginx/snippets/proxy-common.conf;
        proxy_read_timeout 300s;
        proxy_pass $upstream_vl;
    }
}
```

</details>

<details>
<summary><code>configs/victoriametrics/scrape.yml</code></summary>

```yaml
# =============================================================================
# configs/victoriametrics/scrape.yml — встроенный scraper VictoriaMetrics
# (-promscrape.config). Это НЕЗАВИСИМЫЙ "сторож" сборщика: если vmagent упал,
# его собственный up{job="vmagent"} перестаёт поступать, а этот job продолжает
# писать up{job="vmagent-watchdog"} = 0 -> алерт VMAgentDown.
# Все собранные метрики отбрасываются: остаются только служебные up/scrape_*.
# =============================================================================
global:
  scrape_interval: 30s
  scrape_timeout: 10s

scrape_configs:
  - job_name: vmagent-watchdog
    static_configs:
      - targets: ["vmagent:8429"]
        labels:
          service: vmagent
    metric_relabel_configs:
      - source_labels: [__name__]
        regex: ".+"
        action: drop
```

</details>

<details>
<summary><code>configs/vmagent/targets/blackbox-dns.yml</code></summary>

```yaml
# file_sd: DNS-пробы. Модуль blackbox задаётся меткой __param_module.
# 127.0.0.11 — встроенный DNS Docker внутри контейнера blackbox-exporter.
- targets: ["127.0.0.11:53"]
  labels:
    __param_module: dns_docker_internal
    service: docker-dns
    scope: internal
- targets: ["1.1.1.1:53"]
  labels:
    __param_module: dns_external
    service: public-dns
    scope: external
```

</details>

<details>
<summary><code>configs/vmagent/targets/blackbox-icmp.yml</code></summary>

```yaml
# file_sd: ICMP-пробы (модуль icmp_ping).
# scope=external — проверка выхода в интернет через NAT (в офлайне ожидаемо падает,
# алерт InternetEgressDown имеет severity=info).
- targets: ["host.docker.internal"]
  labels:
    service: vm-host
    scope: internal
- targets: ["1.1.1.1"]
  labels:
    service: internet-egress
    scope: external
```

</details>

<details>
<summary><code>configs/vmagent/targets/blackbox-tcp.yml</code></summary>

```yaml
# file_sd: TCP-пробы (модуль tcp_connect). Изменения подхватываются без рестарта.
- targets: ["host.docker.internal:22"]
  labels:
    service: sshd
    scope: internal
- targets: ["postgres:5432"]
  labels:
    service: postgres
    scope: internal
```

</details>

<details>
<summary><code>configs/vmagent/vmagent.yml</code></summary>

```yaml
# =============================================================================
# configs/vmagent/vmagent.yml — конфигурация сбора метрик стенда.
#
# Плейсхолдеры %{ENV} подставляет vmagent из окружения контейнера
# (STACK_PREFIX, LAB_DOMAIN, ALERT_ENV — см. docker-compose.yml).
# Service discovery:
#   * dns_sd_configs  — demo-app (все реплики сервиса через Docker DNS);
#   * file_sd_configs — цели blackbox (targets/*.yml, перечитываются раз в 30 с);
#   * static_configs  — компоненты стека.
# Перезагрузка без рестарта: make reload  (POST /-/reload).
# =============================================================================
global:
  scrape_interval: 15s
  scrape_timeout: 10s
  external_labels:
    env: "%{ALERT_ENV}"
    lab: "%{STACK_PREFIX}"

scrape_configs:
  # ---------------------------------------------------------------------------
  # Self-monitoring стека
  # ---------------------------------------------------------------------------
  - job_name: vmagent
    static_configs:
      - targets: ["127.0.0.1:8429"]
        labels:
          service: vmagent

  - job_name: victoriametrics
    static_configs:
      - targets: ["victoriametrics:8428"]
        labels:
          service: victoriametrics

  - job_name: vmalert
    static_configs:
      - targets: ["vmalert:8880"]
        labels:
          service: vmalert

  - job_name: vmalert-logs
    static_configs:
      - targets: ["vmalert-logs:8880"]
        labels:
          service: vmalert-logs

  - job_name: alertmanager
    static_configs:
      - targets: ["alertmanager:9093"]
        labels:
          service: alertmanager

  - job_name: victorialogs
    static_configs:
      - targets: ["victorialogs:9428"]
        labels:
          service: victorialogs

  - job_name: victoriatraces
    static_configs:
      - targets: ["victoriatraces:10428"]
        labels:
          service: victoriatraces

  - job_name: grafana
    static_configs:
      - targets: ["grafana:3000"]
        labels:
          service: grafana

  - job_name: alloy
    static_configs:
      - targets: ["alloy:12345"]
        labels:
          service: alloy

  - job_name: blackbox-exporter
    static_configs:
      - targets: ["blackbox-exporter:9115"]
        labels:
          service: blackbox-exporter

  # ---------------------------------------------------------------------------
  # Хост (VM): node_exporter слушает только на docker0 (172.17.0.1:9100),
  # доступ из Docker-сетей разрешён правилом ufw (vm-bootstrap.sh).
  # ---------------------------------------------------------------------------
  - job_name: node
    static_configs:
      - targets: ["host.docker.internal:9100"]
        labels:
          service: node-exporter
    relabel_configs:
      - target_label: instance
        replacement: "%{STACK_PREFIX}-vm"

  # ---------------------------------------------------------------------------
  # Контейнеры (cAdvisor): оставляем только нужные метрики, метку service
  # выводим из имени контейнера Compose: <project>-<service>-<index>.
  # ---------------------------------------------------------------------------
  # Метку service на уровне цели НЕ ставим: у метрик контейнеров она выводится
  # из имени контейнера; у корневого cgroup и "чужих" контейнеров её нет.
  - job_name: cadvisor
    scrape_interval: 30s
    static_configs:
      - targets: ["cadvisor:8080"]
    metric_relabel_configs:
      - source_labels: [__name__]
        # Одна строка в YAML: "\" в конце строки внутри двойных кавычек склеивает
        # продолжение без пробела (ведущие пробелы продолжения отбрасываются).
        regex: "container_(cpu_usage_seconds_total|cpu_cfs_periods_total|cpu_cfs_throttled_periods_total|\
          memory_working_set_bytes|memory_rss|memory_cache|spec_memory_limit_bytes|spec_cpu_quota|spec_cpu_period|\
          network_receive_bytes_total|network_transmit_bytes_total|\
          network_receive_packets_dropped_total|network_transmit_packets_dropped_total|\
          fs_usage_bytes|fs_limit_bytes|fs_reads_bytes_total|fs_writes_bytes_total|\
          last_seen|start_time_seconds|oom_events_total)|machine_cpu_cores|machine_memory_bytes|cadvisor_version_info"
        action: keep
      - source_labels: [name]
        regex: "%{STACK_PREFIX}-(.+)-[0-9]+"
        target_label: service
        replacement: "$1"
      - regex: "id"
        action: labeldrop

  # ---------------------------------------------------------------------------
  # PostgreSQL
  # ---------------------------------------------------------------------------
  - job_name: postgres
    static_configs:
      - targets: ["postgres-exporter:9187"]
        labels:
          service: postgres

  # ---------------------------------------------------------------------------
  # Демо-приложение: DNS service discovery (масштабирование
  # `docker compose up -d --scale demo-app=3` подхватится автоматически).
  # ---------------------------------------------------------------------------
  - job_name: demo-app
    # Защита от взрыва кардинальности (README 2.8): обычный demo-app отдаёт
    # ~400 рядов; сверх 2000 уникальных рядов за сутки новые ряды target'а
    # отбрасываются (метрики scrape_series_*; алерт ScrapeTargetSeriesLimitExceeded).
    # Остальные цели ограничены -promscrape.seriesLimitPerTarget (docker-compose.yml).
    series_limit: 2000
    dns_sd_configs:
      - names: ["demo-app"]
        type: A
        port: 8000
    relabel_configs:
      - target_label: service
        replacement: demo-app

  # ---------------------------------------------------------------------------
  # Blackbox: HTTPS через nginx (Docker DNS-алиасы *.LAB_DOMAIN -> nginx),
  # проверка цепочки до локального CA и срока действия сертификата.
  # ---------------------------------------------------------------------------
  - job_name: blackbox-http
    metrics_path: /probe
    params:
      module: [https_2xx]
    static_configs:
      - targets: ["https://grafana.%{LAB_DOMAIN}/api/health"]
        labels:
          service: grafana
      - targets: ["https://app.%{LAB_DOMAIN}/health"]
        labels:
          service: demo-app
    relabel_configs: &blackbox_relabel
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: blackbox-exporter:9115

  # Защищённые Basic Auth UI: без учётных данных ожидаем 401 (TLS проверяется).
  # Пути выбраны без redirect: "location = /" отдаёт 302 раньше фазы auth_basic.
  - job_name: blackbox-http-auth
    metrics_path: /probe
    params:
      module: [https_401]
    static_configs:
      - targets: ["https://alerts.%{LAB_DOMAIN}/"]
        labels:
          service: alertmanager
      - targets: ["https://vm.%{LAB_DOMAIN}/vmui/"]
        labels:
          service: victoriametrics
      - targets: ["https://logs.%{LAB_DOMAIN}/select/vmui/"]
        labels:
          service: victorialogs
    relabel_configs: *blackbox_relabel

  # Внешняя зависимость канала алертов: Telegram Bot API через NAT VM.
  - job_name: blackbox-http-external
    scrape_interval: 60s
    metrics_path: /probe
    params:
      module: [http_2xx_external]
    static_configs:
      - targets: ["https://api.telegram.org"]
        labels:
          service: telegram-api
          scope: external
    relabel_configs: *blackbox_relabel

  - job_name: blackbox-tcp
    metrics_path: /probe
    params:
      module: [tcp_connect]
    file_sd_configs:
      - files: ["/etc/vmagent/targets/blackbox-tcp.yml"]
    relabel_configs: *blackbox_relabel

  - job_name: blackbox-icmp
    metrics_path: /probe
    params:
      module: [icmp_ping]
    file_sd_configs:
      - files: ["/etc/vmagent/targets/blackbox-icmp.yml"]
    relabel_configs: *blackbox_relabel

  # Модуль задаётся для каждой цели меткой __param_module в targets-файле.
  - job_name: blackbox-dns
    metrics_path: /probe
    file_sd_configs:
      - files: ["/etc/vmagent/targets/blackbox-dns.yml"]
    relabel_configs: *blackbox_relabel
```

</details>

<details>
<summary><code>configs/vmalert/rules-logs/logs-alerts.yml</code></summary>

```yaml
# =============================================================================
# configs/vmalert/rules-logs/logs-alerts.yml — правила по ЛОГАМ (LogsQL).
# Выполняет отдельный экземпляр vmalert-logs (-datasource.url=VictoriaLogs,
# -rule.defaultRuleType=vlogs): у одного vmalert может быть только один datasource.
#
# * Фильтр по времени в expr НЕ пишется: vmalert сам добавляет _time:<interval группы>.
# * Выражение обязано заканчиваться stats-пайпом; поля "by (...)" становятся метками
#   алерта/ряда, порог задаётся пайпом filter.
# * Recording-правила пишут результат в VictoriaMetrics (-remoteWrite.url) —
#   так появляются метрики "из логов" (дашборд Logs Explorer).
# * Метки detected_level нормализованы Alloy: info, warn, error, fatal (и debug).
# Проверка синтаксиса: make lint (vmalert -dryRun -rule.defaultRuleType=vlogs).
# =============================================================================
groups:
  # Heartbeat цепочки VictoriaLogs -> vmalert-logs -> Alertmanager (как Watchdog).
  # stats count() без by всегда возвращает одну строку, поэтому алерт горит всегда.
  - name: obs-logs-watchdog
    type: vlogs
    interval: 1m
    rules:
      - alert: LogsWatchdog
        expr: '* | stats count() as rows'
        labels:
          severity: none
        annotations:
          summary: "Heartbeat алертинга по логам (должен гореть всегда)"
          description: "Если пропал из Alertmanager — vmalert-logs или VictoriaLogs не работают."
          runbook_url: "{{ $externalURL }}/runbooks/LogsWatchdog.md"

  # Безопасность: перебор SSH (journald, юнит ssh.service; сообщения пишет sshd
  # или sshd-session/sshd-auth в OpenSSH >= 9.8 — все они внутри ssh.service).
  - name: obs-logs-security
    type: vlogs
    interval: 2m
    rules:
      - alert: SSHBruteForceDetected
        expr: >-
          {job="systemd-journal", unit="ssh.service"} ("Invalid user" or "Failed password" or "Failed publickey")
          | extract "from <ip> port "
          | filter ip:*
          | stats by (ip) count() as failures
          | filter failures:>=10
        labels:
          severity: warning
          service: ssh
        annotations:
          summary: "SSH: {{ $value }} неудачных попыток входа с {{ $labels.ip }} за 2 минуты"
          description: "Похоже на перебор пользователей/ключей. fail2ban должен заблокировать адрес (кроме 127.0.0.1)."
          runbook: "sudo fail2ban-client status sshd; journalctl -u ssh -n 50; make chaos-ssh (учебная имитация)"
          runbook_url: "{{ $externalURL }}/runbooks/SSHBruteForceDetected.md"
          dashboard_uid: obs-logs-explorer

      # Успешный вход по SSH с ПУБЛИЧНОГО IPv4. Входы из частных сетей (стенд, хост,
      # Tailscale/CGNAT) — норма: make на хосте ходит на VM по SSH постоянно.
      # Строки блока сворачиваются YAML в одну (>-): продолжение фильтра — с того же отступа,
      # иначе folded-скаляр сохранит перевод строки.
      - alert: SSHLoginFromPublicAddress
        expr: >-
          {job="systemd-journal", unit="ssh.service"} "Accepted"
          | extract "from <ip> port "
          | filter ip:ipv4_range("0.0.0.0/0") -ip:ipv4_range("10.0.0.0/8") -ip:ipv4_range("172.16.0.0/12")
          -ip:ipv4_range("192.168.0.0/16") -ip:ipv4_range("127.0.0.0/8") -ip:ipv4_range("100.64.0.0/10")
          | stats by (ip) count() as logins
          | filter logins:>0
        labels:
          severity: warning
          service: ssh
        annotations:
          summary: "SSH: успешный вход с публичного адреса {{ $labels.ip }}"
          description: "Стенд живёт в закрытой сети: вход с публичного IPv4 — либо проброшен порт, либо ключ скомпрометирован."
          runbook: "last -i | head; journalctl -u ssh | grep Accepted; проверьте ~/.ssh/authorized_keys"
          runbook_url: "{{ $externalURL }}/runbooks/SSHLoginFromPublicAddress.md"
          dashboard_uid: obs-logs-explorer

      # Неудачи sudo: неверный пароль или пользователь не в sudoers. Удачный sudo — норма
      # (make backup-timer-install и др.), поэтому алерт только на отказы. Одна неудача
      # даёт 1–2 строки (pam_unix + итог sudo), поэтому в тексте — «строк», а не «попыток».
      - alert: SudoAuthFailure
        expr: >-
          {job="systemd-journal", syslog_identifier="sudo"} ("incorrect password attempt" or "NOT in sudoers" or "authentication failure")
          | stats count() as failures
          | filter failures:>0
        labels:
          severity: warning
          service: ssh
        annotations:
          summary: "sudo: {{ $value }} строк об отказе за 2 минуты"
          description: "Неверный пароль sudo или пользователь не в sudoers — попытка повышения привилегий."
          runbook: "journalctl -t sudo -n 50; last -i | head"
          runbook_url: "{{ $externalURL }}/runbooks/SudoAuthFailure.md"
          dashboard_uid: obs-logs-explorer

      # Перебор паролей на edge: всплеск 401 с одного адреса. Basic Auth закрывает alerts./vm./logs.;
      # /login Grafana при неверном пароле тоже отвечает 401 — такой перебор попадает сюда же.
      # Порог 20 за 2 минуты: make verify даёт 3 штуки 401 (по одной на vhost), браузер — 1 на vhost.
      # Пробы blackbox (https_401 на три vhost) сами дают ~23 штуки 401 за 2 минуты с одного адреса —
      # без исключения алерт горит постоянно (найдено при первом запуске, 2026-12-29).
      - alert: EdgeBasicAuthBruteForce
        expr: >-
          {service="nginx"} status:=401 -http_user_agent:"Blackbox-Exporter"*
          | stats by (remote_addr) count() as failures
          | filter failures:>=20
        labels:
          severity: warning
          service: nginx
        annotations:
          summary: "nginx: {{ $value }} отказов Basic Auth с {{ $labels.remote_addr }} за 2 минуты"
          description: "Похоже на перебор паролей служебных UI (Alertmanager, VMUI, VictoriaLogs — Basic Auth; Grafana — /login). Адрес уже прошёл IP allowlist."
          runbook: "Logs Explorer: {service=\"nginx\"} status:=401; сузьте allowed_cidrs; make chaos-basic-auth (учебная имитация)"
          runbook_url: "{{ $externalURL }}/runbooks/EdgeBasicAuthBruteForce.md"
          dashboard_uid: obs-logs-explorer

  # Приложения и edge: всплески ошибок в логах (дополняют метрические алерты:
  # срабатывают и там, где метрик нет — любые сервисы стека, journald).
  - name: obs-logs-app
    type: vlogs
    interval: 1m
    rules:
      - alert: DemoAppErrorLogBurst
        expr: '{service="demo-app", detected_level="error"} | stats count() as errors | filter errors:>=30'
        for: 2m
        labels:
          severity: warning
          service: demo-app
        annotations:
          summary: "demo-app: {{ $value }} ERROR-записей в логах за минуту"
          description: "Всплеск ошибок в логах приложения (база: единицы в минуту от синтетического /api/error)."
          runbook: "Logs Explorer: {service=\"demo-app\"} detected_level:=error; make chaos-status"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppErrorLogBurst.md"
          dashboard_uid: obs-logs-explorer

      - alert: EdgeHttp5xxLogBurst
        expr: '{service="nginx"} status:>=500 | stats by (http_host) count() as errors | filter errors:>=30'
        for: 2m
        labels:
          severity: warning
          service: nginx
        annotations:
          summary: "nginx: {{ $value }} ответов 5xx за минуту для {{ $labels.http_host }}"
          description: "Edge отдаёт 5xx: упал upstream (502/504) или приложение возвращает ошибки."
          runbook: "Logs Explorer: {service=\"nginx\"} status:>=500; docker compose ps"
          runbook_url: "{{ $externalURL }}/runbooks/EdgeHttp5xxLogBurst.md"
          dashboard_uid: obs-logs-explorer

      - alert: ContainerFatalLogs
        expr: '{job="docker", detected_level=~"fatal|panic"} | stats by (service) count() as fatal_logs | filter fatal_logs:>0'
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.service }}: FATAL/PANIC в логах ({{ $value }} за минуту)"
          description: "Компонент сообщил о фатальной ошибке — вероятен рестарт или потеря функции."
          runbook: "docker compose logs --tail=200 {{ $labels.service }}; docker compose ps"
          runbook_url: "{{ $externalURL }}/runbooks/ContainerFatalLogs.md"
          dashboard_uid: obs-logs-explorer

  # Метрики из логов: число записей в минуту (пишутся в VictoriaMetrics).
  - name: obs-logs-recording
    type: vlogs
    interval: 1m
    rules:
      - record: logs:entries_by_level:count1m
        expr: '{job="docker"} | stats by (service, detected_level) count() as entries'
      - record: logs:edge_requests_by_status:count1m
        expr: '{service="nginx"} | stats by (status) count() as requests'
      - record: logs:ssh_auth_failures:count1m
        expr: '{job="systemd-journal", unit="ssh.service"} ("Invalid user" or "Failed password" or "Failed publickey") | stats count() as failures'
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-app.yml</code></summary>

```yaml
# =============================================================================
# alerts-app.yml — демо-приложение: доступность и RED-метрики.
# Метка service="demo-app" нужна для inhibit_rules в Alertmanager.
# =============================================================================
groups:
  - name: obs-demo-app
    interval: 30s
    rules:
      # При остановке контейнера цель исчезает из DNS SD (up-ряда нет вовсе),
      # поэтому "or vector(0)" — классический приём против "тихого" отсутствия.
      - alert: DemoAppDown
        expr: (sum(up{job="demo-app"}) or vector(0)) == 0
        for: 1m
        labels:
          severity: critical
          service: demo-app
        annotations:
          summary: "demo-app недоступно (нет ни одной живой реплики)"
          description: "Ни одна цель job=demo-app не отвечает на /metrics больше минуты."
          runbook: "docker compose ps demo-app; docker compose logs --tail=100 demo-app; make up"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppDown.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppHigh5xxRate
        expr: job:http_requests_5xx:ratio_rate5m{job="demo-app"} > 0.05
        for: 2m
        labels:
          severity: warning
          service: demo-app
        annotations:
          summary: "demo-app: доля 5xx {{ $value | humanizePercentage }}"
          description: "Больше 5% ответов — ошибки сервера (5m окно)."
          runbook: "Логи ошибок: Grafana -> Logs Explorer, запрос {service=\"demo-app\"} level:=error; make chaos-status"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppHigh5xxRate.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppHigh5xxRate
        expr: job:http_requests_5xx:ratio_rate5m{job="demo-app"} > 0.20
        for: 2m
        labels:
          severity: critical
          service: demo-app
        annotations:
          summary: "demo-app: доля 5xx {{ $value | humanizePercentage }} (критично)"
          description: "Больше 20% ответов — ошибки сервера."
          runbook: "Проверьте PostgreSQL и chaos-режим: curl /admin/chaos изнутри сети app"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppHigh5xxRate.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppHighLatencyP95
        expr: job:http_request_duration_seconds:p95_5m{job="demo-app"} > 0.5
        for: 5m
        labels:
          severity: warning
          service: demo-app
        annotations:
          summary: "demo-app: p95 latency {{ $value | humanizeDuration }}"
          description: "95-й перцентиль задержки выше 500 мс."
          runbook: "Дашборд Demo App RED: latency by route; проверьте /api/slow и CPU"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppHighLatencyP95.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppHighLatencyP95
        expr: job:http_request_duration_seconds:p95_5m{job="demo-app"} > 1.5
        for: 5m
        labels:
          severity: critical
          service: demo-app
        annotations:
          summary: "demo-app: p95 latency {{ $value | humanizeDuration }} (критично)"
          description: "95-й перцентиль задержки выше 1.5 с."
          runbook: "Проверьте задержки БД (app_db_query_duration_seconds) и chaos extra latency"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppHighLatencyP95.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppNoTraffic
        expr: job:http_requests:rate5m{job="demo-app"} == 0
        for: 10m
        labels:
          severity: info
          service: demo-app
        annotations:
          summary: "demo-app не получает трафик 10 минут"
          description: "Вероятно, остановлен traffic-gen."
          runbook: "docker compose ps traffic-gen; docker compose up -d traffic-gen"
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppNoTraffic.md"
          dashboard_uid: obs-demo-red

      - alert: DemoAppDbUnhealthy
        expr: max(app_db_up{job="demo-app"}) == 0
        for: 1m
        labels:
          severity: critical
          service: demo-app
        annotations:
          summary: "demo-app не может подключиться к PostgreSQL"
          description: "Фоновая проверка SELECT 1 не проходит больше минуты."
          runbook: "docker compose ps postgres; логи: {service=\"demo-app\"} \"database error\""
          runbook_url: "{{ $externalURL }}/runbooks/DemoAppDbUnhealthy.md"
          dashboard_uid: obs-demo-red
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-blackbox.yml</code></summary>

```yaml
# =============================================================================
# alerts-blackbox.yml — синтетика: доступность эндпоинтов, TLS, TCP, ICMP, DNS.
# =============================================================================
groups:
  - name: obs-blackbox
    interval: 30s
    rules:
      - alert: EndpointDown
        expr: probe_success{job=~"blackbox-http|blackbox-http-auth"} == 0
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Эндпоинт недоступен: {{ $labels.instance }}"
          description: "HTTPS-проба через nginx не проходит 2 минуты (статус, TLS или таймаут)."
          runbook: "make verify; docker compose logs --tail=100 nginx {{ $labels.service }}"
          runbook_url: "{{ $externalURL }}/runbooks/EndpointDown.md"
          dashboard_uid: obs-lab-overview

      - alert: ExternalEndpointUnreachable
        expr: probe_success{job="blackbox-http-external"} == 0
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Telegram Bot API недоступен из VM ({{ $labels.instance }})"
          description: "Нет исходящего доступа через NAT/DNS — уведомления в Telegram не доставляются."
          runbook: "docker compose exec alertmanager wget -qO- https://api.telegram.org; см. README Troubleshooting #9; офлайн-режим: alerting_mode=offline"
          runbook_url: "{{ $externalURL }}/runbooks/ExternalEndpointUnreachable.md"
          dashboard_uid: obs-lab-overview

      - alert: TcpPortUnreachable
        expr: probe_success{job="blackbox-tcp"} == 0
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "TCP-порт недоступен: {{ $labels.instance }} ({{ $labels.service }})"
          description: "Не удаётся установить TCP-соединение."
          runbook: "sudo ufw status; docker compose ps {{ $labels.service }}"
          runbook_url: "{{ $externalURL }}/runbooks/TcpPortUnreachable.md"
          dashboard_uid: obs-lab-overview

      - alert: IcmpUnreachable
        expr: probe_success{job="blackbox-icmp", scope="internal"} == 0
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "ICMP: нет ответа от {{ $labels.instance }}"
          description: "Внутренняя ICMP-проба не проходит."
          runbook: "ping -c3 172.17.0.1 (на VM); sudo ufw status"
          runbook_url: "{{ $externalURL }}/runbooks/IcmpUnreachable.md"
          dashboard_uid: obs-lab-overview

      - alert: InternetEgressDown
        expr: probe_success{job="blackbox-icmp", scope="external"} == 0
        for: 10m
        labels:
          severity: info
        annotations:
          summary: "Нет выхода в интернет из VM (ICMP до {{ $labels.instance }})"
          description: "Ожидаемо в полностью офлайн-режиме."
          runbook: "ip route; проверьте NAT-адаптер VM"
          runbook_url: "{{ $externalURL }}/runbooks/InternetEgressDown.md"
          dashboard_uid: obs-lab-overview

      - alert: DnsProbeFailed
        expr: probe_success{job="blackbox-dns", scope="internal"} == 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Встроенный DNS Docker не отвечает ({{ $labels.instance }})"
          description: "Сервисы не смогут находить друг друга по именам."
          runbook: "docker compose exec blackbox-exporter nslookup victoriametrics 127.0.0.11; sudo systemctl restart docker"
          runbook_url: "{{ $externalURL }}/runbooks/DnsProbeFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: ExternalDnsProbeFailed
        expr: probe_success{job="blackbox-dns", scope="external"} == 0
        for: 10m
        labels:
          severity: info
        annotations:
          summary: "Внешний DNS ({{ $labels.instance }}) не резолвит api.telegram.org"
          description: "Без DNS не работает доставка в Telegram."
          runbook: "resolvectl status; cat /etc/resolv.conf"
          runbook_url: "{{ $externalURL }}/runbooks/ExternalDnsProbeFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: TlsCertExpiringSoon
        expr: instance:probe_ssl_cert_expiry:days{scope!="external"} < 30
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Сертификат {{ $labels.instance }} истекает через {{ $value | printf \"%.0f\" }} дн."
          description: "Перевыпуск: make apply (Terraform перевыпустит сертификат за cert_early_renewal_days)."
          runbook: "make apply && make up; openssl s_client -connect grafana.<домен>:443 </dev/null | openssl x509 -noout -dates"
          runbook_url: "{{ $externalURL }}/runbooks/TlsCertExpiringSoon.md"
          dashboard_uid: obs-lab-overview

      - alert: TlsCertExpiringSoon
        expr: instance:probe_ssl_cert_expiry:days{scope!="external"} < 7
        for: 10m
        labels:
          severity: critical
        annotations:
          summary: "Сертификат {{ $labels.instance }} истекает через {{ $value | printf \"%.0f\" }} дн."
          description: "Срочно перевыпустите сертификат: make apply && make up."
          runbook: "make apply && make up"
          runbook_url: "{{ $externalURL }}/runbooks/TlsCertExpiringSoon.md"
          dashboard_uid: obs-lab-overview

      - alert: ProbeSlow
        expr: avg_over_time(probe_duration_seconds{job=~"blackbox-http|blackbox-http-auth"}[5m]) > 1
        for: 10m
        labels:
          severity: info
        annotations:
          summary: "Медленная проба {{ $labels.instance }}: {{ $value | humanizeDuration }}"
          description: "Средняя длительность HTTPS-пробы выше 1 секунды."
          runbook: "Проверьте задержки nginx/upstream в логах: {service=\"nginx\"}"
          runbook_url: "{{ $externalURL }}/runbooks/ProbeSlow.md"
          dashboard_uid: obs-lab-overview
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-chaos.yml</code></summary>

```yaml
# =============================================================================
# alerts-chaos.yml — синтетический алерт для сквозной проверки доставки:
#   scripts/chaos-test.sh alert-e2e записывает в VictoriaMetrics ряд
#   obs_chaos_e2e_trigger{test_id="e2e-<unix_ts>"} = 1 (import API), алерт срабатывает,
#   затем записывается 0 -> vmalert отправляет resolved.
# В Alertmanager для него отдельный маршрут с короткими таймингами.
# =============================================================================
groups:
  - name: obs-chaos-e2e
    interval: 15s
    rules:
      - alert: ChaosE2ETest
        expr: max by (test_id) (last_over_time(obs_chaos_e2e_trigger[1m])) > 0
        for: 0s
        labels:
          severity: warning
          chaos: "true"
        annotations:
          summary: "Сквозной тест доставки алертов (test_id={{ $labels.test_id }})"
          description: "Сгенерирован scripts/chaos-test.sh alert-e2e. Ожидается FIRING, затем RESOLVED."
          runbook: "Ничего делать не нужно — это тест."
          runbook_url: "{{ $externalURL }}/runbooks/ChaosE2ETest.md"
          dashboard_uid: obs-lab-overview
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-containers.yml</code></summary>

```yaml
# =============================================================================
# alerts-containers.yml — контейнеры (cAdvisor): лимиты, троттлинг, OOM, рестарты.
# Метка service = имя сервиса Compose (см. metric_relabel_configs job cadvisor).
# =============================================================================
groups:
  - name: obs-containers
    interval: 30s
    rules:
      - alert: ContainerMemoryNearLimit
        expr: service:container_memory_limit:ratio > 0.90
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.service }}: память {{ $value | humanizePercentage }} от mem_limit"
          description: "Контейнер близок к OOM-kill по лимиту cgroup."
          runbook: "docker stats --no-stream; увеличьте mem_limit сервиса {{ $labels.service }} в docker-compose.yml"
          runbook_url: "{{ $externalURL }}/runbooks/ContainerMemoryNearLimit.md"
          dashboard_uid: obs-lab-overview

      - alert: ContainerCpuThrottlingHigh
        expr: |
          sum by (service) (rate(container_cpu_cfs_throttled_periods_total{job="cadvisor", service!=""}[5m]))
            /
          sum by (service) (rate(container_cpu_cfs_periods_total{job="cadvisor", service!=""}[5m])) > 0.5
        for: 15m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.service }}: CPU-троттлинг {{ $value | humanizePercentage }} периодов"
          description: "Лимит cpus слишком мал для текущей нагрузки."
          runbook: "Увеличьте cpus сервиса {{ $labels.service }} или снизьте нагрузку (TRAFFIC_RPS)"
          runbook_url: "{{ $externalURL }}/runbooks/ContainerCpuThrottlingHigh.md"
          dashboard_uid: obs-lab-overview

      - alert: ContainerOomKilled
        expr: increase(container_oom_events_total{job="cadvisor", service!=""}[10m]) > 0
        for: 0m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.service }}: OOM-события в контейнере"
          description: "Процесс внутри контейнера {{ $labels.name }} убит по лимиту памяти."
          runbook: "docker inspect {{ $labels.name }} --format '{{`{{.State.OOMKilled}}`}}'; поднимите mem_limit"
          runbook_url: "{{ $externalURL }}/runbooks/ContainerOomKilled.md"
          dashboard_uid: obs-lab-overview

      - alert: ContainerRestartLoop
        expr: changes(container_start_time_seconds{job="cadvisor", service!=""}[15m]) > 2
        for: 0m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.service }}: контейнер перезапускался {{ $value }} раз за 15 минут"
          description: "Похоже на crash loop."
          runbook: "docker compose logs --tail=200 {{ $labels.service }}; docker compose ps"
          runbook_url: "{{ $externalURL }}/runbooks/ContainerRestartLoop.md"
          dashboard_uid: obs-lab-overview
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-host.yml</code></summary>

```yaml
# =============================================================================
# alerts-host.yml — VM (node_exporter): CPU, RAM, диск, время, systemd, бэкапы.
# =============================================================================
groups:
  - name: obs-host
    interval: 30s
    rules:
      - alert: HostExporterDown
        expr: up{job="node"} == 0
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "node_exporter недоступен ({{ $labels.instance }})"
          description: "vmagent не может собрать метрики хоста 2 минуты. Метрики VM не обновляются."
          runbook: "docker compose ps node-exporter; sudo ufw status | grep 9100; curl -s http://172.17.0.1:9100/metrics | head"
          runbook_url: "{{ $externalURL }}/runbooks/HostExporterDown.md"
          dashboard_uid: obs-lab-overview

      - alert: HostHighCpuUsage
        expr: instance:node_cpu_utilisation:ratio > 0.85
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Высокая загрузка CPU: {{ $value | humanizePercentage }}"
          description: "Загрузка CPU {{ $labels.instance }} выше 85% более 5 минут."
          runbook: "top -o %CPU; docker stats --no-stream; проверьте chaos-test cpu"
          runbook_url: "{{ $externalURL }}/runbooks/HostHighCpuUsage.md"
          dashboard_uid: obs-lab-overview

      - alert: HostHighLoad
        expr: |
          node_load5{job="node"}
            / on (instance)
          count by (instance) (node_cpu_seconds_total{job="node", mode="idle"}) > 2
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Load average 5m в {{ $value | printf \"%.1f\" }} раза выше числа vCPU"
          description: "Длительная очередь на CPU/IO на {{ $labels.instance }}."
          runbook: "uptime; vmstat 1 5; iostat -x 1 3"
          runbook_url: "{{ $externalURL }}/runbooks/HostHighLoad.md"
          dashboard_uid: obs-lab-overview

      - alert: HostMemoryHigh
        expr: instance:node_memory_utilisation:ratio > 0.90
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Память VM занята на {{ $value | humanizePercentage }}"
          description: "Доступной памяти меньше 10% более 5 минут."
          runbook: "free -h; docker stats --no-stream"
          runbook_url: "{{ $externalURL }}/runbooks/HostMemoryHigh.md"
          dashboard_uid: obs-lab-overview

      - alert: HostMemoryHigh
        expr: instance:node_memory_utilisation:ratio > 0.97
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Память VM почти исчерпана: {{ $value | humanizePercentage }}"
          description: "Высокий риск OOM-kill контейнеров."
          runbook: "free -h; dmesg -T | grep -i oom | tail; уменьшите mem_limit или добавьте RAM VM"
          runbook_url: "{{ $externalURL }}/runbooks/HostMemoryHigh.md"
          dashboard_uid: obs-lab-overview

      - alert: HostOomKillDetected
        expr: increase(node_vmstat_oom_kill{job="node"}[10m]) > 0
        for: 0m
        labels:
          severity: warning
        annotations:
          summary: "Обнаружен OOM kill на {{ $labels.instance }}"
          description: "Ядро завершило процесс(ы) из-за нехватки памяти за последние 10 минут."
          runbook: "dmesg -T | grep -i 'killed process'; docker ps -a --filter status=exited"
          runbook_url: "{{ $externalURL }}/runbooks/HostOomKillDetected.md"
          dashboard_uid: obs-lab-overview

      - alert: HostDiskSpaceLow
        expr: |
          instance:node_filesystem_avail:ratio < 0.15
            and on (instance, device, mountpoint)
          node_filesystem_readonly{job="node"} == 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Мало места на {{ $labels.mountpoint }}: свободно {{ $value | humanizePercentage }}"
          description: "Свободно меньше 15% на {{ $labels.device }} ({{ $labels.mountpoint }})."
          runbook: "df -h; sudo du -xh --max-depth=1 /var/lib/docker | sort -h; docker system df"
          runbook_url: "{{ $externalURL }}/runbooks/HostDiskSpaceLow.md"
          dashboard_uid: obs-lab-overview

      - alert: HostDiskSpaceLow
        expr: |
          instance:node_filesystem_avail:ratio < 0.05
            and on (instance, device, mountpoint)
          node_filesystem_readonly{job="node"} == 0
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Диск {{ $labels.mountpoint }} почти заполнен: свободно {{ $value | humanizePercentage }}"
          description: "VictoriaMetrics перейдёт в read-only при < 1GB свободного места (-storage.minFreeDiskSpaceBytes)."
          runbook: "Удалите временные файлы (chaos-test disk убирает свой файл сам), docker image prune -f, уменьшите retention"
          runbook_url: "{{ $externalURL }}/runbooks/HostDiskSpaceLow.md"
          dashboard_uid: obs-lab-overview

      # Место есть, а файлы не создаются: inodes заняты мелкими файлами (логи, кеши,
      # слои контейнеров). HostDiskSpaceLow этого не видит (docs/blind-spots.md).
      - alert: HostInodesLow
        expr: |
          node_filesystem_files_free{job="node", fstype!~"tmpfs|overlay|squashfs|ramfs|nsfs|fuse.*"}
            / node_filesystem_files{job="node", fstype!~"tmpfs|overlay|squashfs|ramfs|nsfs|fuse.*"} < 0.1
            and on (instance, device, mountpoint)
          node_filesystem_readonly{job="node"} == 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Кончаются inodes на {{ $labels.mountpoint }}: свободно {{ $value | humanizePercentage }}"
          description: "Место на диске есть, но новые файлы скоро перестанут создаваться: inodes заняты мелкими файлами."
          runbook: "df -i; каталог с множеством мелких файлов — в runbook"
          runbook_url: "{{ $externalURL }}/runbooks/HostInodesLow.md"
          dashboard_uid: obs-lab-overview

      # Ядро перемонтирует ФС только для чтения после ошибок ввода-вывода: контейнеры
      # и PostgreSQL перестают писать. HostDiskSpaceLow read-only ФС исключает намеренно.
      - alert: HostRootFilesystemReadOnly
        expr: node_filesystem_readonly{job="node", mountpoint="/"} == 1
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Корневая ФС {{ $labels.instance }} стала read-only"
          description: "Ядро перемонтировало / только для чтения (обычно после ошибок ввода-вывода): контейнеры и PostgreSQL не могут писать."
          runbook: "dmesg | grep -iE 'remount|I/O error|EXT4-fs error'; journalctl -k -p err -b"
          runbook_url: "{{ $externalURL }}/runbooks/HostRootFilesystemReadOnly.md"
          dashboard_uid: obs-lab-overview

      - alert: HostDiskWillFillIn24h
        expr: |
          predict_linear(node_filesystem_avail_bytes{job="node", fstype!~"tmpfs|overlay|squashfs|ramfs|nsfs|fuse.*"}[6h], 24 * 3600) < 0
            and on (instance, device, mountpoint)
          instance:node_filesystem_avail:ratio < 0.4
        for: 30m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.mountpoint }} заполнится в течение 24 часов"
          description: "Линейный прогноз по последним 6 часам предсказывает исчерпание места."
          runbook: "Проверьте retention (VM_RETENTION/VL_RETENTION) и размер бэкапов в BACKUP_ROOT"
          runbook_url: "{{ $externalURL }}/runbooks/HostDiskWillFillIn24h.md"
          dashboard_uid: obs-lab-overview

      - alert: HostDiskIOSaturation
        expr: rate(node_disk_io_time_seconds_total{job="node"}[5m]) > 0.9
        for: 15m
        labels:
          severity: warning
        annotations:
          summary: "Диск {{ $labels.device }} занят IO {{ $value | humanizePercentage }} времени"
          description: "Длительное насыщение дискового ввода-вывода."
          runbook: "iostat -x 1 5; iotop -o"
          runbook_url: "{{ $externalURL }}/runbooks/HostDiskIOSaturation.md"
          dashboard_uid: obs-lab-overview

      - alert: HostClockSkew
        expr: |
          (node_timex_offset_seconds{job="node"} > 0.05 and deriv(node_timex_offset_seconds{job="node"}[5m]) >= 0)
            or
          (node_timex_offset_seconds{job="node"} < -0.05 and deriv(node_timex_offset_seconds{job="node"}[5m]) <= 0)
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Рассинхрон времени VM: {{ $value | humanizeDuration }}"
          description: "Типично после паузы/снапшота VM. Метрики и TLS чувствительны к времени."
          runbook: "chronyc tracking; sudo chronyc makestep; проверьте синхронизацию времени гипервизора"
          runbook_url: "{{ $externalURL }}/runbooks/HostClockSkew.md"
          dashboard_uid: obs-lab-overview

      - alert: HostClockNotSynchronising
        expr: |
          min_over_time(node_timex_sync_status{job="node"}[5m]) == 0
            and
          node_timex_maxerror_seconds{job="node"} >= 16
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Часы VM не синхронизируются с NTP"
          description: "chrony не может синхронизировать время (нет сети/NTP-серверов)."
          runbook: "chronyc sources -v; systemctl status chrony; в офлайне задайте локальный NTP (NTP_SERVERS)"
          runbook_url: "{{ $externalURL }}/runbooks/HostClockNotSynchronising.md"
          dashboard_uid: obs-lab-overview

      - alert: HostSystemdUnitFailed
        expr: node_systemd_unit_state{job="node", state="failed"} == 1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "systemd unit {{ $labels.name }} в состоянии failed"
          description: "Юнит {{ $labels.name }} завершился с ошибкой."
          runbook: "systemctl status {{ $labels.name }}; journalctl -u {{ $labels.name }} -n 100"
          runbook_url: "{{ $externalURL }}/runbooks/HostSystemdUnitFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: HostSwapHigh
        expr: |
          (1 - node_memory_SwapFree_bytes{job="node"} / node_memory_SwapTotal_bytes{job="node"}) > 0.5
            and
          node_memory_SwapTotal_bytes{job="node"} > 0
        for: 15m
        labels:
          severity: warning
        annotations:
          summary: "Swap использован на {{ $value | humanizePercentage }}"
          description: "Активный свопинг замедляет VictoriaMetrics/VictoriaLogs."
          runbook: "vmstat 1 5 (si/so); увеличьте RAM VM или снизьте mem_limit сервисов"
          runbook_url: "{{ $externalURL }}/runbooks/HostSwapHigh.md"
          dashboard_uid: obs-lab-overview

      - alert: HostRebooted
        expr: (time() - node_boot_time_seconds{job="node"}) < 600
        for: 0m
        labels:
          severity: info
        annotations:
          summary: "VM перезагружена менее 10 минут назад"
          description: "Uptime {{ $value | humanizeDuration }}. Проверьте, что стек поднялся: make verify."
          runbook: "make status; make verify"
          runbook_url: "{{ $externalURL }}/runbooks/HostRebooted.md"
          dashboard_uid: obs-lab-overview

  - name: obs-backup
    interval: 60s
    rules:
      - alert: BackupFailed
        expr: obs_backup_last_status{job="node"} == 0
        for: 1m
        labels:
          severity: warning
        annotations:
          summary: "Последний бэкап стенда завершился с ошибкой"
          description: "scripts/backup.sh записал obs_backup_last_status=0."
          runbook: "journalctl -u obs-backup.service -n 200; make backup"
          runbook_url: "{{ $externalURL }}/runbooks/BackupFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: BackupVerifyFailed
        expr: obs_backup_verify_last_status{job="node"} == 0
        for: 1m
        labels:
          severity: warning
        annotations:
          summary: "Проверка бэкапа восстановлением не прошла"
          description: "scripts/backup-verify.sh записал obs_backup_verify_last_status=0: бэкап есть, но восстановить его не получится."
          runbook: "make backup-verify; journalctl -u obs-backup.service -n 200"
          runbook_url: "{{ $externalURL }}/runbooks/BackupVerifyFailed.md"
          dashboard_uid: obs-lab-overview

      # Бэкап делается, а проверка восстановлением за ним не идёт. BackupVerifyFailed
      # ловит «запустилась и упала» (статус 0), но статусная метрика застывает в
      # последнем значении, если скрипт перестал запускаться вовсе: коллектор textfile
      # отдаёт .prom независимо от возраста файла. Сравниваем не возраст, а отставание
      # одной отметки от другой — без time(), поэтому правило покрывается unit-тестом.
      # Берём именно last_run (а не last_success): он растёт при любом исходе, так что
      # с BackupVerifyFailed пересечения нет — это разные режимы отказа.
      - alert: BackupVerifyNotRunning
        expr: |
          obs_backup_last_success_timestamp_seconds{job="node"}
            - obs_backup_verify_last_run_timestamp_seconds{job="node"} > 26 * 3600
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Проверка бэкапа не запускалась больше суток, хотя бэкапы идут"
          description: "Отметка последнего запуска проверки отстаёт от последнего успешного бэкапа больше чем на 26 часов: ExecStartPost у obs-backup.service не отрабатывает, и свежие бэкапы никто не восстанавливал."
          runbook: "systemctl cat obs-backup.service | grep ExecStartPost; make backup-verify"
          runbook_url: "{{ $externalURL }}/runbooks/BackupVerifyNotRunning.md"
          dashboard_uid: obs-lab-overview

      - alert: BackupTooOld
        expr: time() - obs_backup_last_success_timestamp_seconds{job="node"} > 26 * 3600
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Успешному бэкапу больше 26 часов ({{ $value | humanizeDuration }})"
          description: "Таймер obs-backup.timer не отработал или бэкапы падают."
          runbook: "systemctl list-timers obs-backup.timer; make backup"
          runbook_url: "{{ $externalURL }}/runbooks/BackupTooOld.md"
          dashboard_uid: obs-lab-overview

      # RPO на случай потери VM целиком: возраст самого свежего бэкапа, проверенного
      # на хосте (scripts/backup-offsite.sh). Метрика появляется после первого
      # make backup-offsite: пока копий вне VM не было, алерт молчит, а
      # make verify / make doctor предупреждают (opt-in, как и dead man's switch).
      - alert: BackupOffsiteTooOld
        expr: time() - obs_backup_offsite_newest_backup_timestamp_seconds{job="node"} > 50 * 3600
        for: 1h
        labels:
          severity: warning
        annotations:
          summary: "Самой свежей копии бэкапа вне VM больше 50 часов ({{ $value | humanizeDuration }})"
          description: "Расписание make backup-offsite на хосте не работает (хост выключен, ключ SSH просит passphrase) или бэкапы на VM не создаются. При потере VM потеряется больше двух суток данных."
          runbook: "На хосте: make backup-offsite; systemctl --user list-timers obs-backup-offsite.timer (macOS: ~/Library/Logs/obs-lab-backup-offsite.log)"
          runbook_url: "{{ $externalURL }}/runbooks/BackupOffsiteTooOld.md"
          dashboard_uid: obs-lab-overview
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-postgres.yml</code></summary>

```yaml
# =============================================================================
# alerts-postgres.yml — PostgreSQL демо-приложения (postgres_exporter).
# =============================================================================
groups:
  - name: obs-postgres
    interval: 30s
    rules:
      - alert: PostgresExporterDown
        expr: up{job="postgres"} == 0
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "postgres_exporter недоступен"
          description: "Нет метрик PostgreSQL 2 минуты (сам PostgreSQL может работать)."
          runbook: "docker compose logs --tail=100 postgres-exporter"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresExporterDown.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresDown
        expr: pg_up{job="postgres"} == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "PostgreSQL недоступен для экспортера"
          description: "pg_up=0: экспортер не может подключиться к БД demo."
          runbook: "docker compose ps postgres; docker compose logs --tail=100 postgres"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresDown.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresTooManyConnections
        expr: instance:pg_connections_used:ratio > 0.8
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Подключений к PostgreSQL {{ $value | humanizePercentage }} от max_connections"
          description: "Риск отказа в новых подключениях."
          runbook: "make psql -> SELECT state, count(*) FROM pg_stat_activity GROUP BY 1;"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresTooManyConnections.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresLowCacheHitRatio
        expr: |
          datname:pg_cache_hit:ratio_rate5m{datname="demo"} < 0.90
            and on (datname)
          sum by (datname) (
            rate(pg_stat_database_blks_hit{job="postgres", datname="demo"}[5m])
            + rate(pg_stat_database_blks_read{job="postgres", datname="demo"}[5m])
          ) > 50
        for: 15m
        labels:
          severity: warning
        annotations:
          summary: "Cache hit ratio БД demo {{ $value | humanizePercentage }}"
          description: "Много чтений с диска — мал shared_buffers или неэффективные запросы."
          runbook: "Проверьте shared_buffers и тяжёлые запросы (log_min_duration_statement=500ms)"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresLowCacheHitRatio.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresDeadlocksDetected
        expr: increase(pg_stat_database_deadlocks{job="postgres", datname="demo"}[10m]) > 0
        for: 0m
        labels:
          severity: warning
        annotations:
          summary: "Взаимоблокировки в БД demo: {{ $value | printf \"%.0f\" }} за 10 минут"
          description: "PostgreSQL обнаружил deadlock-и."
          runbook: "docker compose logs postgres | grep -i deadlock"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresDeadlocksDetected.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresLongRunningTransaction
        expr: pg_stat_activity_max_tx_duration{job="postgres", datname="demo"} > 300
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "Транзакция в БД demo длится {{ $value | humanizeDuration }}"
          description: "Долгие транзакции держат блокировки и мешают autovacuum."
          runbook: "make psql -> SELECT pid, now()-xact_start, query FROM pg_stat_activity ORDER BY 2 DESC NULLS LAST LIMIT 5;"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresLongRunningTransaction.md"
          dashboard_uid: obs-demo-red

      - alert: PostgresHighRollbackRatio
        expr: |
          sum by (datname) (rate(pg_stat_database_xact_rollback{job="postgres", datname="demo"}[5m]))
            /
          sum by (datname) (
            rate(pg_stat_database_xact_commit{job="postgres", datname="demo"}[5m])
            + rate(pg_stat_database_xact_rollback{job="postgres", datname="demo"}[5m])
          ) > 0.1
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Доля откатов транзакций в БД demo {{ $value | humanizePercentage }}"
          description: "Приложение часто откатывает транзакции (ошибки, конфликты)."
          runbook: "Ищите ошибки БД в логах demo-app: {service=\"demo-app\"} level:=error"
          runbook_url: "{{ $externalURL }}/runbooks/PostgresHighRollbackRatio.md"
          dashboard_uid: obs-logs-explorer
```

</details>

<details>
<summary><code>configs/vmalert/rules/alerts-selfmon.yml</code></summary>

```yaml
# =============================================================================
# alerts-selfmon.yml — self-monitoring самого стека наблюдаемости.
# Ограничение (честно): если упадёт VictoriaMetrics или vmalert, правила не
# вычисляются вовсе — для этого есть Watchdog (heartbeat, см. README) и
# scripts/verify.sh. Падение vmagent ловит независимый job vmagent-watchdog
# (встроенный scraper VictoriaMetrics, configs/victoriametrics/scrape.yml).
# =============================================================================
groups:
  - name: obs-selfmon-targets
    interval: 30s
    rules:
      - alert: VMAgentDown
        expr: up{job="vmagent-watchdog"} == 0
        for: 2m
        labels:
          severity: critical
          service: vmagent
        annotations:
          summary: "vmagent недоступен — сбор метрик остановлен"
          description: "Независимый scraper VictoriaMetrics не может достучаться до vmagent:8429."
          runbook: "docker compose ps vmagent; docker compose logs --tail=100 vmagent"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentDown.md"
          dashboard_uid: obs-lab-overview

      - alert: MonitoringComponentDown
        expr: up{job=~"victoriametrics|vmalert|vmalert-logs|alertmanager|victorialogs|victoriatraces|grafana|alloy"} == 0
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Компонент мониторинга {{ $labels.job }} недоступен"
          description: "{{ $labels.instance }} не отвечает на scrape 2 минуты."
          runbook: "docker compose ps {{ $labels.service }}; docker compose logs --tail=100 {{ $labels.service }}"
          runbook_url: "{{ $externalURL }}/runbooks/MonitoringComponentDown.md"
          dashboard_uid: obs-lab-overview

      - alert: ExporterDown
        expr: up{job=~"cadvisor|blackbox-exporter"} == 0
        for: 3m
        labels:
          severity: warning
        annotations:
          summary: "Экспортер {{ $labels.job }} недоступен"
          description: "Часть метрик (контейнеры или синтетика) не собирается."
          runbook: "docker compose ps; docker compose logs --tail=100 {{ $labels.job }}"
          runbook_url: "{{ $externalURL }}/runbooks/ExporterDown.md"
          dashboard_uid: obs-lab-overview

  - name: obs-selfmon-victoriametrics
    interval: 30s
    rules:
      - alert: VMAgentRemoteWriteBacklog
        expr: sum(vm_persistentqueue_bytes_pending{job="vmagent"}) > 10 * 1024 * 1024
        for: 10m
        labels:
          severity: warning
          service: vmagent
        annotations:
          summary: "vmagent копит данные в дисковом буфере: {{ $value | humanize1024 }}B"
          description: "VictoriaMetrics не успевает принимать или недоступна; данные буферизуются на диск."
          runbook: "docker compose ps victoriametrics; проверьте -remoteWrite.maxDiskUsagePerURL"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentRemoteWriteBacklog.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAgentPersistentQueueDropping
        expr: sum(increase(vm_persistentqueue_bytes_dropped_total{job="vmagent"}[5m])) > 0
        for: 0m
        labels:
          severity: critical
          service: vmagent
        annotations:
          summary: "vmagent теряет данные: дисковый буфер переполнен"
          description: "Превышен VMAGENT_MAX_DISK_USAGE — старые данные отбрасываются."
          runbook: "Восстановите VictoriaMetrics; при необходимости увеличьте VMAGENT_MAX_DISK_USAGE"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentPersistentQueueDropping.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAgentScrapeErrors
        expr: increase(vm_promscrape_scrapes_failed_total{job="vmagent"}[10m]) > 0
        for: 10m
        labels:
          severity: info
          service: vmagent
        annotations:
          summary: "vmagent: ошибки scrape ({{ $value | printf \"%.0f\" }} за 10 минут)"
          description: "Какие-то цели отвечают с ошибками. Найти их: запрос up == 0 в VMUI (https://vm.<домен>/vmui/) или страница vmagent /targets через make tunnel (enable_debug_ports=true)."
          runbook: "Запрос в Grafana Explore: up == 0"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentScrapeErrors.md"
          dashboard_uid: obs-lab-overview

      - alert: VictoriaMetricsDiskLow
        expr: vm_free_disk_space_bytes{job="victoriametrics"} < 2 * 1024 * 1024 * 1024
        for: 5m
        labels:
          severity: warning
          service: victoriametrics
        annotations:
          summary: "VictoriaMetrics: свободно {{ $value | humanize1024 }}B"
          description: "При < 1GB VictoriaMetrics перейдёт в read-only."
          runbook: "df -h; уменьшите VM_RETENTION; очистите старые бэкапы"
          runbook_url: "{{ $externalURL }}/runbooks/VictoriaMetricsDiskLow.md"
          dashboard_uid: obs-lab-overview

      - alert: VictoriaMetricsHighChurn
        expr: |
          sum(rate(vm_new_timeseries_created_total{job="victoriametrics"}[5m]))
            /
          sum(rate(vm_rows_inserted_total{job="victoriametrics"}[5m])) > 0.1
        for: 15m
        labels:
          severity: warning
          service: victoriametrics
        annotations:
          summary: "Высокий churn рядов: {{ $value | humanizePercentage }} новых рядов"
          description: "Вероятно, высокая кардинальность меток (request_id/path в метриках?)."
          runbook: "VMUI -> Cardinality explorer (https://vm.<домен>/vmui/#/cardinality)"
          runbook_url: "{{ $externalURL }}/runbooks/VictoriaMetricsHighChurn.md"
          dashboard_uid: obs-lab-overview

      - alert: VictoriaMetricsRowsIgnored
        expr: sum by (reason) (increase(vm_rows_ignored_total{job="victoriametrics"}[5m])) > 0
        for: 5m
        labels:
          severity: warning
          service: victoriametrics
        annotations:
          summary: "VictoriaMetrics отбрасывает строки: причина {{ $labels.reason }}"
          description: "Часть входящих данных не сохраняется."
          runbook: "docker compose logs victoriametrics | grep -i ignor"
          runbook_url: "{{ $externalURL }}/runbooks/VictoriaMetricsRowsIgnored.md"
          dashboard_uid: obs-lab-overview

      - alert: VMComponentErrorLogs
        expr: sum by (job) (increase(vm_log_messages_total{level="error"}[5m])) > 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.job }}: ошибки в логах ({{ $value | printf \"%.0f\" }} за 5 минут)"
          description: "Компонент VictoriaMetrics-стека пишет ERROR."
          runbook: "Logs Explorer: {service=\"{{ $labels.job }}\"} level:=error"
          runbook_url: "{{ $externalURL }}/runbooks/VMComponentErrorLogs.md"
          dashboard_uid: obs-logs-explorer

  # Защита от взрыва кардинальности (README 2.8): лимиты vmagent срабатывают
  # раньше, чем TSDB раздует память и диск, — эти алерты говорят, что лимит
  # близко или уже отрезает новые ряды. Сценарий проверки: make chaos-cardinality.
  - name: obs-selfmon-cardinality
    interval: 30s
    rules:
      - alert: ScrapeTargetSeriesLimitExceeded
        expr: max by (job, instance, service) (max_over_time(scrape_series_limit_samples_dropped[5m])) > 0
        for: 1m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.job }}: target превысил лимит рядов, новые ряды отбрасываются"
          description: "{{ $labels.instance }} отдаёт больше уникальных рядов, чем разрешает series_limit; за scrape отброшено до {{ $value | printf \"%.0f\" }} сэмплов."
          runbook: "VMUI -> Cardinality explorer (https://vm.<домен>/vmui/#/cardinality) с фильтром по job; топ метрик target — в runbook"
          runbook_url: "{{ $externalURL }}/runbooks/ScrapeTargetSeriesLimitExceeded.md"
          dashboard_uid: obs-lab-overview

      - alert: ScrapeTargetSeriesNearLimit
        expr: |
          max by (job, instance, service) (scrape_series_current / scrape_series_limit) > 0.8
            unless on (job, instance)
          max by (job, instance) (max_over_time(scrape_series_limit_samples_dropped[5m])) > 0
        for: 15m
        labels:
          severity: info
        annotations:
          summary: "{{ $labels.job }}: использовано {{ $value | humanizePercentage }} лимита рядов target"
          description: "{{ $labels.instance }} близок к series_limit: после превышения новые ряды этого target перестанут сохраняться."
          runbook: "Найдите растущую метрику (VMUI -> Cardinality explorer) или поднимите series_limit осознанно"
          runbook_url: "{{ $externalURL }}/runbooks/ScrapeTargetSeriesNearLimit.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAgentSeriesLimitDropping
        expr: |
          (sum(increase(vmagent_hourly_series_limit_rows_dropped_total{job="vmagent"}[5m])) or vector(0))
            +
          (sum(increase(vmagent_daily_series_limit_rows_dropped_total{job="vmagent"}[5m])) or vector(0)) > 0
        for: 0m
        labels:
          severity: warning
          service: vmagent
        annotations:
          summary: "vmagent отбрасывает новые ряды: исчерпан часовой или суточный лимит"
          description: "Достигнут -remoteWrite.maxHourlySeries или -remoteWrite.maxDailySeries: новые ряды любых целей не попадают в VictoriaMetrics."
          runbook: "VMUI -> Cardinality explorer; VMAGENT_MAX_HOURLY_SERIES / VMAGENT_MAX_DAILY_SERIES"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentSeriesLimitDropping.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAgentSeriesLimitNearlyReached
        expr: |
          label_set(max(vmagent_hourly_series_limit_current_series{job="vmagent"} / vmagent_hourly_series_limit_max_series{job="vmagent"}), "window", "1h") > 0.8
            or
          label_set(max(vmagent_daily_series_limit_current_series{job="vmagent"} / vmagent_daily_series_limit_max_series{job="vmagent"}), "window", "24h") > 0.8
        for: 15m
        labels:
          severity: info
          service: vmagent
        annotations:
          summary: "vmagent: занято {{ $value | humanizePercentage }} лимита уникальных рядов (окно {{ $labels.window }})"
          description: "После 100% vmagent начнёт отбрасывать новые ряды всех целей."
          runbook: "Найдите источник роста (VMUI -> Cardinality explorer) или поднимите лимит в terraform.tfvars"
          runbook_url: "{{ $externalURL }}/runbooks/VMAgentSeriesLimitNearlyReached.md"
          dashboard_uid: obs-lab-overview

  # Наблюдаемость, которая измеряет себя (README 2.9, ADR-0010): chaos-сценарии пишут
  # последний замер времени обнаружения в textfile (scripts/lib/detection.sh), а make up —
  # покрытие правил тестами (scripts/alert-coverage.sh). Значения держатся до следующего
  # прогона: регрессия видна, пока её не исправят и не перемерят.
  - name: obs-selfmon-measurement
    interval: 1m
    rules:
      - alert: DetectionLatencyBudgetExceeded
        expr: |
          max by (scenario, alert) (obs_detection_latency_seconds{job="node", stage="notified"})
            > on (scenario, alert)
          max by (scenario, alert) (obs_detection_budget_seconds{job="node"})
        labels:
          severity: warning
          service: observability
        annotations:
          summary: "Сценарий {{ $labels.scenario }}: уведомление {{ $labels.alert }} пришло через {{ $value | humanizeDuration }} — дольше бюджета"
          description: "Последний замер времени обнаружения вышел за бюджет tests/e2e/scenarios.txt. Этап с превышением и его ручка конфигурации — в выводе сценария и в make detection-report."
          runbook: "make detection-report; ./scripts/detection-model.sh --alert {{ $labels.alert }}"
          runbook_url: "{{ $externalURL }}/runbooks/DetectionLatencyBudgetExceeded.md"
          dashboard_uid: obs-lab-overview

      - alert: DetectionScenarioMissed
        expr: max by (scenario, alert) (obs_detection_detected{job="node"}) == 0
        labels:
          severity: warning
          service: observability
        annotations:
          summary: "Сценарий {{ $labels.scenario }}: алерт {{ $labels.alert }} не сработал"
          description: "Chaos-сценарий внёс сбой, но ожидаемый алерт не дошёл до firing за время прогона: этот режим отказа стенд сейчас не видит."
          runbook: "make detection-report; повторите ./scripts/chaos-test.sh {{ $labels.scenario }}; проверьте правило и цель scrape"
          runbook_url: "{{ $externalURL }}/runbooks/DetectionScenarioMissed.md"
          dashboard_uid: obs-lab-overview

      - alert: AlertCoverageBelowThreshold
        expr: |
          max(obs_alert_coverage_ratio{job="node", level="unit"})
            <
          max(obs_alert_coverage_min_ratio{job="node", level="unit"})
        labels:
          severity: info
          service: observability
        annotations:
          summary: "Покрытие правил unit-тестами {{ $value | humanizePercentage }} — ниже порога"
          description: "На стенд выкатили правила, покрытие которых тестами ниже порога tests/alert-coverage.min: такой MR не прошёл бы make lint."
          runbook: "./scripts/alert-coverage.sh; допишите tests/vmalert/*.test.yml"
          runbook_url: "{{ $externalURL }}/runbooks/AlertCoverageBelowThreshold.md"
          dashboard_uid: obs-lab-overview

      # SLO самого мониторинга: доля прогонов chaos-сценариев с уведомлением в бюджете
      # за 30 дней. Событий мало (прогоны вручную), поэтому только SLI и цель — без
      # burn-rate алертов: на редких событиях они шумят. Смотрите make detection-report.
      - record: obs:detection_runs_within_budget:ratio_30d
        expr: |
          sum(increase(obs_detection_runs_within_budget_total{job="node"}[30d]))
            /
          (sum(increase(obs_detection_runs_total{job="node"}[30d])) > 0)

      - record: obs:detection_objective:ratio
        expr: vector(0.9)

  - name: obs-selfmon-alerting
    interval: 30s
    rules:
      - alert: VMAlertRuleEvaluationErrors
        expr: |
          sum by (job, group, alertname) (increase(vmalert_alerting_rules_errors_total{job=~"vmalert|vmalert-logs"}[5m])) > 0
            or
          sum by (job, group, recording) (increase(vmalert_recording_rules_errors_total{job=~"vmalert|vmalert-logs"}[5m])) > 0
        for: 5m
        labels:
          severity: warning
          service: vmalert
        annotations:
          summary: "{{ $labels.job }}: ошибки вычисления правил (группа {{ $labels.group }})"
          description: "Правило не вычисляется — алерт может молчать."
          runbook: "https://vm.<домен>/vmalert/groups (ошибка в колонке Last error; правила по логам — make tunnel, :8881); make lint"
          runbook_url: "{{ $externalURL }}/runbooks/VMAlertRuleEvaluationErrors.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAlertNotifierErrors
        expr: sum by (job, addr) (increase(vmalert_alerts_send_errors_total{job=~"vmalert|vmalert-logs"}[5m])) > 0
        for: 5m
        labels:
          severity: critical
          service: vmalert
        annotations:
          summary: "{{ $labels.job }} не может отправить алерты в Alertmanager ({{ $labels.addr }})"
          description: "Цепочка доставки разорвана на участке vmalert -> Alertmanager."
          runbook: "docker compose ps alertmanager; docker compose logs --tail=100 vmalert"
          runbook_url: "{{ $externalURL }}/runbooks/VMAlertNotifierErrors.md"
          dashboard_uid: obs-lab-overview

      - alert: VMAlertConfigReloadFailed
        expr: vmalert_config_last_reload_successful{job=~"vmalert|vmalert-logs"} != 1
        for: 1m
        labels:
          severity: warning
          service: vmalert
        annotations:
          summary: "{{ $labels.job }}: последняя перезагрузка правил неуспешна"
          description: "Работают старые правила."
          runbook: "make lint; docker compose logs --tail=50 vmalert"
          runbook_url: "{{ $externalURL }}/runbooks/VMAlertConfigReloadFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: AlertmanagerConfigReloadFailed
        expr: alertmanager_config_last_reload_successful{job="alertmanager"} == 0
        for: 1m
        labels:
          severity: warning
          service: alertmanager
        annotations:
          summary: "Alertmanager: последняя перезагрузка конфигурации неуспешна"
          description: "Работает старая конфигурация маршрутизации."
          runbook: "make lint (amtool check-config); docker compose logs --tail=50 alertmanager"
          runbook_url: "{{ $externalURL }}/runbooks/AlertmanagerConfigReloadFailed.md"
          dashboard_uid: obs-lab-overview

      - alert: AlertmanagerNotificationsFailing
        expr: sum by (integration) (rate(alertmanager_notifications_failed_total{job="alertmanager"}[5m])) > 0
        for: 5m
        labels:
          severity: warning
          service: alertmanager
        annotations:
          summary: "Alertmanager: ошибки доставки через {{ $labels.integration }}"
          description: "Уведомления не доставляются (токен/chat_id, сеть, DNS)."
          runbook: "docker compose logs --tail=100 alertmanager | grep -i notify; README Troubleshooting #9"
          runbook_url: "{{ $externalURL }}/runbooks/AlertmanagerNotificationsFailing.md"
          dashboard_uid: obs-lab-overview

  - name: obs-selfmon-logs
    interval: 60s
    rules:
      - alert: VictoriaLogsIngestionStalled
        expr: sum(rate(vl_rows_ingested_total{job="victorialogs"}[10m])) == 0
        for: 10m
        labels:
          severity: warning
          service: victorialogs
        annotations:
          summary: "VictoriaLogs не принимает логи 10+ минут"
          description: "Alloy не отправляет данные или VictoriaLogs отклоняет их."
          runbook: "docker compose logs --tail=100 alloy; docker compose ps docker-socket-proxy"
          runbook_url: "{{ $externalURL }}/runbooks/VictoriaLogsIngestionStalled.md"
          dashboard_uid: obs-logs-explorer

      - alert: AlloyTracesExportFailing
        expr: sum(rate(otelcol_exporter_send_failed_spans_total{job="alloy"}[5m])) > 0
        for: 10m
        labels:
          severity: warning
          service: alloy
        annotations:
          summary: "Alloy не может отправить спаны в VictoriaTraces"
          description: "otelcol.exporter.otlphttp получает ошибки: VictoriaTraces недоступна или отклоняет данные. Трейсы теряются после исчерпания очереди."
          runbook: "docker compose ps victoriatraces; docker compose logs --tail=100 alloy | grep -i otlp"
          runbook_url: "{{ $externalURL }}/runbooks/AlloyTracesExportFailing.md"
          dashboard_uid: obs-lab-overview

      - alert: AlloyTracesRefused
        expr: sum(rate(otelcol_receiver_refused_spans_total{job="alloy"}[5m])) > 0
        for: 10m
        labels:
          severity: warning
          service: alloy
        annotations:
          summary: "Alloy отклоняет входящие спаны (memory_limiter или ошибки приёма)"
          description: "Приложение отправляет спаны быстрее, чем Alloy успевает их обработать в пределах лимита памяти."
          runbook: "Снизьте OTEL_TRACES_SAMPLE_RATIO или TRAFFIC_RPS; увеличьте mem_limit alloy и limit в memory_limiter"
          runbook_url: "{{ $externalURL }}/runbooks/AlloyTracesRefused.md"
          dashboard_uid: obs-lab-overview

      - alert: AlloyLogsDropped
        expr: sum(rate(loki_write_dropped_entries_total{job="alloy"}[5m])) > 0
        for: 5m
        labels:
          severity: warning
          service: alloy
        annotations:
          summary: "Alloy отбрасывает записи логов"
          description: "loki.write не может доставить записи в VictoriaLogs."
          runbook: "docker compose logs --tail=100 alloy | grep -i error"
          runbook_url: "{{ $externalURL }}/runbooks/AlloyLogsDropped.md"
          dashboard_uid: obs-logs-explorer

  # Heartbeat: всегда горит. В Alertmanager маршрутизируется в blackhole, а его
  # наличие в Alertmanager раз в минуту проверяет внешний dead man's switch
  # (scripts/deadman-ping.sh, ADR-0012): пропажа = цепочка правил разорвана.
  - name: obs-selfmon-watchdog
    interval: 60s
    rules:
      - alert: Watchdog
        expr: vector(1)
        labels:
          severity: none
        annotations:
          summary: "Heartbeat цепочки алертинга (должен гореть всегда)"
          description: "Если этот алерт пропал из Alertmanager — vmalert или VictoriaMetrics не работают."
          runbook_url: "{{ $externalURL }}/runbooks/Watchdog.md"

      # Сам dead man's switch сломан: запросы к внешнему сервису не проходят (URL отозван,
      # DNS, исходящий HTTPS). Внешний сервис при этом уже поднял инцидент «нет пингов» —
      # этот алерт объясняет причину со стороны стенда. Только при настроенном deadman_url.
      # Метку service не задаём: метрики textfile несут service="node-exporter" цели, и
      # своя метка с другим значением дала бы в алерте ещё и exported_service.
      - alert: DeadManSwitchPingFailing
        expr: obs_deadman_configured{job="node"} == 1 and obs_deadman_ping_ok{job="node"} == 0
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Внешний dead man's switch не получает пинги с {{ $labels.instance }}"
          description: "scripts/deadman-ping.sh не может достучаться до внешнего heartbeat-сервиса: он поднимет инцидент «нет пингов», хотя стенд, возможно, жив."
          runbook: "journalctl -u obs-deadman -n 20; make deadman-check; curl -sS -o /dev/null -w '%{http_code}' https://hc-ping.com"
          runbook_url: "{{ $externalURL }}/runbooks/DeadManSwitchPingFailing.md"
          dashboard_uid: obs-lab-overview

      # Таймер dead man's switch перестал запускаться (остановлен, замаскирован, скрипт
      # падает до записи метрик, каталог textfile недоступен). Коллектор textfile отдаёт
      # .prom-файл вечно, независимо от его возраста, поэтому obs_deadman_healthy и
      # obs_deadman_ping_ok застывают в последнем хорошем значении и DeadManSwitchPingFailing
      # молчит: статусные метрики протухают незаметно, и это общая черта всех textfile-метрик.
      # Внешний сервис при этом страхует (инцидент по пропаже пингов через grace), но
      # изнутри стенд уверен, что всё хорошо, — и make verify этого тоже не покажет.
      # Проверяем не возраст отметки, а то, что она перестала двигаться: changes() == 0
      # не зависит от абсолютного времени, поэтому правило покрывается unit-тестом
      # (правила на time() в этом проекте как раз и остаются непроверенными).
      # Метку service не задаём — см. комментарий у DeadManSwitchPingFailing выше.
      - alert: DeadManSwitchTimerStalled
        expr: changes(obs_deadman_last_run_timestamp_seconds{job="node"}[10m]) == 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Таймер dead man's switch не запускался больше 10 минут на {{ $labels.instance }}"
          description: "obs-deadman.timer не отработал ни разу за окно: метрики obs_deadman_* застыли, внешнему сервису пинги не уходят. Он поднимет инцидент по пропаже пингов, но изнутри стенд выглядит здоровым."
          runbook: "systemctl list-timers obs-deadman.timer; journalctl -u obs-deadman -n 20; make deadman-check"
          runbook_url: "{{ $externalURL }}/runbooks/DeadManSwitchTimerStalled.md"
          dashboard_uid: obs-lab-overview
```

</details>

<details>
<summary><code>configs/vmalert/rules/recording.yml</code></summary>

```yaml
# =============================================================================
# recording.yml — предвычисленные ряды для тяжёлых панелей и алертов.
# Именование: level:metric:operations (конвенция Prometheus).
# Проверка синтаксиса: make lint (vmalert -dryRun).
# =============================================================================
groups:
  - name: obs-recording-host
    interval: 30s
    rules:
      - record: instance:node_cpu_utilisation:ratio
        expr: 1 - avg by (instance) (rate(node_cpu_seconds_total{job="node", mode="idle"}[5m]))

      - record: instance:node_memory_utilisation:ratio
        expr: 1 - (node_memory_MemAvailable_bytes{job="node"} / node_memory_MemTotal_bytes{job="node"})

      - record: instance:node_filesystem_avail:ratio
        expr: |
          node_filesystem_avail_bytes{job="node", fstype!~"tmpfs|overlay|squashfs|ramfs|nsfs|fuse.*"}
            /
          node_filesystem_size_bytes{job="node", fstype!~"tmpfs|overlay|squashfs|ramfs|nsfs|fuse.*"}

  - name: obs-recording-containers
    interval: 30s
    rules:
      - record: service:container_cpu_usage_cores:rate5m
        expr: sum by (service) (rate(container_cpu_usage_seconds_total{job="cadvisor", service!=""}[5m]))

      - record: service:container_memory_working_set:bytes
        expr: sum by (service) (container_memory_working_set_bytes{job="cadvisor", service!=""})

      - record: service:container_memory_limit:ratio
        expr: |
          sum by (service) (container_memory_working_set_bytes{job="cadvisor", service!=""})
            /
          sum by (service) (container_spec_memory_limit_bytes{job="cadvisor", service!=""} > 0)

  - name: obs-recording-app
    interval: 30s
    rules:
      - record: job:http_requests:rate5m
        expr: sum by (job) (rate(http_requests_total{job="demo-app"}[5m]))

      - record: job_route:http_requests:rate5m
        expr: sum by (job, route, method) (rate(http_requests_total{job="demo-app"}[5m]))

      - record: job:http_requests_5xx:ratio_rate5m
        expr: |
          sum by (job) (rate(http_requests_total{job="demo-app", status=~"5.."}[5m]))
            /
          sum by (job) (rate(http_requests_total{job="demo-app"}[5m]))

      - record: job:http_request_duration_seconds:p50_5m
        expr: histogram_quantile(0.50, sum by (job, le) (rate(http_request_duration_seconds_bucket{job="demo-app"}[5m])))

      - record: job:http_request_duration_seconds:p95_5m
        expr: histogram_quantile(0.95, sum by (job, le) (rate(http_request_duration_seconds_bucket{job="demo-app"}[5m])))

      - record: job:http_request_duration_seconds:p99_5m
        expr: histogram_quantile(0.99, sum by (job, le) (rate(http_request_duration_seconds_bucket{job="demo-app"}[5m])))

  - name: obs-recording-postgres
    interval: 30s
    rules:
      - record: datname:pg_cache_hit:ratio_rate5m
        expr: |
          sum by (datname) (rate(pg_stat_database_blks_hit{job="postgres"}[5m]))
            /
          (
            sum by (datname) (rate(pg_stat_database_blks_hit{job="postgres"}[5m]))
            +
            sum by (datname) (rate(pg_stat_database_blks_read{job="postgres"}[5m]))
          )

      - record: instance:pg_connections_used:ratio
        expr: |
          sum by (instance) (pg_stat_database_numbackends{job="postgres"})
            /
          max by (instance) (pg_settings_max_connections{job="postgres"})

  - name: obs-recording-probes
    interval: 60s
    rules:
      - record: instance:probe_ssl_cert_expiry:days
        expr: (probe_ssl_earliest_cert_expiry - time()) / 86400
```

</details>

<details>
<summary><code>configs/vmalert/rules/slo-demo-app.yml</code></summary>

```yaml
# =============================================================================
# slo-demo-app.yml — SLO демо-приложения: SLI (recording), error budget и
# multi-window multi-burn-rate алерты (Google SRE Workbook, глава "Alerting on SLOs").
#
# Объект SLO — "Items API" (route =~ /api/items.*): пользовательский CRUD.
# Синтетические /api/error, /api/slow, /api/cpu и служебные /health, /metrics
# в SLI не входят — их поведение задаётся генератором трафика намеренно.
#
#   SLO demo-app-availability: 99.5% запросов без 5xx за 30 дней (бюджет 0.5%)
#   SLO demo-app-latency:      99%   запросов быстрее 250 мс за 30 дней (бюджет 1%)
#                              (le="0.25" — граница бакета гистограммы в app/main.py)
#
# Именование: slo:sli_error:ratio_rate<окно>{slo="..."} — доля "плохих" событий.
# Burn rate = доля ошибок / (1 - objective). Burn rate 1 = бюджет тратится ровно
# за 30 дней; 14.4 = 2% бюджета за час; 6 = 5% за 6 часов; 3 = 10% за сутки.
#
#   Алерт                       окна (длинное & короткое)   порог burn rate   severity
#   SLOErrorBudgetBurnPage      1h & 5m  или  6h & 30m       14.4  /  6        critical
#   SLOErrorBudgetBurnTicket    1d & 2h  или  3d & 6h        3     /  1        warning
#
# Короткое окно нужно, чтобы алерт быстро гас после устранения проблемы.
# Тесты правил: tests/vmalert/slo.test.yml (make test).
# =============================================================================
groups:
  # ------------------------------ доступность -------------------------------
  - name: obs-slo-availability-sli
    interval: 30s
    rules:
      - record: slo:sli_error:ratio_rate5m
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[5m])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[5m]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate30m
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[30m])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[30m]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate1h
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[1h])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[1h]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate2h
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[2h])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[2h]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate6h
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[6h])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[6h]))
        labels:
          slo: demo-app-availability

  - name: obs-slo-availability-sli-long
    interval: 5m
    rules:
      - record: slo:sli_error:ratio_rate1d
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[1d])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[1d]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate3d
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[3d])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[3d]))
        labels:
          slo: demo-app-availability
      - record: slo:sli_error:ratio_rate30d
        expr: |
          (sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[30d])) or vector(0))
            /
          sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*"}[30d]))
        labels:
          slo: demo-app-availability

  # ------------------------------ задержка ----------------------------------
  # Доля "медленных" = 1 - (запросы с le="0.25") / (все запросы).
  - name: obs-slo-latency-sli
    interval: 30s
    rules:
      - record: slo:sli_error:ratio_rate5m
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[5m]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[5m]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate30m
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[30m]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[30m]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate1h
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[1h]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[1h]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate2h
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[2h]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[2h]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate6h
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[6h]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[6h]))
          )
        labels:
          slo: demo-app-latency

  - name: obs-slo-latency-sli-long
    interval: 5m
    rules:
      - record: slo:sli_error:ratio_rate1d
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[1d]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[1d]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate3d
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[3d]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[3d]))
          )
        labels:
          slo: demo-app-latency
      - record: slo:sli_error:ratio_rate30d
        expr: |
          1 - (
            sum(rate(http_request_duration_seconds_bucket{job="demo-app", route=~"/api/items.*", le="0.25"}[30d]))
              /
            sum(rate(http_request_duration_seconds_count{job="demo-app", route=~"/api/items.*"}[30d]))
          )
        labels:
          slo: demo-app-latency

  # ------------------------- цели, бюджет, burn rate ------------------------
  - name: obs-slo-budget
    interval: 1m
    rules:
      - record: slo:objective:ratio
        expr: vector(0.995)
        labels:
          slo: demo-app-availability
      - record: slo:objective:ratio
        expr: vector(0.99)
        labels:
          slo: demo-app-latency

      # Остаток бюджета на 30 дней: 1 = не тронут, 0 = исчерпан, < 0 = SLO нарушен.
      # Пока данных меньше 30 дней, окно содержит всё доступное время (молодой стенд
      # после chaos-тестов может показать отрицательный остаток — это честная математика).
      - record: slo:error_budget_remaining:ratio
        expr: |
          1 - (
            slo:sli_error:ratio_rate30d
              / on (slo)
            (1 - slo:objective:ratio)
          )

      - record: slo:burn_rate:ratio_rate1h
        expr: slo:sli_error:ratio_rate1h / on (slo) (1 - slo:objective:ratio)
      - record: slo:burn_rate:ratio_rate6h
        expr: slo:sli_error:ratio_rate6h / on (slo) (1 - slo:objective:ratio)
      - record: slo:burn_rate:ratio_rate3d
        expr: slo:sli_error:ratio_rate3d / on (slo) (1 - slo:objective:ratio)

  # ------------------------------ алерты ------------------------------------
  # Значение алерта — доля "плохих" событий в длинном окне сработавшей пары.
  - name: obs-slo-alerts
    interval: 30s
    rules:
      - alert: SLOErrorBudgetBurnPage
        expr: |
          (
            slo:sli_error:ratio_rate1h > on (slo) (14.4 * (1 - slo:objective:ratio))
              and
            slo:sli_error:ratio_rate5m > on (slo) (14.4 * (1 - slo:objective:ratio))
          )
          or
          (
            slo:sli_error:ratio_rate6h > on (slo) (6 * (1 - slo:objective:ratio))
              and
            slo:sli_error:ratio_rate30m > on (slo) (6 * (1 - slo:objective:ratio))
          )
        for: 2m
        labels:
          severity: critical
          service: demo-app
        annotations:
          summary: "SLO {{ $labels.slo }}: быстрое сжигание error budget"
          description: "Доля плохих событий {{ $value | humanizePercentage }}: при таком темпе бюджет на 30 дней закончится за часы-дни."
          runbook: "Дашборд Demo App SLO; затем Demo App RED и Logs Explorer: {service=\"demo-app\"} detected_level:=error"
          runbook_url: "{{ $externalURL }}/runbooks/SLOErrorBudgetBurnPage.md"
          dashboard_uid: obs-demo-slo

      - alert: SLOErrorBudgetBurnTicket
        expr: |
          (
            slo:sli_error:ratio_rate1d > on (slo) (3 * (1 - slo:objective:ratio))
              and
            slo:sli_error:ratio_rate2h > on (slo) (3 * (1 - slo:objective:ratio))
          )
          or
          (
            slo:sli_error:ratio_rate3d > on (slo) (1 * (1 - slo:objective:ratio))
              and
            slo:sli_error:ratio_rate6h > on (slo) (1 * (1 - slo:objective:ratio))
          )
        for: 15m
        labels:
          severity: warning
          service: demo-app
        annotations:
          summary: "SLO {{ $labels.slo }}: медленное сжигание error budget"
          description: "Доля плохих событий {{ $value | humanizePercentage }} выше допустимой: бюджет будет исчерпан раньше конца 30-дневного окна."
          runbook: "Не срочно: заведите задачу, найдите источник ошибок/задержек на дашборде Demo App SLO"
          runbook_url: "{{ $externalURL }}/runbooks/SLOErrorBudgetBurnTicket.md"
          dashboard_uid: obs-demo-slo
```

</details>

<details>
<summary><code>docker-compose.debug.yml</code></summary>

```yaml
# =============================================================================
# docker-compose.debug.yml — ОПЦИОНАЛЬНЫЙ оверрайд для локальной отладки.
# Публикует внутренние порты ТОЛЬКО на 127.0.0.1 VM (не на 0.0.0.0).
# Доступ с хоста — через SSH-туннель: make tunnel
# Включение: terraform.tfvars -> enable_debug_ports = true; make apply && make up
# PostgreSQL сюда не входит: сеть app internal — используйте `make psql`.
# =============================================================================
services:
  victoriametrics:
    ports:
      - "127.0.0.1:8428:8428"
  vmagent:
    ports:
      - "127.0.0.1:8429:8429"
  vmalert:
    ports:
      - "127.0.0.1:8880:8880"
  vmalert-logs:
    ports:
      - "127.0.0.1:8881:8880"
  alertmanager:
    ports:
      - "127.0.0.1:9093:9093"
  victorialogs:
    ports:
      - "127.0.0.1:9428:9428"
  victoriatraces:
    ports:
      - "127.0.0.1:10428:10428"
  grafana:
    ports:
      - "127.0.0.1:3000:3000"
  alloy:
    ports:
      - "127.0.0.1:12345:12345"
```

</details>

<details>
<summary><code>docker-compose.minio.yml</code></summary>

```yaml
# =============================================================================
# docker-compose.minio.yml — профиль backup-s3: локальное S3-совместимое
# хранилище MinIO для тренировки S3-бэкапов и remote state Terraform.
#
# Подключение: terraform.tfvars -> enable_minio = true; make apply
# (Terraform добавит файл в COMPOSE_FILE и профиль backup-s3 в COMPOSE_PROFILES).
#
# ВАЖНО (2025-2026): MinIO Inc. перестала публиковать Docker-образы Community
# Edition (minio/minio и minio/mc удалены из Docker Hub/Quay). Поэтому сервер
# собирается из исходников закреплённого последнего релиза CE
# (docker/minio/Dockerfile), а в роли S3-клиента используется rclone.
# Первая сборка занимает несколько минут и требует ~2 ГБ RAM (есть swap).
# =============================================================================
x-logging: &default-logging
  driver: json-file
  options:
    max-size: "10m"
    max-file: "3"

services:
  minio:
    build:
      context: ./docker/minio
      args:
        MINIO_RELEASE: RELEASE.2025-10-15T17-29-55Z
    image: ${STACK_PREFIX}-minio:RELEASE.2025-10-15T17-29-55Z
    profiles: ["backup-s3"]
    restart: unless-stopped
    logging: *default-logging
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL
    user: "65534:65534"
    read_only: true
    tmpfs:
      - /tmp
    depends_on:
      init-volumes:
        condition: service_completed_successfully
    command: ["server", "/data", "--address", ":9000", "--console-address", ":9001", "--certs-dir", "/tmp/minio-certs"]
    environment:
      TZ: ${TZ:-UTC}
      HOME: /tmp
      MINIO_ROOT_USER: ${MINIO_ROOT_USER:?MINIO_ROOT_USER не задан}
      MINIO_ROOT_PASSWORD_FILE: minio_root_password
      MINIO_PROMETHEUS_AUTH_TYPE: public
      MINIO_UPDATE: "off"
    secrets:
      - minio_root_password
    volumes:
      - minio_data:/data
    ports:
      # Только loopback VM: доступ с хоста через `make tunnel-minio` (SSH -L).
      - "127.0.0.1:9000:9000"
      - "127.0.0.1:9001:9001"
    networks:
      - monitoring
    healthcheck:
      test: ["CMD", "wget", "-q", "-O", "/dev/null", "http://127.0.0.1:9000/minio/health/live"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 20s
    mem_limit: 512m
    cpus: 0.5

  minio-init:
    image: rclone/rclone:1.69.1
    profiles: ["backup-s3"]
    restart: "no"
    logging: *default-logging
    depends_on:
      minio:
        condition: service_healthy
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        set -eu
        export RCLONE_CONFIG_MINIO_SECRET_ACCESS_KEY="$$(cat /run/secrets/minio_root_password)"
        rclone mkdir "minio:$${MINIO_BUCKET}"
        rclone mkdir "minio:tfstate"
        rclone lsd minio:
        echo "minio-init: buckets ready"
    environment:
      MINIO_BUCKET: ${MINIO_BUCKET:-obs-backups}
      RCLONE_CONFIG_MINIO_TYPE: s3
      RCLONE_CONFIG_MINIO_PROVIDER: Minio
      RCLONE_CONFIG_MINIO_ENDPOINT: http://minio:9000
      RCLONE_CONFIG_MINIO_ACCESS_KEY_ID: ${MINIO_ROOT_USER}
    secrets:
      - minio_root_password
    networks:
      - monitoring

  # Одноразовый S3-клиент для scripts/backup.sh / restore.sh (профиль tools).
  rclone:
    image: rclone/rclone:1.69.1
    profiles: ["tools"]
    restart: "no"
    logging: *default-logging
    entrypoint: ["/bin/sh", "-c"]
    environment:
      MINIO_BUCKET: ${MINIO_BUCKET:-obs-backups}
      RCLONE_CONFIG_MINIO_TYPE: s3
      RCLONE_CONFIG_MINIO_PROVIDER: Minio
      RCLONE_CONFIG_MINIO_ENDPOINT: http://minio:9000
      RCLONE_CONFIG_MINIO_ACCESS_KEY_ID: ${MINIO_ROOT_USER}
    secrets:
      - minio_root_password
    volumes:
      - ${BACKUP_ROOT:-/var/backups/obs-lab}:/backups
    networks:
      - monitoring
```

</details>

<details>
<summary><code>docker-compose.yml</code></summary>

```yaml
# =============================================================================
# docker-compose.yml — основной стек Observability Lab (выполняется на [VM]).
#
# * Сети и тома — external: их создаёт Terraform (terraform/docker_foundation.tf),
#   физические имена: ${STACK_PREFIX}_<имя>.
# * Наружу публикуются ТОЛЬКО 80/443 nginx и только на ${EDGE_BIND_IP}.
#   Порты VictoriaMetrics/VictoriaLogs/экспортеров/PostgreSQL/Alertmanager
#   не публикуются (для отладки — docker-compose.debug.yml, только 127.0.0.1).
# * Секреты — Docker secrets из .generated/secrets (рендерит Terraform).
# * Версии образов закреплены здесь (единый источник, удобно для Renovate);
#   VictoriaMetrics-компоненты обязаны иметь одинаковый тег (проверяет make lint).
# * Профили: offline (Mailpit), tools (одноразовые утилиты для скриптов).
# * Три сигнала: метрики (VictoriaMetrics), логи (VictoriaLogs), трейсы (VictoriaTraces);
#   правила по метрикам — vmalert, по логам — vmalert-logs.
# =============================================================================
name: ${STACK_PREFIX:?STACK_PREFIX не задан - нет .env, выполните make apply}

x-logging: &default-logging
  driver: json-file
  options:
    max-size: "10m"
    max-file: "3"

x-base: &base
  restart: unless-stopped
  logging: *default-logging
  security_opt:
    - no-new-privileges:true

# Ловушка формата: слияние <<: объединяет только словари, а СПИСКИ заменяет целиком.
# Добавить одну привилегию к унаследованному cap_drop/cap_add или одну опцию к
# security_opt нельзя — сервису с cap_add (init-volumes, postgres) приходится брать
# *base и повторять cap_drop рядом. Новый сервис без особых прав — <<: *common.
x-common: &common
  <<: *base
  cap_drop:
    - ALL

services:
  # ---------------------------------------------------------------------------
  # Одноразовая подготовка владельцев томов под non-root UID сервисов.
  # Меняет владельца только у "чужих" файлов, поэтому повторные запуски быстрые.
  # ---------------------------------------------------------------------------
  init-volumes:
    image: alpine:3.22.2
    <<: *base
    restart: "no"
    network_mode: none
    cap_drop:
      - ALL
    cap_add:
      - CHOWN
      - DAC_OVERRIDE
      - FOWNER
    volumes:
      - vm_data:/v/vm_data
      - vl_data:/v/vl_data
      - vmagent_data:/v/vmagent_data
      - alertmanager_data:/v/alertmanager_data
      - grafana_data:/v/grafana_data
      - minio_data:/v/minio_data
      - vt_data:/v/vt_data
      - alloy_data:/v/alloy_data
    command:
      - /bin/sh
      - -c
      - |
        set -eu
        fix() { find "$$1" -xdev \( ! -user "$$2" -o ! -group "$$3" \) -exec chown "$$2:$$3" {} + ; }
        fix /v/vm_data 65534 65534
        fix /v/vl_data 65534 65534
        fix /v/vmagent_data 65534 65534
        fix /v/alertmanager_data 65534 65534
        fix /v/grafana_data 472 0
        fix /v/minio_data 65534 65534
        fix /v/vt_data 65534 65534
        # alloy работает от root без CAP_DAC_OVERRIDE: том должен принадлежать root
        fix /v/alloy_data 0 0
        echo "init-volumes: ownership OK"
    mem_limit: 64m
    cpus: 0.25

  # ---------------------------------------------------------------------------
  # Метрики: VictoriaMetrics (TSDB) + vmagent (сбор) + vmalert (правила)
  # ---------------------------------------------------------------------------
  victoriametrics:
    image: victoriametrics/victoria-metrics:v1.158.0
    <<: *common
    user: "65534:65534"
    read_only: true
    tmpfs:
      - /tmp
    depends_on:
      init-volumes:
        condition: service_completed_successfully
    command:
      - -storageDataPath=/storage
      - -retentionPeriod=${VM_RETENTION:-30d}
      - -httpListenAddr=:8428
      - -memory.allowedPercent=60
      - -storage.minFreeDiskSpaceBytes=1GB
      - -vmalert.proxyURL=http://vmalert:8880
      - -promscrape.config=/etc/victoriametrics/scrape.yml
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - vm_data:/storage
      - ./configs/victoriametrics/scrape.yml:/etc/victoriametrics/scrape.yml:ro
    networks:
      - edge
      - monitoring
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:8428/health"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 20s
    mem_limit: 1g
    cpus: 1.0

  vmagent:
    image: victoriametrics/vmagent:v1.158.0
    <<: *common
    user: "65534:65534"
    read_only: true
    tmpfs:
      - /tmp
    depends_on:
      init-volumes:
        condition: service_completed_successfully
      victoriametrics:
        condition: service_healthy
    command:
      - -promscrape.config=/etc/vmagent/vmagent.yml
      - -promscrape.fileSDCheckInterval=30s
      - -promscrape.dnsSDCheckInterval=15s
      - -remoteWrite.url=http://victoriametrics:8428/api/v1/write
      - -remoteWrite.tmpDataPath=/vmagentdata
      - -remoteWrite.maxDiskUsagePerURL=${VMAGENT_MAX_DISK_USAGE:-1GB}
      # Лимиты кардинальности (README 2.8): уникальные ряды на всю отправку за час/сутки
      # и на один target (series_limit в vmagent.yml перекрывает для отдельного job).
      - -remoteWrite.maxHourlySeries=${VMAGENT_MAX_HOURLY_SERIES:-200000}
      - -remoteWrite.maxDailySeries=${VMAGENT_MAX_DAILY_SERIES:-500000}
      - -promscrape.seriesLimitPerTarget=${VMAGENT_SERIES_LIMIT_PER_TARGET:-20000}
      - -httpListenAddr=:8429
      - -memory.allowedPercent=60
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
      STACK_PREFIX: ${STACK_PREFIX}
      LAB_DOMAIN: ${LAB_DOMAIN:?LAB_DOMAIN не задан}
      ALERT_ENV: ${ALERT_ENV:-lab}
    volumes:
      - vmagent_data:/vmagentdata
      - ./configs/vmagent:/etc/vmagent:ro
    extra_hosts:
      - "host.docker.internal:host-gateway"
    networks:
      - monitoring
      - app
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:8429/health"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 15s
    mem_limit: 256m
    cpus: 0.5

  vmalert:
    image: victoriametrics/vmalert:v1.158.0
    <<: *common
    user: "65534:65534"
    read_only: true
    depends_on:
      victoriametrics:
        condition: service_healthy
      alertmanager:
        condition: service_healthy
    command:
      - -rule=/etc/vmalert/rules/*.yml
      - -datasource.url=http://victoriametrics:8428
      - -remoteWrite.url=http://victoriametrics:8428
      - -remoteRead.url=http://victoriametrics:8428
      - -notifier.url=http://alertmanager:9093
      - -evaluationInterval=30s
      # Явно, а не апстримный дефолт: на этом значении стоит модель времени
      # обнаружения (scripts/detection-model.sh падает, если флага нет).
      - -rule.evalDelay=30s
      # {{ $externalURL }}/runbooks/<Алерт>.md в аннотациях -> nginx grafana.<домен>/runbooks/.
      # Ссылка "Source" в уведомлениях открывает Grafana Explore с выражением правила.
      - -external.url=https://grafana.${LAB_DOMAIN}
      # Длинный аргумент: "\" в конце строки в двойных кавычках склеивает строки без пробела.
      - "-external.alert.source=explore?schemaVersion=1&orgId=1&panes={\"a\":{\"datasource\":\"victoriametrics\",\
          \"queries\":[{\"refId\":\"A\",\"datasource\":{\"type\":\"prometheus\",\"uid\":\"victoriametrics\"},\
          \"expr\":{{.Expr|jsonEscape|queryEscape}}}],\"range\":{\"from\":\"now-1h\",\"to\":\"now\"}}}"
      - -httpListenAddr=:8880
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - ./configs/vmalert/rules:/etc/vmalert/rules:ro
    networks:
      - monitoring
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:8880/health"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 15s
    mem_limit: 128m
    cpus: 0.25

  # Второй vmalert — правила по логам (LogsQL): у vmalert один datasource на экземпляр.
  # Результаты recording-правил и состояние алертов пишутся в VictoriaMetrics.
  vmalert-logs:
    image: victoriametrics/vmalert:v1.158.0
    <<: *common
    user: "65534:65534"
    read_only: true
    depends_on:
      victorialogs:
        condition: service_started
      victoriametrics:
        condition: service_healthy
      alertmanager:
        condition: service_healthy
    command:
      - -rule=/etc/vmalert/rules-logs/*.yml
      - -rule.defaultRuleType=vlogs
      - -rule.evalDelay=15s
      - -datasource.url=http://victorialogs:9428
      - -remoteWrite.url=http://victoriametrics:8428
      - -remoteRead.url=http://victoriametrics:8428
      - -notifier.url=http://alertmanager:9093
      - -evaluationInterval=1m
      - -external.url=https://grafana.${LAB_DOMAIN}
      # Длинный аргумент: "\" в конце строки в двойных кавычках склеивает строки без пробела.
      - "-external.alert.source=explore?schemaVersion=1&orgId=1&panes={\"a\":{\"datasource\":\"victorialogs\",\
          \"queries\":[{\"refId\":\"A\",\"datasource\":{\"type\":\"victoriametrics-logs-datasource\",\
          \"uid\":\"victorialogs\"},\"expr\":{{.Expr|jsonEscape|queryEscape}}}],\"range\":{\"from\":\"now-1h\",\
          \"to\":\"now\"}}}"
      - -httpListenAddr=:8880
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - ./configs/vmalert/rules-logs:/etc/vmalert/rules-logs:ro
    networks:
      - monitoring
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:8880/health"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 15s
    mem_limit: 128m
    cpus: 0.25

  alertmanager:
    image: prom/alertmanager:v0.35.1
    <<: *common
    read_only: true
    depends_on:
      init-volumes:
        condition: service_completed_successfully
    command:
      - --config.file=/etc/alertmanager/${ALERTMANAGER_CONFIG:-alertmanager.yml}
      - --storage.path=/alertmanager
      - --data.retention=120h
      - --web.listen-address=:9093
      - --web.external-url=https://alerts.${LAB_DOMAIN}/
      - --web.route-prefix=/
      - --cluster.listen-address=
      - --log.format=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - alertmanager_data:/alertmanager
      - ./configs/alertmanager:/etc/alertmanager:ro
      # Тихие часы (time_intervals, location: Local) считаются в зоне TZ. Если в
      # образе нет базы зон, Go молча берёт UTC и окно 22:00-08:00 сдвигается.
      # База зон хоста (пакет tzdata, ставит vm-bootstrap.sh); проверка — make verify.
      - /usr/share/zoneinfo:/usr/share/zoneinfo:ro
    secrets:
      - telegram_bot_token
      - telegram_chat_id
    networks:
      - edge
      - monitoring
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:9093/-/healthy"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 10s
    mem_limit: 128m
    cpus: 0.25

  # ---------------------------------------------------------------------------
  # Логи: VictoriaLogs + Grafana Alloy (+ прокси Docker API с минимумом прав)
  # ---------------------------------------------------------------------------
  victorialogs:
    image: victoriametrics/victoria-logs:v1.55.0
    <<: *common
    user: "65534:65534"
    read_only: true
    depends_on:
      init-volumes:
        condition: service_completed_successfully
    command:
      - -storageDataPath=/vlogs
      - -retentionPeriod=${VL_RETENTION:-14d}
      - -retention.maxDiskSpaceUsageBytes=${VL_MAX_DISK_USAGE:-8GiB}
      - -httpListenAddr=:9428
      - -memory.allowedPercent=60
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - vl_data:/vlogs
    networks:
      - edge
      - monitoring
    # Образ distroless (нет shell/wget): с v1.54.0 бинарь умеет сам проверять, что
    # процесс принимает соединения на -httpListenAddr (флаг -healthcheck).
    healthcheck:
      test: ["CMD", "/victoria-logs-prod", "-healthcheck"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 20s
    mem_limit: 1g
    cpus: 1.0

  # ---------------------------------------------------------------------------
  # Трейсы: VictoriaTraces (OTLP/HTTP от Alloy, Jaeger Query API для Grafana)
  # ---------------------------------------------------------------------------
  victoriatraces:
    image: victoriametrics/victoria-traces:v0.13.0
    <<: *common
    user: "65534:65534"
    read_only: true
    depends_on:
      init-volumes:
        condition: service_completed_successfully
    command:
      - -storageDataPath=/vtraces
      - -retentionPeriod=${VT_RETENTION:-7d}
      - -retention.maxDiskSpaceUsageBytes=${VT_MAX_DISK_USAGE:-4GiB}
      - -httpListenAddr=:10428
      - -servicegraph.enableTask=true
      - -memory.allowedPercent=60
      - -loggerFormat=json
    environment:
      TZ: ${TZ:-UTC}
    volumes:
      - vt_data:/vtraces
    networks:
      - monitoring
    # distroless, как и VictoriaLogs: проверка встроенным флагом -healthcheck.
    healthcheck:
      test: ["CMD", "/victoria-traces-prod", "-healthcheck"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 20s
    mem_limit: 512m
    cpus: 0.5

  docker-socket-proxy:
    image: tecnativa/docker-socket-proxy:v0.4.1
    <<: *common
    environment:
      CONTAINERS: "1"
      EVENTS: "1"
      # discovery.docker в Alloy читает /networks для меток; без этого 403 и нет логов контейнеров
      NETWORKS: "1"
      PING: "1"
      VERSION: "1"
      POST: "0"
      LOG_LEVEL: warning
      # Сети стенда без IPv6: иначе haproxy пытается слушать [::]:2375 и может не стартовать.
      DISABLE_IPV6: "1"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
    networks:
      - dockerapi
    mem_limit: 64m
    cpus: 0.25

  alloy:
    image: grafana/alloy:v1.22.0
    <<: *common
    # root без capabilities: нужен для чтения journald (root:systemd-journal 0640).
    user: "0:0"
    read_only: true
    tmpfs:
      - /tmp
    depends_on:
      init-volumes:
        condition: service_completed_successfully
      docker-socket-proxy:
        condition: service_started
      victorialogs:
        condition: service_started
      victoriatraces:
        condition: service_started
    command:
      - run
      - --server.http.listen-addr=0.0.0.0:12345
      - --storage.path=/alloy-data
      - --stability.level=generally-available
      - --disable-reporting
      - /etc/alloy/config.alloy
    environment:
      TZ: ${TZ:-UTC}
      STACK_PREFIX: ${STACK_PREFIX}
    volumes:
      - ./configs/alloy/config.alloy:/etc/alloy/config.alloy:ro
      # не /var/lib/alloy/data: родитель в образе 473:473 0770, root без CAP_DAC_OVERRIDE в него не войдёт
      - alloy_data:/alloy-data
      - /var/log/journal:/var/log/journal:ro
      - /run/log/journal:/run/log/journal:ro
      - /etc/machine-id:/etc/machine-id:ro
    # app — чтобы demo-app отправлял трейсы на alloy:4318 (OTLP/HTTP; 4317 — gRPC).
    networks:
      - monitoring
      - dockerapi
      - app
    healthcheck:
      test: ["CMD", "bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/12345 && printf 'GET /-/ready HTTP/1.0\\r\\n\\r\\n' >&3 && grep -q '200 OK' <&3"]
      interval: 20s
      timeout: 5s
      retries: 5
      start_period: 30s
    mem_limit: 384m
    cpus: 0.5

  # ---------------------------------------------------------------------------
  # Визуализация
  # ---------------------------------------------------------------------------
  grafana:
    image: grafana/grafana:12.4.3
    <<: *common
    user: "472:0"
    read_only: true
    tmpfs:
      - /tmp
      - /var/log/grafana
    depends_on:
      init-volumes:
        condition: service_completed_successfully
      victoriametrics:
        condition: service_healthy
    environment:
      TZ: ${TZ:-UTC}
      GF_SERVER_DOMAIN: grafana.${LAB_DOMAIN}
      GF_SERVER_ROOT_URL: https://grafana.${LAB_DOMAIN}/
      GF_SECURITY_ADMIN_USER: ${GRAFANA_ADMIN_USER:-admin}
      GF_SECURITY_ADMIN_PASSWORD__FILE: /run/secrets/grafana_admin_password
      GF_SECURITY_SECRET_KEY__FILE: /run/secrets/grafana_secret_key
      GF_SECURITY_COOKIE_SECURE: "true"
      GF_SECURITY_COOKIE_SAMESITE: strict
      GF_SECURITY_DISABLE_GRAVATAR: "true"
      GF_USERS_ALLOW_SIGN_UP: "false"
      GF_USERS_AUTO_ASSIGN_ORG_ROLE: Viewer
      GF_AUTH_ANONYMOUS_ENABLED: "false"
      GF_AUTH_LOGIN_MAXIMUM_INACTIVE_LIFETIME_DURATION: 12h
      GF_ANALYTICS_REPORTING_ENABLED: "false"
      GF_ANALYTICS_CHECK_FOR_UPDATES: "false"
      GF_ANALYTICS_CHECK_FOR_PLUGIN_UPDATES: "false"
      GF_NEWS_NEWS_FEED_ENABLED: "false"
      GF_LOG_MODE: console
      GF_LOG_CONSOLE_FORMAT: json
      GF_PLUGINS_PREINSTALL: victoriametrics-logs-datasource@0.34.0
      GF_DASHBOARDS_MIN_REFRESH_INTERVAL: 10s
    secrets:
      - grafana_admin_password
      - grafana_secret_key
    volumes:
      - grafana_data:/var/lib/grafana
      - ./configs/grafana/provisioning:/etc/grafana/provisioning:ro
      - ./configs/grafana/dashboards:/var/lib/grafana-dashboards:ro
    networks:
      - edge
      - monitoring
    healthcheck:
      test: ["CMD-SHELL", "wget -q -O /dev/null http://127.0.0.1:3000/api/health 2>/dev/null || curl -fsS -o /dev/null http://127.0.0.1:3000/api/health"]
      interval: 20s
      timeout: 5s
      retries: 6
      start_period: 40s
    mem_limit: 512m
    cpus: 1.0

  # ---------------------------------------------------------------------------
  # Экспортеры и синтетика
  # ---------------------------------------------------------------------------
  node-exporter:
    image: prom/node-exporter:v1.13.1
    <<: *common
    read_only: true
    network_mode: host
    pid: host
    command:
      - --path.rootfs=/host
      - --web.listen-address=${DOCKER_HOST_GATEWAY_IP:-172.17.0.1}:9100
      - --collector.systemd
      - --collector.systemd.unit-include=(docker|containerd|ssh|chrony|fail2ban|ufw|systemd-journald|obs-backup)\.(service|socket|timer)
      - --collector.processes
      - --collector.textfile.directory=/host/var/lib/node_exporter/textfile_collector
      - --collector.filesystem.mount-points-exclude=^/(dev|proc|run/credentials/.+|sys|var/lib/docker/.+|var/lib/containers/storage/.+)($$|/)
      - --collector.netdev.device-exclude=^(veth.*|br-.*|docker0|lo)$$
    volumes:
      - type: bind
        source: /
        target: /host
        read_only: true
        bind:
          propagation: rslave
      - /run/dbus/system_bus_socket:/var/run/dbus/system_bus_socket:ro
    healthcheck:
      test: ["CMD", "wget", "-q", "-O", "/dev/null", "http://${DOCKER_HOST_GATEWAY_IP:-172.17.0.1}:9100/metrics"]
      interval: 30s
      timeout: 5s
      retries: 3
    mem_limit: 64m
    cpus: 0.25

  cadvisor:
    image: ghcr.io/google/cadvisor:0.55.1
    <<: *base
    # Осознанное исключение: cAdvisor требует privileged для чтения cgroups/devices.
    privileged: true
    read_only: true
    tmpfs:
      - /tmp
    devices:
      - /dev/kmsg
    command:
      - --docker_only=true
      - --housekeeping_interval=15s
      - --max_housekeeping_interval=60s
      - --store_container_labels=false
      - --disable_metrics=advtcp,cpu_topology,cpuset,hugetlb,memory_numa,percpu,perf_event,process,referenced_memory,resctrl,sched,tcp,udp
    volumes:
      - /:/rootfs:ro
      - /var/run:/var/run:ro
      - /sys:/sys:ro
      - /var/lib/docker/:/var/lib/docker:ro
      - /dev/disk/:/dev/disk:ro
    networks:
      - monitoring
    mem_limit: 256m
    cpus: 0.5

  blackbox-exporter:
    image: prom/blackbox-exporter:v0.30.0
    <<: *common
    read_only: true
    command:
      - --config.file=/etc/blackbox/blackbox.yml
      - --web.listen-address=:9115
      - --log.format=json
    volumes:
      - ./configs/blackbox/blackbox.yml:/etc/blackbox/blackbox.yml:ro
      - ./.generated/tls/ca.crt:/etc/blackbox/ca.crt:ro
    sysctls:
      net.ipv4.ping_group_range: "0 2147483647"
    extra_hosts:
      - "host.docker.internal:host-gateway"
    networks:
      - edge
      - monitoring
      - app
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://127.0.0.1:9115/-/healthy"]
      interval: 30s
      timeout: 5s
      retries: 3
    mem_limit: 64m
    cpus: 0.25

  postgres-exporter:
    image: quay.io/prometheuscommunity/postgres-exporter:v0.19.0
    <<: *common
    read_only: true
    depends_on:
      postgres:
        condition: service_healthy
    environment:
      DATA_SOURCE_URI: postgres:5432/demo?sslmode=disable
      DATA_SOURCE_USER: postgres_exporter
      DATA_SOURCE_PASS_FILE: /run/secrets/pg_exporter_password
    command:
      - --web.listen-address=:9187
      - --log.format=json
    secrets:
      - pg_exporter_password
    networks:
      - app
    healthcheck:
      test: ["CMD", "wget", "-q", "-O", "/dev/null", "http://127.0.0.1:9187/metrics"]
      interval: 30s
      timeout: 5s
      retries: 3
    mem_limit: 64m
    cpus: 0.25

  # ---------------------------------------------------------------------------
  # Демо-нагрузка: FastAPI + PostgreSQL + генератор трафика
  # ---------------------------------------------------------------------------
  postgres:
    image: postgres:17.9-alpine
    <<: *base
    cap_drop:
      - ALL
    cap_add:
      - CHOWN
      - DAC_OVERRIDE
      - FOWNER
      - SETGID
      - SETUID
    read_only: true
    tmpfs:
      - /var/run/postgresql
      - /tmp
    environment:
      TZ: ${TZ:-UTC}
      POSTGRES_USER: postgres
      POSTGRES_DB: demo
      POSTGRES_PASSWORD_FILE: /run/secrets/postgres_superuser_password
      POSTGRES_INITDB_ARGS: "--auth-host=scram-sha-256 --data-checksums"
      PGDATA: /var/lib/postgresql/data/pgdata
    command:
      - postgres
      - -c
      - shared_buffers=128MB
      - -c
      - max_connections=100
      - -c
      - log_min_duration_statement=500
      - -c
      - log_lock_waits=on
    secrets:
      - postgres_superuser_password
      - app_db_password
      - pg_exporter_password
    volumes:
      - pg_data:/var/lib/postgresql/data
      - ./app/initdb/10-roles.sh:/docker-entrypoint-initdb.d/10-roles.sh:ro
      - ./app/init.sql:/docker-entrypoint-initdb.d/20-init.sql:ro
    networks:
      - app
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres -d demo -h 127.0.0.1"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 20s
    mem_limit: 512m
    cpus: 1.0

  demo-app:
    build:
      context: ./app
      args:
        APP_VERSION: ${DEMO_APP_VERSION:-1.0.0}
    image: ${STACK_PREFIX}-demo-app:${DEMO_APP_VERSION:-1.0.0}
    <<: *common
    read_only: true
    tmpfs:
      - /tmp
    depends_on:
      postgres:
        condition: service_healthy
    environment:
      TZ: ${TZ:-UTC}
      APP_VERSION: ${DEMO_APP_VERSION:-1.0.0}
      DATABASE_HOST: postgres
      DATABASE_PORT: "5432"
      DATABASE_NAME: demo
      DATABASE_USER: app
      DATABASE_PASSWORD_FILE: /run/secrets/app_db_password
      LOG_LEVEL: INFO
      # OpenTelemetry SDK (стандартные переменные): трейсы -> Alloy -> VictoriaTraces.
      OTEL_SERVICE_NAME: demo-app
      OTEL_EXPORTER_OTLP_ENDPOINT: http://alloy:4318
      OTEL_RESOURCE_ATTRIBUTES: deployment.environment.name=${ALERT_ENV:-lab}
      OTEL_TRACES_SAMPLER: parentbased_traceidratio
      OTEL_TRACES_SAMPLER_ARG: ${OTEL_TRACES_SAMPLE_RATIO:-1.0}
      OTEL_SDK_DISABLED: "false"
    secrets:
      - app_db_password
    networks:
      - edge
      - app
    healthcheck:
      test: ["CMD", "python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/livez', timeout=3).status == 200 else 1)"]
      interval: 15s
      timeout: 5s
      retries: 5
      start_period: 15s
    mem_limit: 256m
    cpus: 1.0

  traffic-gen:
    image: curlimages/curl:8.14.1
    <<: *common
    read_only: true
    depends_on:
      demo-app:
        condition: service_healthy
    entrypoint: ["/bin/sh", "/opt/traffic-gen.sh"]
    environment:
      BASE_URL: http://demo-app:8000
      TRAFFIC_RPS: ${TRAFFIC_RPS:-5}
    volumes:
      - ./scripts/traffic-gen.sh:/opt/traffic-gen.sh:ro
    networks:
      - app
    mem_limit: 64m
    cpus: 0.25

  # ---------------------------------------------------------------------------
  # Edge: nginx (TLS от локального CA, Basic Auth, allowlist, rate limit)
  # ---------------------------------------------------------------------------
  nginx:
    image: nginxinc/nginx-unprivileged:1.30.6-alpine
    <<: *common
    read_only: true
    tmpfs:
      - /tmp
      # uid 101 (nginx в образе unprivileged): иначе tmpfs root:root и envsubst не пишет конфиг
      - /etc/nginx/conf.d:uid=101,gid=101,mode=0755
      - /var/cache/nginx:uid=101,gid=101,mode=0755
    sysctls:
      net.ipv4.ip_unprivileged_port_start: "0"
    environment:
      LAB_DOMAIN: ${LAB_DOMAIN:?LAB_DOMAIN не задан}
      NGINX_RATE_LIMIT_RPS: ${NGINX_RATE_LIMIT_RPS:-20}
      NGINX_ENVSUBST_OUTPUT_DIR: /etc/nginx/conf.d
    ports:
      - "${EDGE_BIND_IP:?EDGE_BIND_IP не задан}:80:80"
      - "${EDGE_BIND_IP:?EDGE_BIND_IP не задан}:443:443"
    volumes:
      - ./configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./configs/nginx/templates:/etc/nginx/templates:ro
      - ./configs/nginx/snippets:/etc/nginx/snippets:ro
      - ./.generated/tls:/etc/nginx/tls:ro
      - ./.generated/nginx:/etc/nginx/lab:ro
      - ./docs/runbooks:/usr/share/nginx/runbooks:ro
    networks:
      edge:
        aliases:
          - grafana.${LAB_DOMAIN}
          - app.${LAB_DOMAIN}
          - alerts.${LAB_DOMAIN}
          - vm.${LAB_DOMAIN}
          - logs.${LAB_DOMAIN}
    healthcheck:
      test: ["CMD", "wget", "-q", "-O", "/dev/null", "http://127.0.0.1:80/nginx-health"]
      interval: 15s
      timeout: 5s
      retries: 5
    mem_limit: 128m
    cpus: 0.5

  # ---------------------------------------------------------------------------
  # Профиль offline: локальный приёмник уведомлений (SMTP + Web UI + API)
  # ---------------------------------------------------------------------------
  mailpit:
    image: axllent/mailpit:v1.30.0
    profiles: ["offline"]
    <<: *common
    read_only: true
    tmpfs:
      - /tmp
      - /data
    environment:
      TZ: ${TZ:-UTC}
      MP_WEBROOT: mailpit
      MP_DATABASE: /data/mailpit.db
      MP_MAX_MESSAGES: "2000"
      MP_SMTP_AUTH_ACCEPT_ANY: "true"
      MP_SMTP_AUTH_ALLOW_INSECURE: "true"
    networks:
      - edge
      - monitoring
    mem_limit: 128m
    cpus: 0.25

  # ---------------------------------------------------------------------------
  # Профиль tools: одноразовые утилиты (docker compose run --rm <service> <аргументы>)
  # Используются scripts/backup.sh, restore.sh, verify.sh, chaos-test.sh.
  # ---------------------------------------------------------------------------
  vmbackup:
    image: victoriametrics/vmbackup:v1.158.0
    profiles: ["tools"]
    user: "65534:65534"
    restart: "no"
    logging: *default-logging
    networks:
      - monitoring
    volumes:
      - vm_data:/storage:ro
      - ${BACKUP_ROOT:-/var/backups/obs-lab}:/backups

  vmrestore:
    image: victoriametrics/vmrestore:v1.158.0
    profiles: ["tools"]
    user: "65534:65534"
    restart: "no"
    logging: *default-logging
    network_mode: none
    volumes:
      - vm_data:/storage
      - ${BACKUP_ROOT:-/var/backups/obs-lab}:/backups:ro

  toolbox:
    image: curlimages/curl:8.14.1
    profiles: ["tools"]
    restart: "no"
    logging: *default-logging
    entrypoint: ["curl"]
    extra_hosts:
      - "host.docker.internal:host-gateway"
    networks:
      - edge
      - monitoring
      - app
    volumes:
      - ./.generated/tls/ca.crt:/etc/obs-lab/ca.crt:ro

  voltool:
    image: alpine:3.22.2
    profiles: ["tools"]
    restart: "no"
    logging: *default-logging
    network_mode: none
    entrypoint: ["/bin/sh", "-c"]
    volumes:
      - grafana_data:/vol/grafana_data
      - alertmanager_data:/vol/alertmanager_data
      - ${BACKUP_ROOT:-/var/backups/obs-lab}:/backups

secrets:
  grafana_admin_password:
    file: ./.generated/secrets/grafana_admin_password
  grafana_secret_key:
    file: ./.generated/secrets/grafana_secret_key
  postgres_superuser_password:
    file: ./.generated/secrets/postgres_superuser_password
  app_db_password:
    file: ./.generated/secrets/app_db_password
  pg_exporter_password:
    file: ./.generated/secrets/pg_exporter_password
  telegram_bot_token:
    file: ./.generated/secrets/telegram_bot_token
  telegram_chat_id:
    file: ./.generated/secrets/telegram_chat_id
  minio_root_password:
    file: ./.generated/secrets/minio_root_password

networks:
  edge:
    name: ${STACK_PREFIX}_edge
    external: true
  monitoring:
    name: ${STACK_PREFIX}_monitoring
    external: true
  app:
    name: ${STACK_PREFIX}_app
    external: true
  dockerapi:
    name: ${STACK_PREFIX}_dockerapi
    external: true

volumes:
  vm_data:
    name: ${STACK_PREFIX}_vm_data
    external: true
  vl_data:
    name: ${STACK_PREFIX}_vl_data
    external: true
  vmagent_data:
    name: ${STACK_PREFIX}_vmagent_data
    external: true
  pg_data:
    name: ${STACK_PREFIX}_pg_data
    external: true
  grafana_data:
    name: ${STACK_PREFIX}_grafana_data
    external: true
  alertmanager_data:
    name: ${STACK_PREFIX}_alertmanager_data
    external: true
  alloy_data:
    name: ${STACK_PREFIX}_alloy_data
    external: true
  minio_data:
    name: ${STACK_PREFIX}_minio_data
    external: true
  vt_data:
    name: ${STACK_PREFIX}_vt_data
    external: true
```

</details>

<details>
<summary><code>docker/minio/Dockerfile</code></summary>

```dockerfile
# syntax=docker/dockerfile:1
# =============================================================================
# docker/minio/Dockerfile — сборка MinIO Community Edition из исходников
# закреплённого релиза (официальные CE-образы больше не публикуются).
# Используется только в профиле backup-s3 (docker-compose.minio.yml).
# Обновление: поменяйте MINIO_RELEASE (тег из github.com/minio/minio/tags)
# в docker-compose.minio.yml и выполните `docker compose build minio`.
# =============================================================================
ARG GO_IMAGE=golang:1.25.0-alpine
ARG RUNTIME_IMAGE=alpine:3.22.2

FROM ${GO_IMAGE} AS build
ARG MINIO_RELEASE=RELEASE.2025-10-15T17-29-55Z
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch "${MINIO_RELEASE}" https://github.com/minio/minio.git .
ENV CGO_ENABLED=0 \
    GOFLAGS=-trimpath
RUN go build -ldflags "-s -w" -o /out/minio . && /out/minio --version

FROM ${RUNTIME_IMAGE}
ARG MINIO_RELEASE=RELEASE.2025-10-15T17-29-55Z
LABEL org.opencontainers.image.title="minio (obs-lab source build)" \
      org.opencontainers.image.version="${MINIO_RELEASE}" \
      org.opencontainers.image.source="https://github.com/minio/minio" \
      org.opencontainers.image.licenses="AGPL-3.0"
RUN apk add --no-cache ca-certificates \
    && install -d -o 65534 -g 65534 /data
COPY --from=build /out/minio /usr/bin/minio
USER 65534:65534
EXPOSE 9000 9001
VOLUME ["/data"]
ENTRYPOINT ["/usr/bin/minio"]
```

</details>

<details>
<summary><code>docs/adr/0001-victoriametrics-stack.md</code></summary>

```markdown
# ADR-0001. Метрики на VictoriaMetrics + vmagent + vmalert

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Стенд работает на одной VM с 6–8 ГБ RAM, но должен вести себя как production: долгий retention,
дисковый буфер при недоступности хранилища, recording/alerting rules, self-monitoring.
Классический Prometheus совмещает сбор, хранение и правила в одном процессе, а долгосрочное
хранение требует Thanos/Mimir — лишние компоненты для одной VM.

## Решение

VictoriaMetrics single-node (TSDB, VMUI, прокси UI vmalert), отдельный **vmagent** (service discovery,
relabeling, дисковый буфер remote write) и отдельный **vmalert** (правила, состояние алертов в TSDB).
Все компоненты одной версии (`make lint` проверяет единый тег). Независимый «сторож» vmagent —
встроенный scraper VictoriaMetrics (`configs/victoriametrics/scrape.yml`).

## Последствия

* (+) Мало RAM/диска на сэмпл, простой single-binary, PromQL-совместимый MetricsQL, Grafana видит VM как Prometheus.
* (+) Сбор, хранение и правила падают независимо — и каждый отказ виден отдельным алертом.
* (−) MetricsQL отличается от PromQL в деталях (`rate` без экстраполяции, обработка первых сэмплов) — тесты правил
  выполняются тем же движком (`vmalert-tool`), а не `promtool`.
* (−) Нет exemplars в связке с трейсами: корреляция метрик и трейсов идёт через дашборды и логи (ADR-0004).

## Альтернативы

* Prometheus + Thanos/Mimir — больше компонентов и памяти; оправдано в многоузловом кластере.
* Prometheus single — нет буфера при сбое хранилища, правила и сбор в одном процессе.
```

</details>

<details>
<summary><code>docs/adr/0002-terraform-foundation-compose-runtime.md</code></summary>

```markdown
# ADR-0002. Terraform — фундамент, Docker Compose — контейнеры

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Нужен IaC «от первой команды», но контейнеры удобнее описывать Compose (healthchecks, профили,
`depends_on`), а Terraform-провайдер Docker для 18+ сервисов многословен и хуже читается.
Данные не должны пропадать при `docker compose down -v`.

## Решение

Terraform (на хосте) владеет **фундаментом**: локальный Root CA и SAN-сертификат, пароли, `.env`,
htpasswd, allowlist, Docker-сети и тома на VM (провайдер `kreuzwerker/docker` по `ssh://`), проверка
готовности VM и передача артефактов (`terraform_data` + provisioners). Docker Compose (на VM) владеет
контейнерами и подключается к сетям/томам как `external: true`.

## Последствия

* (+) У каждого объекта один владелец; `terraform destroy` не трогает контейнеры, `compose down -v` — данные.
* (+) Секреты не попадают в `.env` и репозиторий: Terraform пишет файлы, Compose монтирует их как Docker secrets.
* (−) Terraform state содержит все секреты — его нужно хранить как секрет (`make backup-host-secrets`, remote state с шифрованием).
* (−) После пересоздания VM триггеры provisioners не меняются — нужен явный `make repush`.
* Тесты логики Terraform выполняются без VM: `terraform test` с `mock_provider "docker"` (ADR-0008).

## Альтернативы

* Только Compose + shell — нет декларативного PKI/секретов и плана изменений.
* Только Terraform (`docker_container`) — тяжело читать и поддерживать 18+ сервисов.
* Ansible — уместен для N хостов (раздел 10.3 README), для одной VM избыточен.
```

</details>

<details>
<summary><code>docs/adr/0003-logs-victorialogs-alloy.md</code></summary>

```markdown
# ADR-0003. Логи: VictoriaLogs + Grafana Alloy

* **Статус:** принят (v1.0)
* **Дата:** 2026-12-19

## Контекст

Нужны логи контейнеров и journald (sshd, sudo, docker) с поиском по полям и корреляцией с метриками.
ELK/OpenSearch требуют гигабайты RAM; Loki хранит только метки, а поиск по полям JSON дорог.

## Решение

**VictoriaLogs** (single-node, Loki push API, автоматический разбор JSON в поля, LogsQL) и
**Grafana Alloy** как агент: Docker-логи через read-only `docker-socket-proxy`, journald, нормализация
уровня в метку `detected_level` (`info`/`warn`/`error`/`fatal` — одинаково для Docker и journald).
Корреляция: `request_id` (nginx ↔ приложение), с v1.1 — `trace_id`/`span_id` (логи ↔ трейсы, ADR-0004).

## Последствия

* (+) Поиск по любому полю JSON без схемы, малый расход ресурсов, жёсткий потолок диска (`VL_MAX_DISK_USAGE`).
* (+) Alloy — один агент и для логов, и для трейсов (OTLP), конфиг проверяется `alloy validate`.
* (−) Метки потока (`service`, `unit`, `detected_level`) — кардинальность нужно держать низкой: `request_id` и `trace_id` — поля, а не метки.
* (−) Образ VictoriaLogs distroless: healthcheck только встроенным флагом `-healthcheck`.

## Альтернативы

* Loki — дешёвое хранение, но поиск по полям через парсинг при запросе.
* Elasticsearch/OpenSearch — мощно, но тяжело для VM 8 ГБ.
```

</details>

<details>
<summary><code>docs/adr/0004-traces-victoriatraces.md</code></summary>

```markdown
# ADR-0004. Трейсы: OpenTelemetry → Alloy → VictoriaTraces

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Метрики показывают «что сломалось», логи — «что произошло в процессе», но для ответа «где именно ушло
время в запросе» нужны трейсы. Требования: OpenTelemetry (вендор-нейтральный SDK), без лишних агентов,
малый расход ресурсов, переходы «лог ↔ трейс» в Grafana.

## Решение

* **Инструментирование:** OpenTelemetry Python SDK в demo-app — автоинструментирование FastAPI
  (серверные спаны) и ручные клиентские спаны PostgreSQL с атрибутами семантических соглашений;
  `trace_id`/`span_id` пишутся в каждую JSON-строку лога, `X-Trace-ID` — в ответ. Настройки — стандартные
  `OTEL_*` переменные (endpoint, sampler `parentbased_traceidratio`, атрибуты ресурса).
* **Сбор:** Grafana Alloy принимает OTLP (gRPC 4317 / HTTP 4318, только из сети `app`), защищён
  `memory_limiter`, батчит и отправляет OTLP/HTTP в хранилище.
* **Хранение:** **VictoriaTraces** v0.13 — тот же движок, что VictoriaLogs; Jaeger Query API для Grafana
  (источник типа `jaeger`), service graph (`-servicegraph.enableTask`), healthcheck флагом `-healthcheck`.
* **Корреляция:** derived field `trace_id` в источнике VictoriaLogs (лог → трейс) и `tracesToLogsV2` в
  источнике VictoriaTraces (спан → логи, запрос `trace_id:="${__trace.traceId}"`, Grafana ≥ 12.2).

## Последствия

* (+) Один стек Victoria* для трёх сигналов, одинаковые эксплуатационные приёмы (retention, потолок диска, distroless).
* (+) Приложение не зависит от бэкенда: смена хранилища — правка одного экспортёра в Alloy.
* (−) **Upstream помечает VictoriaTraces как «under active development, not ready for production»**:
  флаги и API могут меняться между версиями `v0.x`. Для стенда приемлемо; перед production — переоценить.
* (−) nginx не создаёт спанов (корень трейса — приложение); связка с edge — через `request_id`.
* (−) Exemplars (переход «точка графика → трейс») не используются.

## Альтернативы

* **Grafana Tempo** — зрелый, TraceQL, metrics-generator (span metrics и service graph в VictoriaMetrics);
  тяжелее в настройке и по памяти. Запасной вариант: заменить экспортёр в Alloy и источник в Grafana.
* **Jaeger v2** (на базе OTel Collector) — зрелый UI, хранение Badger/Elasticsearch; отдельный стек.
* Прямой экспорт из SDK в хранилище без Alloy — меньше звеньев, но нет буфера, батчинга и места для
  tail sampling.
```

</details>

<details>
<summary><code>docs/adr/0005-backup-scope-and-verification.md</code></summary>

```markdown
# ADR-0005. Объём бэкапа и проверка восстановлением

* **Статус:** принят (v1.0), дополнен (v1.1)
* **Дата:** 2026-12-19 / 2026-12-20

## Контекст

Ресурсы VM ограничены, бэкап должен укладываться в минуты и не останавливать стенд. Разные данные
имеют разную ценность: история метрик нужна для трендов и SLO, логи и трейсы — для расследования
недавних событий. «Бэкап есть» не означает «из него можно восстановиться».

## Решение

* **Бэкапим:** VictoriaMetrics (`vmbackup` из снапшота), PostgreSQL (`pg_dump -Fc`), тома Grafana и
  Alertmanager, конфигурацию и CA-сертификат; `SHA256SUMS` и `MANIFEST.txt`; ротация; копия в MinIO.
* **Не бэкапим:** VictoriaLogs и VictoriaTraces — данные эфемерны в пределах retention и при потере VM
  восстанавливаются потоком новых событий.
* **Проверяем восстановлением (v1.1):** после каждого бэкапа `scripts/backup-verify.sh` сверяет SHA256,
  маркер завершения vmbackup, **восстанавливает дамп PostgreSQL во временный контейнер** (`--network none`,
  tmpfs) и проверяет данные, читает архивы. Итог — метрики `obs_backup_verify_*` и алерт `BackupVerifyFailed`.

## Последствия

* (+) Бэкап быстрый и консистентный; «тихо испорченный» бэкап обнаруживается в ту же ночь.
* (−) При потере VM теряются логи и трейсы (осознанно; требования к хранению логов — повод пересмотреть).
* (−) Проверка восстановлением не покрывает vmrestore целиком (нужна свободная копия TSDB) — полный DR-тест на чистой VM остаётся ручным (README 8.4).

## Альтернативы

* restic/borg для всего `/var/lib/docker/volumes` — проще, но без консистентности TSDB и БД.
* Снапшоты VM гипервизором — хорошо дополняют, но ломают время в VM (Troubleshooting 9.1) и не дают точечного восстановления.
```

</details>

<details>
<summary><code>docs/adr/0006-slo-multiwindow-burn-rate.md</code></summary>

```markdown
# ADR-0006. SLO Items API и multi-window multi-burn-rate алерты

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Симптомные алерты (`DemoAppHigh5xxRate`, `DemoAppHighLatencyP95`) срабатывают на кратковременные
всплески и ничего не говорят о том, насколько это важно для пользователей за месяц. Генератор трафика
намеренно вызывает «плохие» синтетические эндпоинты, которые не должны считаться нарушением надёжности.

## Решение

* Два SLO на **Items API** (`route =~ "/api/items.*"`): доступность 99.5% (без 5xx) и задержка 99% (< 250 мс,
  граница бакета гистограммы) на скользящих 30 днях. Синтетика `/api/error|slow|cpu` исключена.
* Recording rules `slo:sli_error:ratio_rate{5m..30d}`, `slo:objective:ratio`, `slo:error_budget_remaining:ratio`,
  `slo:burn_rate:*`; правила написаны вручную, но в стиле Sloth (единые имена, метка `slo`).
* Алерты по SRE Workbook: **page** (critical) — burn rate 14.4 за 1h и 5m **или** 6 за 6h и 30m;
  **ticket** (warning) — 3 за 1d и 2h **или** 1 за 3d и 6h. Короткие окна гасят алерт после устранения.
* Unit-тесты на точные доли (`tests/vmalert/slo.test.yml`), сценарий `make chaos-slo`, дашборд SLO.

## Последствия

* (+) Page только тогда, когда реально горит месячный бюджет; ticket — для медленной деградации.
* (+) Симптомные алерты остаются для диагностики и как ранний сигнал.
* (−) На молодом стенде (< 30 дней истории) остаток бюджета резко реагирует на chaos-тесты — это честная математика, задокументировано.
* (−) Вычисление окон 1d/3d/30d стоит ресурсов — вынесено в группы с интервалом 5 минут.

## Альтернативы

* Sloth/Pyrra — генерация правил из спецификации; добавляет шаг сборки, оставлено как эволюция.
* Один порог на 5m-окне — много ложных срабатываний и «залипание» после инцидента.
```

</details>

<details>
<summary><code>docs/adr/0007-log-based-alerting.md</code></summary>

```markdown
# ADR-0007. Алерты по логам — отдельный vmalert-logs на LogsQL

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Часть событий существует только в логах: перебор SSH, фатальные ошибки компонентов, всплески ошибок
в фоновых задачах. Превращать их в метрики в каждом приложении дорого; Alloy `stage.metrics` даёт
метрики только по уже известным шаблонам и без LogsQL-агрегаций.

## Решение

Второй экземпляр **vmalert** (`vmalert-logs`): `-datasource.url=VictoriaLogs`, `-rule.defaultRuleType=vlogs`,
правила в `configs/vmalert/rules-logs/` (LogsQL со `stats`-пайпом; фильтр времени добавляет сам vmalert).
Состояние алертов и recording-правила («метрики из логов») пишутся в VictoriaMetrics; алерты идут в тот
же Alertmanager. Heartbeat `LogsWatchdog` подтверждает работу цепочки.

## Последствия

* (+) Единый Alertmanager, одинаковые маршруты, тишина и runbooks для алертов по метрикам и по логам.
* (+) Recording-правила дают дешёвые метрики из логов для дашбордов (уровни, статусы edge, SSH).
* (−) Ещё один процесс (128 МБ) и свой UI (через `make tunnel`, порт 8881).
* (−) Правила по логам нельзя прогнать `vmalert-tool` (нужна VictoriaLogs) — только `-dryRun` (синтаксис) и `make chaos-ssh`.

## Альтернативы

* Grafana-managed алерты по VictoriaLogs — правила в БД Grafana, а не в Git.
* Метрики из логов в Alloy (`stage.metrics`) — без группировок LogsQL и без ретроспективы.
```

</details>

<details>
<summary><code>docs/adr/0008-config-testing-without-deploy.md</code></summary>

```markdown
# ADR-0008. Тестирование конфигурации без развёртывания

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Ошибка в правиле алертинга или маршруте Alertmanager проявляется только во время инцидента — в худший
момент. Линтеры проверяют синтаксис, но не поведение: «загорится ли алерт при 10% ошибок», «куда уйдёт
critical». Terraform-логика (COMPOSE_FILE, профили, SAN) ломается незаметно при рефакторинге.

## Решение

Три вида тестов в `make test` и CI-стадии `test`, все без VM и без развёрнутого стека:

* **vmalert-tool unittest** — временная VictoriaMetrics в контейнере, `input_series` → ожидаемые
  алерты с точными метками/аннотациями и значения recording rules (`tests/vmalert/`).
* **amtool config routes test** — ожидаемый получатель для набора меток в обоих режимах (`tests/alertmanager/routes.txt`).
* **terraform test** — только `plan`, провайдер docker подменён `mock_provider`: имена сетей/томов, outputs,
  SAN сертификата, права файлов и отказ на неверных переменных (`expect_failures`).

## Последствия

* (+) Регрессии в правилах, маршрутах и Terraform ловятся в MR до выкатки.
* (+) Тесты — живая документация: по ним видно, как ведёт себя каждое правило.
* (−) Аннотации сравниваются точно: правка текста алерта требует правки теста (осознанная цена).
* (−) Покрытие выборочное (ключевые алерты, SLO, heartbeat); правила по логам — только синтаксис.

## Альтернативы

* `promtool test rules` — другой движок (PromQL), расхождения с MetricsQL дали бы ложные результаты.
* Интеграционные тесты на живом стенде (`make verify`, chaos) — остаются, но медленные и требуют VM.
```

</details>

<details>
<summary><code>docs/adr/0009-runbooks-and-notification-links.md</code></summary>

```markdown
# ADR-0009. Runbook на каждый алерт и ссылки в уведомлениях

* **Статус:** принят (v1.1)
* **Дата:** 2026-12-20

## Контекст

Короткая аннотация `runbook` с парой команд не отвечает на вопросы дежурного: насколько это серьёзно,
что проверить первым, как починить, что связано. Ссылка «Source» вела в UI vmalert, где видно правило,
но не данные.

## Решение

* Файл `docs/runbooks/<Алерт>.md` на **каждый** алерт (единая структура: severity и условие → смысл →
  влияние → диагностика `[VM]`/`[HOST]` → устранение → связанные алерты) и индекс `docs/runbooks/README.md`.
* Аннотация `runbook_url: "{{ $externalURL }}/runbooks/<Алерт>.md"`; `-external.url` обоих vmalert —
  `https://grafana.<домен>`, nginx отдаёт каталог как text/plain под тем же IP allowlist, что Grafana.
* «Source» — Grafana Explore с выражением правила (`-external.alert.source`, MetricsQL или LogsQL).
* Покрытие «алерт ↔ runbook» сверяет `scripts/readme-sync.sh` (таблица в чеклисте README).

## Последствия

* (+) Из уведомления — один клик до инструкции и до данных.
* (+) Runbooks в Git: ревью, история, те же MR, что и правила.
* (−) Markdown в браузере показывается без рендера (стенд без внешних зависимостей); в GitLab — с рендером.
* (−) Runbooks нужно поддерживать вместе с правилами — сверка в `readme-sync.sh` подсвечивает расхождения.

## Альтернативы

* Wiki/Confluence — вне репозитория, расходятся с правилами.
* Grafana-дашборд с текстовыми панелями — неудобно для длинных инструкций и ревью.
```

</details>

<details>
<summary><code>docs/adr/0010-measurable-observability.md</code></summary>

```markdown
# ADR-0010. Наблюдаемость как измерительный прибор: модель и замер времени обнаружения, покрытие правил, линт меток

* **Статус:** принят (v1.3)
* **Дата:** 2026-12-20

## Контекст

Стенд доказывал «умею собрать стек», но фраза «у нас хороший мониторинг» ничем не была подкреплена.
Сценарии `make chaos-*` писали «ждите алерт минут через пять» — это прогноз, не измерение. Внешнее
ревью 1.1.0 показало и обратное: на внутренне непротиворечивом коде чтение работает плохо, годится
только запуск. Добавлять компоненты (Kubernetes, eBPF, ещё экспортёры и дашборды) — значит увеличивать
проект без новой мысли.

## Решение

Стенд производит величины, которые можно опровергнуть, и проверяет их так же, как код:

* **Модель времени обнаружения** (`scripts/detection-model.sh`): верхняя граница задержки для каждого
  алерта, разложенная на слагаемые S (scrape), R (слои recording rules), D (`-rule.evalDelay`), G (такт),
  W (окно), F (`for`), N (`group_wait`) — по одной ручке конфигурации на слагаемое. Генерируется в README.
* **Замер** (`scripts/lib/detection.sh`): chaos-сценарии засекают отметки «сигнал → pending → firing →
  уведомление» по часам VM и сравнивают каждый этап с моделью, итог — с бюджетом `tests/e2e/scenarios.txt`.
  Последний замер — textfile-метрики и алерты `DetectionLatencyBudgetExceeded`, `DetectionScenarioMissed`;
  журнал — `make detection-report`; SLI мониторинга на самого себя — доля прогонов в бюджете за 30 дней.
* **Покрытие правил** (`scripts/alert-coverage.sh`): уровни none / unit / e2e, храповик в CI, «кладбище
  алертов» по данным VictoriaMetrics.
* **Статический бюджет кардинальности** (`scripts/label-lint.sh`): denylist неограниченных меток и
  храповик новых измерений против `ci/label-baseline.txt`.
* **Честность о пределах:** реестр слепых зон `docs/blind-spots.md` и протокол первого запуска
  `docs/first-run.md`.

Метка алерта в метриках — `alert`, а не `alertname`: vmalert перезаписывает `alertname` именем правила.
Burn-rate алертов на SLI мониторинга нет: события (ручные прогоны) редкие, такие алерты шумели бы.

## Последствия

* (+) Каждое изменение ручки (scrape_interval, `for`, `group_wait`, интервал группы) видно как изменение
  числа в диффе README и проверяется `make lint` (`model`).
* (+) Модель сразу нашла дефект: `chaos-cpu` держал нагрузку 7 минут, а `HostHighCpuUsage` при 100 % CPU
  срабатывает через ~12 — алерт не мог успеть. Длительности сценариев теперь выведены из модели.
* (+) Покрытие правил выросло с 16 % до 51 % и не может незаметно откатиться.
* (−) Модель — граница сверху: для оконных правил слагаемое W грубое; реальное время даёт только замер.
* (−) Точность замера ~5 с (опрос API); в режиме Telegram уведомление определяется по общему счётчику
  `alertmanager_notifications_total`, который растёт и от чужих уведомлений.
* (−) Линт меток видит только явные определения (prometheus_client, vmagent, правила, Alloy); метки,
  созданные динамически в коде, ему недоступны — их ловят runtime-лимиты (ADR о кардинальности — README 2.8).

## Альтернативы

* Только runtime-метрики vmalert/Alertmanager (`vmalert_iteration_duration_seconds` и т.п.) — показывают
  задержку компонентов, но не время от сбоя до уведомления и не атрибутируют её ручкам.
* Внешний синтетический мониторинг доставки (регулярный тестовый алерт) — дополняет замер, но меряет только
  конвейер, а не обнаружение конкретных режимов отказа.
* Покрытие только по числу тестов — не различает «правило проверено» и «правило поднято на живом стенде».
```

</details>

<details>
<summary><code>docs/adr/0011-generated-docs-outside-readme.md</code></summary>

```markdown
# ADR-0011. Листинги файлов — в сгенерированном docs/LISTINGS.md, а не в README

* **Статус:** принят (v1.2)
* **Дата:** 2026-12-20

## Контекст

До v1.2 README содержал байт-в-байт листинги всех файлов проекта (больше 800 КБ). `readme-sync.sh`
держал их в синхронизации, но лечил симптом: правка одной строки в compose переписывала ещё и кусок
README, дифф раздувался до сотен строк, ревью становилось невозможным. Файлы и так лежат в репозитории.

## Решение

* Листинги генерируются в отдельный файл `docs/LISTINGS.md` (единый документ для чтения без git или печати).
* README содержит только генерируемые таблицы сверки (файлы, сервисы, алерты и runbooks, тесты, покрытие,
  модель обнаружения, цели, переменные) — по общему механизму маркеров `<!-- BEGIN:ИМЯ -->` / `END`.
* `.gitattributes`: `docs/LISTINGS.md linguist-generated=true -diff` — в ревью свёрнут, `git diff` показывает
  только факт изменения; `*.yml diff=yaml` + `make git-setup` — заголовки ханков по сервису/алерту/job.
* `readme-sync.sh --check` проверяет оба файла (CI, pre-commit, `make lint`).

## Последствия

* (+) README ~180 КБ вместо 870 КБ; дифф кода больше не дублируется в README.
* (+) Ловушки YAML (отступ как смысл, `<<:` заменяет списки) описаны рядом с кодом и в README.
* (−) Требование исходного задания «все файлы — в README» выполняется документом рядом, а не самим README.

## Альтернативы

* Убрать листинги совсем — теряется единый документ для чтения без репозитория.
* Разбить `docker-compose.yml` на файл-на-сервис ради маленьких диффов — при слиянии одни списки
  дописываются, другие заменяются: «длинный файл» меняется на «нелокальные рассуждения».
```

</details>

<details>
<summary><code>docs/adr/0012-external-dead-mans-switch.md</code></summary>

```markdown
# ADR-0012. Внешний dead man's switch — таймер на VM, а не маршрут Watchdog в Alertmanager

* **Статус:** принят (v1.4)
* **Дата:** 2026-12-20

## Контекст

Весь стек — VictoriaMetrics, vmalert, Alertmanager — живёт на одной VM. Реестр слепых зон (v1.3) показал главную
дыру: смерть VM, Docker, VictoriaMetrics, vmalert или Alertmanager не приводит **ни к одному** уведомлению. Heartbeat
`Watchdog` горит всегда, но уходит в `blackhole`: его пропажу некому заметить. То же с `LogsWatchdog` и с отказом
доставки — об ошибке Telegram `AlertmanagerNotificationsFailing` сообщает… в тот же Telegram.

Закрыть это изнутри VM нельзя по определению: нужен наблюдатель снаружи, который поднимает тревогу по **пропаже**
сигнала (dead man's switch). Внешние сервисы этого типа — healthchecks.io, Better Stack Heartbeats и аналоги — ждут
периодический HTTP-запрос и будят по своему каналу, если он не пришёл за период + grace; `/fail` поднимает инцидент
сразу.

Каноничный вариант для Prometheus-экосистемы — маршрут `Watchdog` в `webhook_configs` Alertmanager с коротким
`repeat_interval`. Его рассмотрели первым (так же предлагало ревью 1.3).

## Решение

Systemd-таймер на VM `obs-deadman.timer` раз в минуту запускает `scripts/deadman-ping.sh`. Скрипт спрашивает
API Alertmanager (`wget` внутри его контейнера — порт наружу не опубликован) и решает, жива ли цепочка:

* есть `Watchdog` — vmalert вычисляет правила в VictoriaMetrics и доставляет алерты в Alertmanager;
* есть `LogsWatchdog` — то же для vmalert-logs и VictoriaLogs;
* нет активного (не заглушённого) `AlertmanagerNotificationsFailing` — Alertmanager может доставить уведомление.

Жива — `GET <url>`. Рвётся два такта подряд (`DEADMAN_FAIL_AFTER`: рестарт Alertmanager на `make deploy` не должен
будить) — `POST <url>/fail` с причиной в теле. VM, Docker или таймер мертвы — запросов нет, и сервис будит по
пропаже. URL — секрет (кто его знает, может «пинговать» за стенд): переменная Terraform `deadman_url` (sensitive,
пусто — выключено) → `.generated/secrets/deadman_url`; curl получает его через `-K`, чтобы URL не светился в `ps`.

Собственное здоровье switch видно на стенде: textfile-метрики `obs_deadman_*` и алерт `DeadManSwitchPingFailing`
(URL отозван, нет исходящего HTTPS). Выключенный switch — WARN в `make verify` и `make doctor`, а не тишина.

## Почему не маршрут в Alertmanager

* **Opt-in без шаблонизации.** `alertmanager.yml` — статический файл, проверяемый `amtool` в CI. Webhook с
  `url_file` на пустом секрете ломал бы доставку (`AlertmanagerNotificationsFailing` горел бы у всех, кто switch не
  включил), а условный маршрут требует рендерить конфиг Alertmanager из шаблона — ещё один слой и ещё две комбинации
  с офлайн-режимом.
* **Отказ доставки — тоже сигнал.** Маршрут `Watchdog → webhook` проверяет, что Alertmanager умеет слать webhook, но
  молчит, когда сломан именно Telegram: webhook доходит, а люди уведомлений не получают. Скрипт превращает
  `AlertmanagerNotificationsFailing` в `/fail` — внешний сервис будит своим каналом.
* **Причина в инциденте.** `/fail` несёт текст («нет LogsWatchdog в Alertmanager…», «Alertmanager API не отвечает»);
  пропавший webhook причины не сообщает.

## Последствия

* (+) Закрыты шесть строк реестра слепых зон: VM, Docker, VictoriaMetrics, vmalert, Alertmanager, отказ доставки;
  `vmalert-logs` — сверх уже имевшегося `MonitoringComponentDown`. Всё — «✅ opt-in»: без `deadman_url` они остаются
  слепыми, и реестр это говорит прямо.
* (+) Время обнаружения: смерть VM — period + grace (1 + 5 мин); Alertmanager или Docker — ~2 мин (два такта);
  vmalert или VictoriaMetrics — ~6 мин: Alertmanager держит пропавший `Watchdog` до `endsAt` (≈ 4 интервала группы),
  затем два такта.
* (−) Внешняя зависимость и учётная запись в стороннем сервисе; уведомление о смерти стенда приходит не тем каналом,
  что остальные (это и нужно: канал не должен зависеть от стенда).
* (−) Таймер проверяет Alertmanager, но не отправку им конкретного письма или сообщения: обрыв, который Alertmanager
  не считает ошибкой (сообщение ушло не в тот чат), switch не заметит — это зона `make chaos-alert`.
* (−) Перезагрузка VM даёт пару «down → up»: это честный простой мониторинга.

## Альтернативы

* Маршрут `Watchdog` → webhook (см. выше) — остаётся рабочим вариантом для тех, кто готов держать отдельный
  `alertmanager.yml` с URL; на стенде не выбран из-за opt-in и слепоты к отказу Telegram.
* Второй Alertmanager или Prometheus вне VM, который скрейпит стенд, — честнее (видит и метрики), но это ещё одна
  машина, а стенд — одна VM по условию.
* Проба с хоста (cron на ноутбуке) — хост спит и уезжает; наблюдатель должен быть доступнее наблюдаемого.
```

</details>

<details>
<summary><code>docs/adr/README.md</code></summary>

```markdown
# Architecture Decision Records

Короткие записи «почему так, а не иначе» (формат Майкла Найгарда): контекст → решение →
последствия → рассмотренные альтернативы. ADR не переписывают задним числом: если решение
меняется, добавляют новый ADR со статусом «Заменяет ADR-XXXX», а старому ставят «Заменён».

| ADR | Решение | Статус |
|-----|---------|--------|
| [0001](0001-victoriametrics-stack.md) | Метрики на VictoriaMetrics + vmagent + vmalert вместо Prometheus | Принят (v1.0) |
| [0002](0002-terraform-foundation-compose-runtime.md) | Terraform — фундамент (PKI, секреты, сети, тома), Docker Compose — контейнеры | Принят (v1.0) |
| [0003](0003-logs-victorialogs-alloy.md) | Логи: VictoriaLogs + Grafana Alloy, нормализация уровней, корреляция по request_id | Принят (v1.0) |
| [0004](0004-traces-victoriatraces.md) | Трейсы: OpenTelemetry SDK → Alloy (OTLP) → VictoriaTraces | Принят (v1.1) |
| [0005](0005-backup-scope-and-verification.md) | Что бэкапим, что нет, и проверка бэкапа восстановлением | Принят (v1.0, дополнен v1.1) |
| [0006](0006-slo-multiwindow-burn-rate.md) | SLO Items API и multi-window multi-burn-rate алерты | Принят (v1.1) |
| [0007](0007-log-based-alerting.md) | Алерты по логам — отдельный vmalert-logs на LogsQL | Принят (v1.1) |
| [0008](0008-config-testing-without-deploy.md) | Тестирование конфигурации без развёртывания | Принят (v1.1) |
| [0009](0009-runbooks-and-notification-links.md) | Runbook на каждый алерт и ссылки в уведомлениях | Принят (v1.1) |
| [0010](0010-measurable-observability.md) | Наблюдаемость как измерительный прибор: модель и замер времени обнаружения, покрытие правил, линт меток | Принят (v1.3) |
| [0011](0011-generated-docs-outside-readme.md) | Листинги файлов — в сгенерированном docs/LISTINGS.md, а не в README | Принят (v1.2) |
| [0012](0012-external-dead-mans-switch.md) | Внешний dead man's switch — таймер на VM, а не маршрут Watchdog в Alertmanager | Принят (v1.4) |

Шаблон нового ADR: скопируйте любой файл, увеличьте номер, заполните разделы, добавьте строку в эту таблицу
и выполните `./scripts/readme-sync.sh`.
```

</details>

<details>
<summary><code>docs/blind-spots.md</code></summary>

```markdown
# Реестр слепых зон

Runbooks отвечают на вопрос «что делать, когда алерт сработал». Этот документ отвечает на обратный: **для каждого режима отказа — обнаружит ли его стенд вообще, чем, за сколько и что он при этом провалит.** Список того, что проект доказуемо не видит, — одновременно его дорожная карта.

Обозначения: ✅ обнаруживает; ⚠️ частично (с оговоркой из колонки «Что пропустит»); ❌ не обнаруживает. «За сколько» — граница модели времени обнаружения «без окна» ([README 2.9](../README.md), `make detection-model`); для оконных правил к ней добавляется накопление окна. «Проверено» — чем подтверждено поведение: `unit` — тест vmalert-tool, `e2e` — chaos-сценарий с замером (`tests/e2e/scenarios.txt`), `—` — только чтение кода.

**Сводка (v1.4, считает `readme-sync.sh` по колонке «Видит?»):** <!--n:bs_total-->59<!--/n--> режимов отказа: ✅ <!--n:bs_yes-->43<!--/n-->, ⚠️ <!--n:bs_partial-->10<!--/n-->, ❌ <!--n:bs_no-->6<!--/n-->. Самая опасная зона прежних версий — **цепочка доставки алертов** (смерть VM, vmalert, VictoriaMetrics или Alertmanager не приводила ни к одному уведомлению) — закрыта внешним dead man's switch, но **только если он включён** (`deadman_url`, README 10.2): «✅ opt-in» без него означает ❌.

## 1. Кто сторожит сторожа — цепочка алертинга

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| VM выключена, зависла или недоступна по сети | ✅ opt-in | внешний сервис: пинги `deadman-ping.sh` прекращаются | ≈ 6 мин (period 1 мин + grace 5 мин) | `make deadman-test` (канал) | Только при заданном `deadman_url`; без него — как раньше, никто. Уведомление приходит каналом внешнего сервиса, не Telegram стенда | Включить: README 10.2 |
| VictoriaMetrics недоступна | ✅ opt-in | `Watchdog` пропадает из Alertmanager → `/fail` внешнему сервису с причиной | ≈ 6 мин (`endsAt` ≈ 4 мин + 2 такта таймера) | `make deadman-check` (решение) | Только при заданном `deadman_url`; `make verify` заметит и без него, но только при ручном запуске | Включить: README 10.2 |
| vmagent упал или завис | ✅ | `VMAgentDown` — независимый scrape встроенным scraper-ом VictoriaMetrics (`configs/victoriametrics/scrape.yml`, глобальные 30 с) | 3m40s | unit | — | — |
| vmalert упал | ✅ opt-in | `Watchdog` пропадает → `/fail`; `MonitoringComponentDown{job="vmalert"}` о своей смерти не сообщит | ≈ 6 мин | `make deadman-check` | Только при заданном `deadman_url` | Включить: README 10.2 |
| vmalert-logs упал | ✅ | `MonitoringComponentDown{job="vmalert-logs"}` (вычисляет основной vmalert); при заданном `deadman_url` — ещё и пропажа `LogsWatchdog` → `/fail` | 3m25s | unit (правило) | Алерты по логам молчат до уведомления о падении | — |
| Alertmanager упал | ✅ opt-in | API Alertmanager не отвечает → `/fail` с причиной | ≈ 2 мин (2 такта таймера) | `make deadman-check` | Только при заданном `deadman_url`; `MonitoringComponentDown{job="alertmanager"}` вычисляется, но доставлять его некому | Включить: README 10.2 |
| Telegram API недоступен / бот заблокирован | ✅ opt-in | `AlertmanagerNotificationsFailing` активен → `deadman-ping.sh` шлёт `/fail` внешнему сервису | 6m45s + 2 такта ≈ 9 мин | unit (правило) | Без `deadman_url` об ошибке доставки сообщается… в тот же Telegram; `ExternalEndpointUnreachable` (12m30s) — туда же | Включить: README 10.2 |
| Сломан сам dead man's switch (URL отозван, нет исходящего HTTPS) | ✅ | `DeadManSwitchPingFailing`; на стороне сервиса — инцидент «нет пингов» | 10m + такт | unit | Только при заданном `deadman_url` | — |
| Таймер dead man's switch встал (метрики `obs_deadman_*` протухли) | ✅ | `DeadManSwitchTimerStalled` — отметка последнего запуска перестала расти (`changes(...[10m]) == 0`) | 7m15s | unit | Только если таймер установлен (`make deadman-install`): пока файла метрик нет, рядов нет и правило молчит. Внешний сервис страхует и в этом случае — по пропаже пингов | — |
| Продюсер textfile-метрик перестал запускаться (покрытие правил, замеры обнаружения, проверка бэкапа) | ⚠️ | по бэкапам — `BackupTooOld`, `BackupOffsiteTooOld` (сравнивают возраст отметки, а не статус); по таймеру switch — `DeadManSwitchTimerStalled` | 26 ч / 50 ч | unit (правила) | Коллектор textfile отдаёт `.prom` сколь угодно долго, независимо от возраста файла. Для таймера switch и проверки бэкапа это закрыто, но `obs_alert_coverage_*` застывает в последнем значении (его пишет `make up`, у которого машинного такта нет, поэтому порога по возрасту не задать). Записаны, но не читаются ни одним правилом: `obs_backup_verify_last_success_*`, `obs_backup_offsite_last_success_*`, `obs_backup_last_run_*`, `obs_deadman_last_ping_*` | Правило `changes(...[N]) == 0` на каждого продюсера с машинным тактом; для суточных — пара «статус + возраст отметки», как у бэкапа |
| Маршрут Alertmanager шлёт не туда | ✅ | `make test` (`am-routes`, 16 кейсов) | до выкатки | unit (маршруты) | Только маршруты из `tests/alertmanager/routes.txt` | Кейс на каждый новый маршрут |
| Правило синтаксически верно, но не срабатывает | ⚠️ | unit-тесты, e2e-сценарии, `make alert-graveyard` | до выкатки | unit <!--n:unit_pct-->82<!--/n--> %, critical — все <!--n:critical_alerts-->16<!--/n--> (инвариант `make lint`) | Не проверено ничем, кроме чтения кода, — <!--n:none_alerts-->13<!--/n--> алертов: в основном правила по логам (vmalert-tool не умеет VictoriaLogs) и на `time()`, плюс `HostDiskWillFillIn24h` (6-часовое окно `predict_linear`) и два правила с `humanize1024` в тексте | Сценарии для алертов по логам; тесты на `time()` с подстановкой отметки времени |
| Алерт срабатывает слишком поздно | ⚠️ | замер времени обнаружения, `DetectionLatencyBudgetExceeded` | после прогона | e2e (<!--n:scenarios-->10<!--/n--> сценариев) | Только для алертов со сценарием; остальные — по модели (строгий режим: ни одного молчаливого умолчания) | Сценарий на каждый critical |

## 2. Хост VM

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| Заполнение диска | ✅ | `HostDiskSpaceLow` warning/critical, `HostDiskWillFillIn24h` | 7m45s / 4m25s | unit, e2e `disk` | Заполнение быстрее `for` critical (2m) — алерт придёт уже после отказа | Скорость заполнения (`deriv`) с коротким `for` |
| Кончились inodes | ✅ | `HostInodesLow` | 6m45s | unit | read-only ФС исключены (новые файлы там и так не создаются) | — |
| Корневая ФС перемонтирована read-only | ✅ | `HostRootFilesystemReadOnly` (critical) | 2m25s | unit | Только `/`; прочие точки монтирования — через ошибки приложений | — |
| Нехватка памяти / OOM kill | ✅ | `HostMemoryHigh`, `HostOomKillDetected` | 7m45s / 1m45s | unit | — | — |
| Постоянная загрузка CPU | ✅ | `HostHighCpuUsage` | ~12 мин при 100 % | unit, e2e `cpu` | Всплески короче ~10 минут — по замыслу | — |
| Насыщение диска IO | ⚠️ | `HostDiskIOSaturation` | 16m45s | — | Доля занятого времени, не задержка операций: медленный диск при малой нагрузке не виден | Задержка `node_disk_read_time_seconds_total / reads` |
| Часы уходят / NTP не синхронизирует | ✅ | `HostClockSkew`, `HostClockNotSynchronising` | 11m45s | — | — | — |
| Перезагрузка VM | ✅ | `HostRebooted` (info) | 1m45s | — | Тихие часы: info ночью не придёт | — |
| Упал systemd-юнит (бэкап, docker) | ✅ | `HostSystemdUnitFailed` | 6m45s | unit | — | — |
| Kernel soft lockup / hung task | ❌ | — | — | — | Сообщения ядра есть в журнале, алерта по ним нет | Алерт по логам на `soft lockup`, `hung_task` |
| Docker daemon остановлен | ✅ opt-in | `deadman-ping.sh`: Alertmanager недоступен (`docker compose exec` не работает) → `/fail` | ≈ 2 мин | `make deadman-check` | Только при заданном `deadman_url`; вместе с Docker падает весь стек | Включить: README 10.2 |

## 3. Контейнеры

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| Crash loop | ✅ | `ContainerRestartLoop` | 2m + окно 15m | unit | Один перезапуск в 15 минут — по замыслу не алерт | — |
| OOM kill в контейнере | ✅ | `ContainerOomKilled` | 2m + окно 10m | unit | — | — |
| Контейнер у лимита памяти | ✅ | `ContainerMemoryNearLimit` | 8m (cAdvisor 30 с через recording rule) | unit | Медленная утечка видна только у 90 % лимита — тренда нет | `predict_linear` по рабочему набору |
| Healthcheck падает, процесс жив | ❌ | `make verify` (вручную) | — | — | cAdvisor не отдаёт статус healthcheck Docker | Алерт по логам событий Docker (`health_status: unhealthy`) |
| Троттлинг CPU | ✅ | `ContainerCpuThrottlingHigh` | 17m | — | — | — |

## 4. Приложение (demo-app)

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| Процесс упал | ✅ | `DemoAppDown` | 2m25s | unit, e2e `app-down` | — | — |
| Всплеск 5xx | ✅ | `DemoAppHigh5xxRate`, SLO burn rate | 4m45s + окно | unit, e2e `errors`, `slo` | — | — |
| Рост задержки | ✅ | `DemoAppHighLatencyP95`, SLO задержки | 7m45s + окно | unit, e2e `latency` | — | — |
| Отказ одного редкого маршрута | ⚠️ | SLO (только Items API) | — | — | Доли считаются по всем маршрутам: редкий маршрут «растворяется» | SLI по маршрутам с минимальным трафиком |
| Ответ 200, но неверные данные | ❌ | — | — | — | Проверяются коды и задержки, не содержимое | Синтетика с проверкой тела ответа (`fail_if_body_not_matches_regexp`) |
| Нет соединения с БД | ✅ | `DemoAppDbUnhealthy` | 2m25s | unit | — | — |
| Пропал трафик | ✅ | `DemoAppNoTraffic` (info) | 12m45s | unit | Тихие часы задерживают info | — |
| Медленная утечка памяти | ⚠️ | `ContainerMemoryNearLimit` | у 90 % лимита | unit | Тренда нет — предупреждение поздно | Алерт на рост RSS за сутки |
| Взрыв кардинальности метрик | ✅ | `ScrapeTargetSeriesLimitExceeded` и др. | 2m45s | unit, e2e `cardinality` | Ряды сверх лимита теряются — по замыслу | — |

## 5. PostgreSQL

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| БД недоступна | ✅ | `PostgresDown` | 2m25s | unit | — | — |
| Экспортер недоступен | ✅ | `PostgresExporterDown` | 3m45s | unit | — | — |
| Исчерпание подключений | ✅ | `PostgresTooManyConnections` | 7m45s | unit | — | — |
| Долгая транзакция | ⚠️ | `PostgresLongRunningTransaction` | 3m45s | — | Зависит от `pg_stat_activity_max_tx_duration` — наличие метрики проверяется только запуском (README 13) | `make verify` на первом запуске |
| Deadlock-и | ✅ | `PostgresDeadlocksDetected` | 1m45s + окно | unit | — | — |
| Порча данных / таблиц | ❌ | — | — | — | `backup-verify` восстанавливает дамп, но не проверяет целостность живой БД | `amcheck` по расписанию |
| Раздувание таблиц, остановка autovacuum | ❌ | — | — | — | Метрик bloat/autovacuum в наборе экспортера нет | Кастомные запросы postgres_exporter |

## 6. Edge, TLS, сеть

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| nginx / эндпоинт недоступен | ⚠️ | `EndpointDown` (blackbox) | 3m25s | unit | blackbox работает **на той же VM**: путь от пользователя (хост, сеть до VM, `/etc/hosts`) не проверяется | Проба с хоста или из внешней точки |
| Истекает TLS-сертификат | ✅ | `TlsCertExpiringSoon` | 13m15s | unit | — | — |
| Медленные пробы | ✅ | `ProbeSlow` (info) | 11m45s + окно | — | — | — |
| Нет выхода в интернет | ✅ | `InternetEgressDown` (info) | 11m45s | — | — | — |
| Перебор пароля Basic Auth / Grafana на edge | ✅ | `EdgeBasicAuthBruteForce` (по логам: 401 по `remote_addr`) | 2m45s | e2e `basic-auth` | Распределённый перебор — меньше 20 попыток с адреса за 2 минуты — не виден | — |
| Встроенный DNS Docker | ✅ | `DnsProbeFailed` | 6m45s | — | — | — |

## 7. Логи, трейсы, бэкапы, безопасность

| Режим отказа | Видит? | Чем | За сколько | Проверено | Что пропустит / почему | Как закрыть |
|---|---|---|---|---|---|---|
| Alloy не доставляет логи | ✅ | `AlloyLogsDropped`, `VictoriaLogsIngestionStalled` | 7m15s / 12m15s | — | — | — |
| Трейсы не экспортируются | ✅ | `AlloyTracesExportFailing`, `AlloyTracesRefused` | 12m15s | — | — | — |
| Бэкап не выполнился | ✅ | `BackupFailed`, `BackupTooOld` | 3m15s | unit | — | — |
| Бэкап есть, но не восстанавливается | ⚠️ | `BackupVerifyFailed` (проверка упала), `BackupVerifyNotRunning` (проверка не запускается, хотя бэкапы идут) | 3m15s | unit | Проверяется восстановление дампа PostgreSQL; восстановимость снапшота VictoriaMetrics — только вручную (README 8.4) | Восстановление `vmrestore` в отдельный том по расписанию |
| Бэкапы лежат на том же диске | ✅ opt-in | `make backup-offsite` + расписание на хосте; `BackupOffsiteTooOld` (RPO при потере VM > 50 ч) | 50 ч + `for: 1h` | — | Только после первого `make backup-offsite`; копия на хосте не зашифрована | Шифрование и третья копия вне хоста (README 10.2) |
| Перебор SSH | ✅ | `SSHBruteForceDetected` (по логам) | 2m45s + окно | e2e `ssh` | — | — |
| Успешный вход чужого по SSH, отказы `sudo` | ⚠️ | `SSHLoginFromPublicAddress`, `SudoAuthFailure` (по логам) | 2m45s | — | Вход из частной сети (в том числе чужой) и удачный `sudo` не алертятся — это обычная работа `make`; IPv6 не проверяется | Явный список своих адресов вместо диапазонов |
| Секреты в логах | ❌ | — | — | — | Маскирования и поиска секретов в логах нет | `stage.replace` в Alloy + алерт на шаблоны токенов |

## 8. Пределы самой методики

* **Модель — верхняя граница, не прогноз.** Для оконных правил слагаемое W грубое: реальное время зависит от силы сбоя. Измеряют его только chaos-сценарии.
* **Точность замера — ~5 секунд:** pending/firing — опрос API vmalert; уведомление в режиме Telegram — по росту общего счётчика `alertmanager_notifications_total`, который растёт и от чужих уведомлений.
* **e2e покрывает <!--n:e2e_alerts-->10<!--/n--> алертов из <!--n:alerts-->85<!--/n-->.** Остальные известны по модели и unit-тестам, но не по замеру.
* **Unit-тесты не покрывают правила по логам** — vmalert-tool не умеет VictoriaLogs.
* **Всё перечисленное выведено чтением кода.** Как показало внешнее ревью 1.1.0, на таком коде чтение работает плохо: текст расходится не с собой, а с реальностью. Первый живой запуск — [`docs/first-run.md`](first-run.md) — подтвердит или опровергнет каждую строку этого реестра.

---
_Обновляйте реестр вместе с правилами: закрыли слепую зону — переведите строку в ✅ и укажите, чем это проверено._
```

</details>

<details>
<summary><code>docs/first-run-log-2026-12-29.md</code></summary>

````markdown
# Журнал первого запуска — 2026-12-29

```text
Дата / автор: 2026-12-29 / Claude (агент) на ВМ владельца
Хост (ОС, Docker, Terraform), VM: хост = ВМ (вырожденный случай). Ubuntu 24.04.4 LTS,
  4 vCPU / 7.6 ГБ / 40 ГБ диск; Docker 29.10.2, Compose 5.8.1, Terraform 1.17.3
Версия стенда (git rev): архив observability-lab-1.4.1 (без .git)

Шаг | Результат | Находка | Исправление
----|-----------|---------|------------
0 окружение     | WARN | На ВМ работал k3s: svclb DNAT-ит весь трафик 80/443 в Traefik, nginx стенда его бы не получил | k3s остановлен и выключен (systemctl disable k3s, k3s-killall.sh)
1 make doctor   | —    | не запускался: хост и ВМ совпадают | —
2 make lint     | —    | не запускался | —
4 bootstrap     | PASS | apt-обновление перезапустило systemd-networkd, DHCP на bridged-адаптере (enp0s8) не ответил — ВМ потеряла адрес 192.168.178.121 | адрес закреплён статически в /etc/netplan/60-enp0s8.yaml (оригинал в /root/60-enp0s8.yaml.bak-obslab)
4 bootstrap     | WARN | hardening SSH выключает вход по паролю; у владельца нет ключей | /etc/ssh/sshd_config.d/00-keep-password.conf возвращает пароль (00-* важнее 01-*)
4 make sync     | FAIL | при хост = ВМ цели host-only (sync, init, apply) отказываются, т.к. bootstrap создал /etc/obs-lab/vm-marker | terraform и rsync выполнены напрямую теми же командами, что в Makefile
4 make up       | FAIL | alloy: том смонтирован в /var/lib/alloy/data, родитель в образе 473:473 0770; root без CAP_DAC_OVERRIDE туда не входит → crash-loop | том перенесён в /alloy-data, init-volumes делает chown 0:0 для alloy_data
4 make up       | FAIL | nginx: tmpfs /etc/nginx/conf.d принадлежит root, envsubst под uid 101 не пишет конфиг → nginx не слушает 80/443 | tmpfs с uid=101,gid=101,mode=0755
4 make up       | FAIL | alloy discovery.docker: 403 от docker-socket-proxy на /networks → нет логов контейнеров | NETWORKS: "1" у docker-socket-proxy
5 make verify   | PASS | ИТОГ: 86 PASS, 0 FAIL | —

WARN в verify: deadman_url пуст; datasource alertmanager: Plugin unavailable;
нет отметки offsite-бэкапа (BackupOffsiteTooOld молчит).
```

## Chaos-сценарии: модель против замера

Все сценарии прогнаны по одному разу (канал mailpit, alerting_mode=offline), секунды от инъекции до письма:

```text
сценарий     алерт                            сигнал pending firing письмо бюджет итог
alert-e2e    ChaosE2ETest                          2      57     57     53    120  ok
app-down     DemoAppDown                           4      71    130    128    180  ok
errors       DemoAppHigh5xxRate                    0     114    238    233    360  ok
latency      DemoAppHighLatencyP95                13     114    415    412    540  ok
cardinality  ScrapeTargetSeriesLimitExceeded      10      71    130    127    240  ok
ssh          SSHBruteForceDetected                 0      95     95     94    300  ok
cpu          HostHighCpuUsage                     22     343    642    638    780  ok
slo          SLOErrorBudgetBurnPage                6     135    254    252    900  ok (см. ниже)
disk         HostDiskSpaceLow (88% диска)         14      95    394    390    510  ok
basic-auth   EdgeBasicAuthBruteForce               0     168    168    166    240  ok после исправления
correlation  request_id найден в логах nginx и demo-app                              PASS
```

Находки:

- **EdgeBasicAuthBruteForce горел постоянно с момента запуска.** Пробы blackbox (`https_401`
  на alerts./vm./logs.) дают ~23 ответа 401 за 2 минуты с одного адреса 172.30.10.2 при пороге 20.
  Ложный алерт, к тому же он маскирует настоящий перебор: новый адрес попадает в уже уведомлённую
  группу Alertmanager и ждёт group_interval 5m. Исправление: в правиле и в сигнале
  `tests/e2e/scenarios.txt` исключён `http_user_agent:"Blackbox-Exporter"*`. Первый повтор сразу после
  правки — missed (старый алерт ещё держал группу), чистый повтор — 166 с.
- **slo 252 с при накоплении модели 518 с.** Замер, скорее всего, загрязнён: сценарий errors за ~50 минут
  до этого уже наполнил 1h-окно ошибками. Для честного числа slo нужно гонять отдельно, через час тишины.
- Этап «письмо» на 2–4 с раньше «firing» — артефакт опроса (firing замечается с шагом 4 с, письмо
  берётся по времени создания в Mailpit), на итог не влияет.
- Все 10 сценариев уложились в бюджет; запас от 22% (latency, 412/540) до 72% (slo).
````

</details>

<details>
<summary><code>docs/first-run.md</code></summary>

````markdown
# Первый живой запуск: порядок, приёмка и журнал

Весь код стенда написан и сверен **чтением** — ни одна часть никогда не запускалась. Внешнее ревью 1.1.0 показало, чем это опасно: текст внутренне непротиворечив и расходится не с собой, а с реальностью (блокер `make lint` нашёлся только при реальном запуске shellcheck). Этот документ превращает первый запуск в эксперимент с заранее записанными ожиданиями: каждая строка ниже либо подтверждается, либо даёт находку.

## 1. Порядок

Порядок выбран так, чтобы дешёвые проверки шли первыми, а самый длинный сквозной путь — когда всё остальное уже подтверждено. `make lint` и `make test` идут **до** `make bootstrap` намеренно: они не трогают VM, и любая их ошибка — ошибка конфигурации, а не развёртывания. Если начать с развёртывания, первая же красная строка будет неоднозначной: сломан конфиг, сеть VM или образ — уже не понять.

| # | Шаг `[HOST]` | Что подтверждает | Ожидаемо | Если нет |
|---|--------------|------------------|----------|----------|
| 1 | `make doctor` | инструменты хоста, ключ, SSH до VM | 0 FAIL (до bootstrap — FAIL у SSH и CA ожидаемы) | README 6.1 |
| 2 | `make lint` | <!--n:lint_checks-->21<!--/n--> статическая проверка, в том числе 11, которые никогда не исполнялись: `terraform`, `tflint`, `vmalert`, `alertmanager`, `alloy`, `nginx`, `trivy`, `secrets`, `rules-test`, `am-routes`, `terraform-test`. Нужен интернет: `terraform init -backend=false` тянет провайдеры, каждая проверка — свой образ | все PASS | Ошибку проверки — в журнал (раздел 4), исправление — в отдельный коммит |
| 3 | `make test` | unit-тесты правил (<!--n:expected_alerts-->71<!--/n--> ожидаемых алертов), маршруты Alertmanager, `terraform test` | все PASS | Расхождение значения или аннотации — сначала проверьте модель в тесте, потом правило |
| 4 | `make bootstrap`, `make apply`, `make sync`, `make up` | развёртывание | 44 ресурса Terraform (v1.4: плюс файл `deadman_url`), все контейнеры `healthy` | README 9 |
| 5 | `make verify` | 9 разделов, включая **допущения** (раздел 9/9: нужные правилам метрики существуют) | ~85 PASS, 0 FAIL, 0 WARN | WARN в разделе 9 — правило молча мертво: в журнал и в `docs/blind-spots.md` |
| 6 | `make chaos-alert` | чистая задержка конвейера алертинга: триггер → vmalert → Alertmanager → канал | уведомление ≤ 120 с (бюджет) | Этап с «!» в выводе — ручка, которую смотреть |
| 7 | `make chaos-app-down` | первый сценарий с реальным сбоем — **самая дешёвая проверка всей цепочки целиком**: сбой → scrape → правило → Alertmanager → канал за три минуты, без окон и recording rules | `DemoAppDown` ≤ 180 с | README 7.2 |
| 8 | `make chaos-slo` | самый длинный сквозной путь: инъекция → SLI → burn rate → page → доставка | ≤ 900 с (модель: порог 1h-окна ~518 с + `for: 2m`) | README 7.6 |
| 9 | `make backup`, затем `make backup-verify` и `make backup-offsite` | бэкап, восстановление дампа во временный PostgreSQL и проверенная копия на хосте | `obs_backup_verify_last_status 1`, на VM есть `obs_backup_offsite_newest_backup_timestamp_seconds` | README 8.5, 8.6 |
| 9a | `make deadman-install`, `make deadman-check`, `make deadman-test` (если задан `deadman_url`) | внешний dead man's switch: решение «цепочка жива» и канал внешнего сервиса | `deadman-check` — «цепочка жива»; после `deadman-test` пришло уведомление «down», через минуту — «up» | README 10.2, ADR-0012 |
| 10 | остальные `make chaos-*` | e2e-покрытие и бюджеты | все в бюджете | `make detection-report` |
| 11 | `make coverage`, через 30 дней — `make alert-graveyard` | покрытие правил и мёртвые правила | unit ≥ <!--n:unit_pct-->82<!--/n--> %, critical — все | README 2.9 |

## 2. Что проверить руками

Автоматически это не проверяется, но в 1.1.0–1.4.0 построено на допущениях:

- [ ] **Сервисный граф VictoriaTraces** (`-servicegraph.enableTask=true`): Grafana → Explore → VictoriaTraces → вкладка Service Graph показывает связь `demo-app → postgres`.
- [ ] **Jaeger API как источник данных и `tracesToLogsV2`**: откройте трейс из панели «Последние трейсы» (Demo App — RED) → у спана есть кнопка «Logs for this span», она открывает логи с тем же `trace_id`.
- [ ] **Derived field «лог → трейс»**: Logs Explorer → строка лога demo-app → поле `trace_id` → ссылка «Открыть трейс» открывает трейс.
- [ ] **База часовых поясов в Alertmanager**: `make verify`, раздел 4, строка «зона … найдена»; при `timezone` ≠ UTC проверьте, что info-алерт ночью не пришёл.
- [ ] **`-rule.defaultRuleType=vlogs` против реального LogsQL**: `make verify`, раздел 4 — `vmalert-logs: правил N; ошибки: нет`; затем `make chaos-ssh`.
- [ ] **Формат `docker compose ps --format json`**: `make verify`, раздел 1 перечисляет контейнеры со статусами (а не одну строку ошибки разбора).
- [ ] **API поиска Mailpit** (офлайн-режим): `make verify`, раздел 9 — строка про Mailpit; `make chaos-alert` находит письмо.
- [ ] **Метрики лимитеров vmagent** (`scrape_series_*`, `vmagent_*_series_limit_*`): `make verify`, раздел 9; затем `make chaos-cardinality`.
- [ ] **Пути бинарей для `-healthcheck` в distroless-образах** (`/victoria-logs-prod`, `/victoria-traces-prod`): `docker compose ps` — VictoriaLogs и VictoriaTraces `healthy`, а не `unhealthy` при рабочем UI (Troubleshooting 9.17). Неверный путь не ломает сервис, но держит контейнер «нездоровым» — и `depends_on: service_healthy` ждёт вечно.
- [ ] **`exported_`-метки vmalert**: при конфликте метки правила с меткой ряда (разные значения) исходная сохраняется как `exported_<имя>` — на этом стоят тесты `VMAlertRuleEvaluationErrors` (`exported_alertname`) и `VMAlertConfigReloadFailed` для vmalert-logs (`exported_service`). Если в `make test` упали только они — vmalert-tool ведёт себя не так, как описано: уточните ожидания и строку в README 9.18.
- [ ] **Как быстро Alertmanager забывает `Watchdog`** (dead man's switch): `docker compose stop vmalert`, затем раз в минуту `make deadman-check` — через сколько минут появилась строка «нет Watchdog» (ожидание: ≈ 4 мин, `endsAt` ≈ 4 интервала группы). Затем `docker compose start vmalert`.
- [ ] **Временные метки ALERTS и `evalDelay`**: модель считает, что каждый слой recording rules добавляет свой `evalDelay`. Сравните этап «pending» у `chaos-errors` (правило поверх recording rule) с моделью: если факт стабильно меньше модели на ~30 с, слой записи `evalDelay` не добавляет — уточните R в `scripts/detection-model.sh`.

## 3. Модель против замера

Модель (`make detection-model`) — опровержимое предсказание. Для каждого сценария запишите факт и сравните. Числа модели в таблице пересчитывает `readme-sync.sh` из `scripts/detection-model.sh --check` — они не устаревают вместе с конфигом:

| Сценарий | Алерт | Модель «без окна», с | Накопление окна, с | Бюджет, с | Факт (итого), с | Этап с «!» | Вывод |
|----------|-------|---------------------:|-------------------:|----------:|----------------:|------------|-------|
| alert-e2e | ChaosE2ETest | <!--n:model_alert_e2e-->50<!--/n--> | <!--n:acc_alert_e2e-->0<!--/n--> | <!--n:budget_alert_e2e-->120<!--/n--> | | | |
| app-down | DemoAppDown | <!--n:model_app_down-->145<!--/n--> | <!--n:acc_app_down-->0<!--/n--> | <!--n:budget_app_down-->180<!--/n--> | | | |
| errors | DemoAppHigh5xxRate | <!--n:model_errors-->285<!--/n--> | <!--n:acc_errors-->30<!--/n--> | <!--n:budget_errors-->360<!--/n--> | | | |
| latency | DemoAppHighLatencyP95 | <!--n:model_latency-->465<!--/n--> | <!--n:acc_latency-->15<!--/n--> | <!--n:budget_latency-->540<!--/n--> | | | |
| disk | HostDiskSpaceLow | <!--n:model_disk-->465<!--/n--> | <!--n:acc_disk-->0<!--/n--> | <!--n:budget_disk-->510<!--/n--> | | | |
| cpu | HostHighCpuUsage | <!--n:model_cpu-->465<!--/n--> | <!--n:acc_cpu-->255<!--/n--> | <!--n:budget_cpu-->780<!--/n--> | | | |
| slo | SLOErrorBudgetBurnPage | <!--n:model_slo-->295<!--/n--> | <!--n:acc_slo-->518<!--/n--> | <!--n:budget_slo-->900<!--/n--> | | | |
| ssh | SSHBruteForceDetected | <!--n:model_ssh-->165<!--/n--> | <!--n:acc_ssh-->120<!--/n--> | <!--n:budget_ssh-->300<!--/n--> | | | |
| basic-auth | EdgeBasicAuthBruteForce | <!--n:model_basic_auth-->165<!--/n--> | <!--n:acc_basic_auth-->0<!--/n--> | <!--n:budget_basic_auth-->240<!--/n--> | | | |
| cardinality | ScrapeTargetSeriesLimitExceeded | <!--n:model_cardinality-->210<!--/n--> | <!--n:acc_cardinality-->0<!--/n--> | <!--n:budget_cardinality-->240<!--/n--> | | | |

Если факт систематически меньше модели — модель слишком осторожна (это нормально, она — граница сверху). Если факт **больше** модели на каком-то этапе — модель неверна или на стенде есть неучтённая задержка: это находка.

## 4. Журнал первого запуска

Заполните и закоммитьте как `docs/first-run-log-<дата>.md` — это первая реальная точка отсчёта стенда.

```text
Дата / автор:
Хост (ОС, Docker, Terraform), VM (ОС, vCPU/RAM/диск):
Версия стенда (git rev):

Шаг | Результат (PASS/FAIL/WARN) | Находка | Исправление (коммит)
----|----------------------------|---------|---------------------
1 make doctor   |  |  |
2 make lint     |  |  |
3 make test     |  |  |
4 развёртывание |  |  |
5 make verify   |  |  |
...

Ручные проверки (раздел 2): отмечено N из M; не подтвердилось:
Модель против замера (раздел 3): сценариев в бюджете N из M; расхождения:
Изменения в docs/blind-spots.md:
```

Находки, которые меняют поведение стенда, — в `CHANGELOG.md`; новые слепые зоны — в [`docs/blind-spots.md`](blind-spots.md).
````

</details>

<details>
<summary><code>docs/github-setup.md</code></summary>

````markdown
# Выкладка репозитория на GitHub

Разовая инструкция: что выполнить, что настроить в самом GitHub и какие
плейсхолдеры заменить. Код к выкладке готов — проверки проходят, обвязка на месте.

## 1. Перед первым push: убедиться, что секретов в дереве нет

Главный риск выкладки — опубликовать токен или ключ CA. В `.gitignore` уже закрыты
`.generated/` (CA, TLS, секреты, `.env`), `make.env`, `terraform/terraform.tfvars`,
`terraform/*.tfstate*` и `backups/`. Проверьте это руками, не на доверии:

```bash
# [HOST] что реально попадёт в коммит
git add -A && git status --porcelain | wc -l
git diff --cached --name-only | grep -E '^(\.generated/|\.env$|make\.env$|backups/)|tfstate|terraform\.tfvars' \
  && echo 'СТОП: в индексе секреты' || echo 'секретных путей в индексе нет'

# [HOST] поиск секретов по содержимому (тот же gitleaks, что в CI)
make lint
sh scripts/lint.sh secrets
```

`scripts/lint.sh secrets` на репозитории без истории проверяет рабочее дерево, а
после первого коммита — всю историю. Запускайте его **до** push: удалить секрет из
опубликованной истории гораздо дороже, чем не коммитить его.

Если токен Telegram всё же попал в историю — отзовите его у @BotFather, вычистите
историю (`git filter-repo`) и только потом публикуйте.

## 2. Создать репозиторий и запушить

```bash
# [HOST]
git init -b main                       # если репозиторий ещё не инициализирован
git add -A
git commit -m "Observability Lab v1.4.1"
git tag -a v1.4.1 -m "v1.4.1"

gh repo create observability-lab --public --source=. --remote=origin --push
# или вручную: создать пустой репозиторий в вебе, затем
#   git remote add origin git@github.com:<owner>/observability-lab.git
#   git push -u origin main --follow-tags
```

Репозиторий должен быть создан **пустым**: без README, .gitignore и лицензии —
они уже есть, иначе получите конфликт при первом push.

### Авторство первого коммита

Если репозиторий пришёл уже с историей, первый коммит подписан заглушкой
`ernest@example.invalid` — почту за вас придумывать никто не стал. Замените
на свою **до** push, иначе коммит не свяжется с вашим аккаунтом на GitHub:

```bash
# [HOST]
git config user.name  "Ваше Имя"
git config user.email "you@example.com"      # или <id>+<login>@users.noreply.github.com
git commit --amend --reset-author --no-edit
git tag -f -a v1.4.1 -m "Observability Lab v1.4.1"   # тег указывал на старый коммит
```

## 3. Ссылки на репозиторий (нужно только при форке)

В основном репозитории пути уже проставлены: `Nofez/observability-lab` в бейдже CI
(`README.md`) и в ссылках на advisories и discussions
(`.github/ISSUE_TEMPLATE/config.yml`). Больше нигде путь не зашит.

Если вы форкнули проект под своим аккаунтом — замените и перегенерируйте листинги,
потому что README входит в `docs/LISTINGS.md`:

```bash
# [HOST]
sed -i 's|Nofez/observability-lab|<owner>/<repo>|g' README.md .github/ISSUE_TEMPLATE/config.yml
./scripts/readme-sync.sh
```

## 4. Настройки репозитория

**Actions.** Ничего включать не нужно: workflow запустится на первый же push.
Первый прогон дольше обычного — образы инструментов ещё не в кэше раннера.

**Branch protection** (*Settings → Branches → Add rule*, ветка `main`):

- Require a pull request before merging;
- Require status checks to pass → выберите **`CI`**. Это сводный job; выбирать все
  девятнадцать по отдельности не нужно и неудобно — при добавлении проверки список
  пришлось бы править;
- Require branches to be up to date before merging;
- Do not allow bypassing the above settings — если работаете один, включать
  необязательно, но тогда защита чисто декоративная.

**Renovate.** В репозитории лежит готовый `renovate.json`; установите приложение
Renovate на репозиторий (`github.com/apps/renovate`). Ограничений по менеджерам в
конфиге нет, поэтому версии экшенов в workflow он тоже будет обновлять — Dependabot
здесь не нужен и только задвоил бы PR. Сканеры безопасности и мажорные версии
требуют подтверждения в Dependency Dashboard: так задумано.

**Discussions** — включите, если ссылка из шаблона issue должна работать
(*Settings → Features → Discussions*).

**Security.** *Settings → Security → Private vulnerability reporting* — включите:
на эту вкладку ссылается `SECURITY.md` и шаблон issue.

**Topics** для поиска: `observability`, `victoriametrics`, `prometheus`, `grafana`,
`alertmanager`, `opentelemetry`, `terraform`, `docker-compose`, `sre`, `slo`,
`monitoring`, `infrastructure-as-code`.

**About.** Описание — первая строка README без слова «production-grade», например:
«Стек наблюдаемости как код на одной локальной VM: метрики, логи, трейсы, SLO,
алерты с runbook на каждый, модель времени обнаружения и реестр слепых зон».

## 5. Чего в репозитории намеренно нет

- **Деплоя в CI.** Стенд локальный, у раннера нет доступа к вашей VM; выкатка —
  `make deploy` с хоста. CI проверяет код, а не разворачивает его.
- **GitHub Pages.** Runbooks отдаёт nginx самого стенда
  (`https://grafana.<домен>/runbooks/`), и ссылки в уведомлениях ведут туда.
  Публиковать их отдельно — значит завести второй источник правды.
- **Dependabot.** См. выше: его работу делает Renovate.

## 6. После выкладки

Первый зелёный прогон CI — это первое в истории проекта **исполнение** тех
одиннадцати проверок, которые до сих пор были только написаны и вычитаны:
`terraform`, `tflint`, `vmalert`, `alertmanager`, `alloy`, `nginx`, `trivy`,
`secrets`, `rules-test`, `am-routes`, `terraform-test`. Протокол первого живого
запуска — [`first-run.md`](first-run.md); CI закрывает его шаги 2 и 3, всё
остальное по-прежнему требует настоящей VM.

Если упадёт — это нормально и ожидаемо: до сих пор их никто не запускал. Вывод
job'а стоит занести в журнал `first-run.md`, а исправление сделать отдельным
коммитом.
````

</details>

<details>
<summary><code>docs/runbooks/AlertCoverageBelowThreshold.md</code></summary>

````markdown
# AlertCoverageBelowThreshold

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | `obs_alert_coverage_ratio{level="unit"} < obs_alert_coverage_min_ratio` (textfile, пишет `make up`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На стенд выкатили правила, у которых доля покрытых unit-тестами алертов ниже порога-храповика `tests/alert-coverage.min`. В CI такой MR не прошёл бы `make lint` (проверка `coverage`) — значит, правила попали на VM в обход проверок.

## Влияние

- Новые или изменённые правила не проверены: неизвестно, сработают ли они при сбое.

## Диагностика

1. Какие алерты не покрыты:

```bash
# [VM]
./scripts/alert-coverage.sh
make coverage
```

2. Кто и как выкатил: аннотации Deployments на дашбордах, `git log -- configs/vmalert/`.

## Устранение

- Допишите тесты в `tests/vmalert/*.test.yml` (`make test`), затем `make sync && make up`.
- Порог не опускайте ради зелёного CI: храповик существует, чтобы покрытие не откатывалось незаметно.

## Связанные алерты

- [DetectionScenarioMissed](DetectionScenarioMissed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/AlertmanagerConfigReloadFailed.md</code></summary>

````markdown
# AlertmanagerConfigReloadFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `alertmanager_config_last_reload_successful == 0` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alertmanager не принял новую конфигурацию и работает со старой маршрутизацией.

## Влияние

- Изменения маршрутов, получателей или тихих часов не применены.

## Диагностика

1. Ошибка:

```bash
# [VM]
docker compose logs --tail=50 alertmanager | grep -i error
```

## Устранение

- `make lint` (amtool check-config) и `make test` (тесты маршрутов) → исправить → `make sync && make reload`.

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/AlertmanagerNotificationsFailing.md</code></summary>

````markdown
# AlertmanagerNotificationsFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `rate(alertmanager_notifications_failed_total[5m]) > 0` 5 минут (метка `integration`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alertmanager не может доставить уведомления через интеграцию (telegram или email).

## Влияние

- Люди не узнают об инцидентах; видно только в UI Alertmanager.

## Диагностика

1. Причина в логах:

```bash
# [VM]
docker compose logs --tail=100 alertmanager | grep -i notify
```

2. Telegram: неверный `telegram_bot_token`/`telegram_chat_id`, бот не добавлен в группу, нет выхода в интернет ([ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)).

3. Email (офлайн): не запущен Mailpit — `COMPOSE_PROFILES` должен содержать `offline`.

## Устранение

- Исправьте токен/chat_id в terraform.tfvars (или `TF_VAR_*`) → `make apply && make reload`.
- Проверьте доставку: `make chaos-alert` (FIRING и RESOLVED).

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [VMAlertNotifierErrors](VMAlertNotifierErrors.md)
- [ChaosE2ETest](ChaosE2ETest.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/AlloyLogsDropped.md</code></summary>

````markdown
# AlloyLogsDropped

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(loki_write_dropped_entries_total[5m]) > 0` 5 минут |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Alloy исчерпал повторы отправки (`max_backoff_retries`) и выбрасывает записи логов.

## Влияние

- Потеря логов за период проблемы.

## Диагностика

1. Почему VictoriaLogs отклоняет/недоступна:

```bash
# [VM]
docker compose ps victorialogs
docker compose logs --tail=50 alloy | grep -i -E 'drop|error'
```

## Устранение

- Восстановите VictoriaLogs; при регулярных потерях — проверьте место на диске и `vl_max_disk_usage`.

## Связанные алерты

- [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/AlloyTracesExportFailing.md</code></summary>

````markdown
# AlloyTracesExportFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(otelcol_exporter_send_failed_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Alloy не может отправить спаны в VictoriaTraces (`otelcol.exporter.otlphttp`): VictoriaTraces недоступна, перегружена или отклоняет данные.

## Влияние

- Трейсы теряются после исчерпания очереди экспортера; в Grafana нет свежих трейсов, кнопка «Открыть трейс» в логах ведёт в пустоту.

## Диагностика

1. VictoriaTraces и ошибки экспортера:

```bash
# [VM]
docker compose ps victoriatraces
docker compose logs --tail=100 alloy | grep -i -E 'otlp|export'
docker compose run --rm --no-deps -T toolbox -fsS http://victoriatraces:10428/health
```

## Устранение

- Поднимите VictoriaTraces; проверьте место (`vt_max_disk_usage`) и `mem_limit`.
- Временно уменьшите поток спанов: `otel_traces_sample_ratio = 0.1` → `make apply && make up`.

## Связанные алерты

- [AlloyTracesRefused](AlloyTracesRefused.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/AlloyTracesRefused.md</code></summary>

````markdown
# AlloyTracesRefused

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(otelcol_receiver_refused_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Приёмник OTLP в Alloy отклоняет спаны — чаще всего срабатывает `otelcol.processor.memory_limiter` (защита от OOM).

## Влияние

- Приложение теряет часть трейсов (SDK повторяет отправку ограниченно).

## Диагностика

1. Lab Overview → память контейнера alloy относительно лимита.

2. Логи:

```bash
# [VM]
docker compose logs --tail=100 alloy | grep -i -E 'memory|refus'
```

## Устранение

- Снизьте поток: `otel_traces_sample_ratio` или `traffic_rps`.
- Или поднимите `mem_limit` alloy и `limit` в memory_limiter (`configs/alloy/config.alloy`).

## Связанные алерты

- [AlloyTracesExportFailing](AlloyTracesExportFailing.md)
- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/BackupFailed.md</code></summary>

````markdown
# BackupFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_last_status == 0` (textfile collector) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Последний запуск `scripts/backup.sh` завершился ошибкой. Статус пишет сам скрипт в `/var/lib/node_exporter/textfile_collector/obs_backup.prom`.

## Влияние

- Нет свежей точки восстановления: при потере VM потеряются данные с момента последнего успешного бэкапа.

## Диагностика

1. Лог последнего запуска:

```bash
# [VM]
journalctl -u obs-backup.service -n 200 --no-pager
cat /var/lib/node_exporter/textfile_collector/obs_backup.prom
```

2. Повторить вручную и увидеть шаг с ошибкой:

```bash
# [VM]
make backup
```

## Устранение

- Нет места — [HostDiskSpaceLow](HostDiskSpaceLow.md).
- Ошибка vmbackup/pg_dump — проверьте, что сервисы `victoriametrics` и `postgres` healthy (`make status`).
- Не освободилась блокировка — дождитесь завершения параллельного запуска (`/tmp/obs-backup.lock`).

## Связанные алерты

- [BackupTooOld](BackupTooOld.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/BackupOffsiteTooOld.md</code></summary>

````markdown
# BackupOffsiteTooOld

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `time() - obs_backup_offsite_newest_backup_timestamp_seconds > 50 * 3600` 1 час (отметку ставит `scripts/backup-offsite.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Самому свежему бэкапу, проверенному на хосте, больше 50 часов. Это RPO на случай потери VM целиком: бэкапы на диске VM и в её MinIO погибнут вместе с ней. Метрика появляется после первого `make backup-offsite`; до этого алерт молчит, а `make verify` и `make doctor` предупреждают.

## Влияние

- При потере диска VM потеряется больше двух суток данных: метрики, база demo, Grafana, silences.

## Диагностика

1. На хосте — расписание и последний запуск:

```bash
# [HOST]
systemctl --user list-timers obs-backup-offsite.timer --no-pager
journalctl --user -u obs-backup-offsite -n 30 --no-pager
# macOS: tail -n 30 ~/Library/Logs/obs-lab-backup-offsite.log
```

2. Запуск вручную — видно, на каком из четырёх шагов падает:

```bash
# [HOST]
make backup-offsite
```

3. На VM — создаются ли сами бэкапы:

```bash
# [VM]
systemctl list-timers obs-backup.timer --no-pager
ls -1d /var/backups/obs-lab/20*Z | tail -n 3
```

## Устранение

- Расписания нет — `make backup-offsite-schedule` (systemd --user, launchd или строка для cron).
- Хост был выключен — Persistent=true (systemd) и launchd догонят пропуск при включении; или `make backup-offsite` вручную.
- SSH просит passphrase (в расписании BatchMode) — ключ без passphrase или ssh-agent/Keychain.
- SHA256 на хосте не сходится — отметка намеренно не ставится: удалите битую копию в `backups/vm/` и повторите.
- Бэкапы на VM не создаются — [BackupTooOld](BackupTooOld.md), [BackupFailed](BackupFailed.md).

## Связанные алерты

- [BackupTooOld](BackupTooOld.md)
- [BackupFailed](BackupFailed.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/BackupTooOld.md</code></summary>

````markdown
# BackupTooOld

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | последний успешный бэкап старше 26 часов |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ежедневный таймер `obs-backup.timer` не отработал или бэкапы падают больше суток.

## Влияние

- Растёт окно потери данных (RPO).

## Диагностика

1. Таймер установлен и активен?

```bash
# [VM]
systemctl list-timers obs-backup.timer --no-pager
systemctl status obs-backup.timer --no-pager
```

## Устранение

- Таймер не установлен — `make backup-timer-install`.
- VM была выключена в 03:30 — `Persistent=true` догонит пропуск при загрузке; или выполните `make backup` вручную.
- Бэкапы падают — [BackupFailed](BackupFailed.md).

## Связанные алерты

- [BackupFailed](BackupFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/BackupVerifyFailed.md</code></summary>

````markdown
# BackupVerifyFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_verify_last_status == 0` (пишет `scripts/backup-verify.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Бэкап создан, но проверка восстановлением не прошла: не сошлись SHA256, не завершён vmbackup, дамп PostgreSQL не восстанавливается во временный контейнер или повреждены архивы.

## Влияние

- Бэкап, который нельзя восстановить, равен отсутствию бэкапа — RPO фактически больше, чем кажется.

## Диагностика

1. Повторить проверку и увидеть упавший шаг:

```bash
# [VM]
make backup-verify            # последний бэкап
make backup-verify BACKUP=<timestamp>
```

2. Журнал запуска по таймеру:

```bash
# [VM]
journalctl -u obs-backup.service -n 200 --no-pager | grep -A3 -i 'FAIL'
```

## Устранение

- SHA256 не сходится — файл повреждён после записи (диск/ФС): сделайте новый бэкап `make backup` и проверьте диск.
- Нет `backup_complete.ignore` — vmbackup прерван: повторите `make backup`.
- pg_restore падает — проверьте версию образа postgres в docker-compose.yml и содержимое дампа (`pg_restore --list`).
- После исправления метрика станет 1 при следующей успешной проверке.

## Связанные алерты

- [BackupFailed](BackupFailed.md)
- [BackupTooOld](BackupTooOld.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/BackupVerifyNotRunning.md</code></summary>

````markdown
# BackupVerifyNotRunning

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-backup` (vmalert, MetricsQL) |
| **Условие** | `obs_backup_last_success_timestamp_seconds - obs_backup_verify_last_run_timestamp_seconds > 26 ч` 10 минут |
| **Граница обнаружения** | 12m15s (`./scripts/detection-model.sh --alert BackupVerifyNotRunning`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Бэкапы создаются (их отметка свежая), а проверка восстановлением за ними не идёт: `obs_backup_verify_last_run_timestamp_seconds` отстаёт больше чем на сутки с запасом. Обычно `scripts/backup-verify.sh` запускается как `ExecStartPost` у `obs-backup.service`, то есть сразу после бэкапа.

Это **другой режим отказа**, чем [BackupVerifyFailed](BackupVerifyFailed.md). Тот срабатывает, когда проверка запустилась и не прошла (`obs_backup_verify_last_status 0`). Здесь она не запускается вовсе — а статусная метрика при этом застывает в последнем хорошем значении, потому что коллектор textfile отдаёт `.prom`-файл независимо от его возраста. Поэтому правило сравнивает не возраст отметки, а её отставание от бэкапа: отметка `last_run` растёт при любом исходе проверки, так что пересечения между двумя алертами нет.

## Влияние

Бэкапы есть, но никто не подтверждал, что из них можно восстановиться. Непроверенный бэкап — гипотеза: расхождение накапливается молча и обнаружится в худший момент, при настоящем восстановлении (README 8.5).

## Диагностика

1. Отрабатывает ли `ExecStartPost`:

```bash
# [VM]
systemctl cat obs-backup.service | grep -A2 ExecStartPost
journalctl -u obs-backup.service -n 200 --no-pager | grep -i -E 'verify|ExecStartPost'
```

2. Обе отметки рядом — видно, какая отстаёт:

```bash
# [VM]
grep -h -E 'obs_backup_(last_success|verify_last_run)_timestamp_seconds ' \
  /var/lib/node_exporter/textfile_collector/obs_backup*.prom
date +%s
```

3. Проверка вручную — здесь же видна причина, по которой она падала молча:

```bash
# [VM]
make backup-verify
```

## Устранение

- `ExecStartPost` потерян после правки юнита — верните его: `make backup-timer-install` переустанавливает `systemd/obs-backup.service` целиком.
- Скрипт падает до записи метрик (нет места, нет доступа к каталогу textfile, нет временного PostgreSQL того же образа) — причина в выводе `make backup-verify`; смежные корни: [HostDiskSpaceLow](HostDiskSpaceLow.md), [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md).
- Проверка запускается, но падает — это уже [BackupVerifyFailed](BackupVerifyFailed.md).

## Связанные алерты

- [BackupVerifyFailed](BackupVerifyFailed.md) — запустилась и не прошла.
- [BackupFailed](BackupFailed.md), [BackupTooOld](BackupTooOld.md) — сам бэкап.
- [DeadManSwitchTimerStalled](DeadManSwitchTimerStalled.md) — та же природа: продюсер textfile-метрик перестал запускаться.

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ChaosE2ETest.md</code></summary>

````markdown
# ChaosE2ETest

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-chaos.yml`, группа `obs-chaos-e2e` (vmalert, MetricsQL) |
| **Условие** | ряд `obs_chaos_e2e_trigger{test_id}` > 0 (записывает `scripts/chaos-test.sh alert-e2e`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Синтетический алерт сквозной проверки доставки: vmalert → Alertmanager → Telegram/Mailpit и обратно RESOLVED.

## Влияние

- Нет — это тест. В Alertmanager у него свой маршрут с короткими таймингами.

## Диагностика

1. Запуск теста:

```bash
# [VM]
make chaos-alert
```

## Устранение

- Ничего делать не нужно. Если тест не проходит — смотрите [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md).

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)
- [Watchdog](Watchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ContainerCpuThrottlingHigh.md</code></summary>

````markdown
# ContainerCpuThrottlingHigh

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | доля периодов CFS с троттлингом > 50% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Контейнер упирается в квоту `cpus` из docker-compose.yml: ядро приостанавливает его процессы до следующего периода.

## Влияние

- Рост задержек сервиса при нормальной средней загрузке CPU хоста.

## Диагностика

1. Lab Overview → «Container CPU (cores) by service»: потребление сервиса упирается в значение `cpus`.

2. Текущая квота:

```bash
# [VM]
docker inspect --format '{{.Name}} NanoCpus={{.HostConfig.NanoCpus}}' $(docker compose ps -q)
```

## Устранение

- Поднимите `cpus` сервиса в docker-compose.yml → `make sync && make up`.
- Для demo-app — снизьте `traffic_rps` или остановите `make chaos-cpu`.

## Связанные алерты

- [HostHighCpuUsage](HostHighCpuUsage.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ContainerFatalLogs.md</code></summary>

````markdown
# ContainerFatalLogs

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | в логах контейнера есть записи уровня fatal/panic (за минуту) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Компонент (метка `service`) сообщил о фатальной ошибке — обычно за этим следует аварийный выход и рестарт контейнера.

## Влияние

- Сервис перезапускается или потерял функцию.

## Диагностика

1. Logs Explorer: сервис из метки, уровень `fatal`.

2. Состояние и рестарты:

```bash
# [VM]
docker compose ps <service>
docker compose logs --tail=200 <service>
```

## Устранение

- По тексту ошибки; часто это неверная конфигурация после правки — `make lint`.

## Связанные алерты

- [ContainerRestartLoop](ContainerRestartLoop.md)
- [VMComponentErrorLogs](VMComponentErrorLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ContainerMemoryNearLimit.md</code></summary>

````markdown
# ContainerMemoryNearLimit

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `service:container_memory_limit:ratio > 0.90` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Рабочий набор памяти контейнера (working set) превысил 90% его `mem_limit` из docker-compose.yml.

## Влияние

- Следующий шаг — OOM-kill процесса внутри контейнера по лимиту cgroup и рестарт сервиса.

## Диагностика

1. Фактическое потребление и лимиты:

```bash
# [VM]
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}'
```

2. Lab Overview → «Container memory vs mem_limit»: рост плавный (утечка/рост данных) или скачком (нагрузка).

## Устранение

- Увеличьте `mem_limit` сервиса в docker-compose.yml (и проверьте, что сумма лимитов влезает в RAM VM) → `make sync && make up`.
- Для VictoriaMetrics/VictoriaLogs/VictoriaTraces уменьшите `-memory.allowedPercent` — они подстраивают кэши под лимит.
- Alloy: уменьшите `limit` в `otelcol.processor.memory_limiter` или поток спанов (`otel_traces_sample_ratio`).

## Связанные алерты

- [ContainerOomKilled](ContainerOomKilled.md)
- [HostMemoryHigh](HostMemoryHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ContainerOomKilled.md</code></summary>

````markdown
# ContainerOomKilled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `increase(container_oom_events_total[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внутри контейнера сработал OOM по лимиту памяти cgroup: процесс убит ядром.

## Влияние

- Рестарт сервиса; для хранилищ — повторная загрузка индексов и короткая недоступность.

## Диагностика

1. Какой контейнер и когда:

```bash
# [VM]
docker inspect --format '{{.Name}} OOMKilled={{.State.OOMKilled}} restarts={{.RestartCount}}' $(docker compose ps -aq)
dmesg -T | grep -i 'memory cgroup out of memory' | tail -n 5
```

## Устранение

- Как [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md): лимит выше или потребление ниже.
- Повторяющийся OOM приводит к [ContainerRestartLoop](ContainerRestartLoop.md).

## Связанные алерты

- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)
- [ContainerRestartLoop](ContainerRestartLoop.md)
- [HostOomKillDetected](HostOomKillDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ContainerRestartLoop.md</code></summary>

````markdown
# ContainerRestartLoop

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-containers.yml`, группа `obs-containers` (vmalert, MetricsQL) |
| **Условие** | `changes(container_start_time_seconds[15m]) > 2` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Контейнер перезапускался больше двух раз за 15 минут — похоже на crash loop.

## Влияние

- Сервис большую часть времени недоступен; для экспортеров — дыры в метриках.

## Диагностика

1. Почему падает:

```bash
# [VM]
docker compose ps -a
docker compose logs --tail=200 <service>
docker inspect --format '{{.State.ExitCode}} {{.State.Error}} OOMKilled={{.State.OOMKilled}}' $(docker compose ps -aq <service>)
```

2. Logs Explorer: сервис `<service>`, уровни `error,fatal` — последние сообщения перед падением.

## Устранение

- Ошибка конфигурации после правки — `make lint`, исправить, `make sync && make reload` (или `make up`).
- OOM — [ContainerOomKilled](ContainerOomKilled.md).
- Нет доступа к тому/секрету (`permission denied`) — README, Troubleshooting 9.5.

## Связанные алерты

- [ContainerOomKilled](ContainerOomKilled.md)
- [ContainerFatalLogs](ContainerFatalLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DeadManSwitchPingFailing.md</code></summary>

````markdown
# DeadManSwitchPingFailing

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `obs_deadman_configured == 1 and obs_deadman_ping_ok == 0` 10 минут (пишет `scripts/deadman-ping.sh`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внешний dead man's switch (ADR-0012) настроен, но запросы к внешнему heartbeat-сервису не проходят: URL отозван или опечатан, DNS, исходящий HTTPS с VM. Внешний сервис в это время уже поднял инцидент «нет пингов» — этот алерт объясняет причину со стороны стенда.

## Влияние

- Внешний сервис будит по ложной тревоге, хотя стенд, возможно, жив.
- Пока пинги не доходят, настоящая смерть VM неотличима от сломанного канала: страховка от «умер весь стенд» не работает.

## Диагностика

1. Решение скрипта прямо сейчас и последний принятый пинг:

```bash
# [VM]
make deadman-check
journalctl -u obs-deadman.service -n 20 --no-pager
```

2. Исходящий HTTPS и DNS с VM (адрес сервиса — без секретной части URL):

```bash
# [VM]
curl -sS -o /dev/null -w '%{http_code}\n' https://hc-ping.com
getent hosts hc-ping.com
```

3. Таймер жив и URL на месте (не печатайте его в общий чат: это секрет):

```bash
# [VM]
systemctl list-timers obs-deadman.timer --no-pager
test -s .generated/secrets/deadman_url && echo 'URL задан'
```

## Устранение

- URL сменился или проверка удалена в сервисе — новый URL в `deadman_url` (лучше `TF_VAR_deadman_url`), затем `make apply`.
- Нет исходящего HTTPS/DNS — тот же корень, что у [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md) и [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md).
- Проверить канал целиком: `make deadman-test` — учебный `/fail`, внешний сервис должен разбудить, а через минуту плановый пинг снимет инцидент.

## Связанные алерты

- [Watchdog](Watchdog.md)
- [LogsWatchdog](LogsWatchdog.md)
- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DeadManSwitchTimerStalled.md</code></summary>

````markdown
# DeadManSwitchTimerStalled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `changes(obs_deadman_last_run_timestamp_seconds[10m]) == 0` 5 минут (отметку пишет `scripts/deadman-ping.sh`) |
| **Граница обнаружения** | 7m15s без окна, 17m15s с окном (`make detection-model --alert DeadManSwitchTimerStalled`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

`obs-deadman.timer` не отработал ни разу за десять минут, хотя должен раз в минуту: отметка последнего запуска перестала двигаться. Причины — таймер остановлен или замаскирован, юнит удалён, скрипт падает до записи метрик (нет `jq`/`curl`, каталог textfile недоступен, диск полон, корневая ФС перемонтирована read-only).

Правило смотрит не на возраст отметки, а на то, что она **перестала расти**. Так сделано намеренно: коллектор textfile отдаёт `.prom`-файл сколь угодно долго, независимо от его возраста, поэтому `obs_deadman_healthy` и `obs_deadman_ping_ok` застывают в последнем хорошем значении — и [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) молчит, хотя пинги наружу давно не уходят.

## Влияние

- Страховка «умер весь стенд» не работает: пинги не отправляются.
- Внешний heartbeat-сервис это **заметит сам** — по пропаже пингов, через `grace` (рекомендуется 5 мин), и поднимет инцидент. Опасность не в пропущенном отказе, а в расхождении: снаружи инцидент, а изнутри `make verify` и дашборды показывают, что всё хорошо.
- Если `deadman_url` ещё не задан, пинги и так не уходят — но алерт всё равно полезен: он ловит остановку таймера до того, как switch включат.

## Диагностика

1. Таймер и последние запуски:

```bash
# [VM]
systemctl list-timers obs-deadman.timer --no-pager
systemctl status obs-deadman.timer obs-deadman.service --no-pager
journalctl -u obs-deadman.service -n 20 --no-pager
```

2. Решение скрипта вручную — здесь же видно, если не хватает зависимостей:

```bash
# [VM]
make deadman-check
```

3. Сам файл метрик: есть ли он и обновляется ли (`mtime` должен быть моложе минуты):

```bash
# [VM]
ls -l --time-style=full-iso /var/lib/node_exporter/textfile_collector/obs_deadman.prom
grep obs_deadman_last_run /var/lib/node_exporter/textfile_collector/obs_deadman.prom
```

4. Если файла нет вовсе — таймер не установлен: рядов нет, и это правило молчит (см. «Что пропустит» в [реестре слепых зон](../blind-spots.md)).

## Устранение

- Таймер остановлен — `sudo systemctl enable --now obs-deadman.timer`, или заново `make deadman-install`.
- Скрипт падает — прочитайте причину в журнале: чаще всего нет `jq` (`sudo apt-get install -y jq`) или каталог textfile не доступен на запись пользователю `ops`.
- Каталог недоступен из-за read-only ФС или полного диска — это корень поважнее: [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md), [HostDiskSpaceLow](HostDiskSpaceLow.md).
- После починки убедитесь, что канал жив целиком: `make deadman-test` — учебный `/fail`, внешний сервис должен разбудить, а через минуту плановый пинг снимет инцидент.

## Связанные алерты

- [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) — таймер идёт, но запросы наружу не проходят.
- [Watchdog](Watchdog.md), [LogsWatchdog](LogsWatchdog.md) — heartbeat самих цепочек правил.
- [HostSystemdUnitFailed](HostSystemdUnitFailed.md) — падение юнита как таковое.

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DemoAppDbUnhealthy.md</code></summary>

````markdown
# DemoAppDbUnhealthy

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | `max(app_db_up) == 0` 1 минуту |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Фоновая проверка `SELECT 1` из demo-app (раз в 10 секунд) не проходит: приложение не может достучаться до PostgreSQL.

## Влияние

- Запросы Items API отвечают 503 «database unavailable».

## Диагностика

1. Со стороны приложения и БД:

```bash
# [VM]
docker compose logs --tail=50 demo-app | grep -i 'db health\|database error'
docker compose ps postgres
```

2. Если горит [PostgresDown](PostgresDown.md) — этот алерт подавлен inhibit-правилом, работайте по нему.

## Устранение

- PostgreSQL упал — [PostgresDown](PostgresDown.md).
- Пароль роли `app` рассинхронизирован с секретом после пересоздания `.generated` — `make psql` → `ALTER ROLE app PASSWORD '<.generated/secrets/app_db_password>';`, затем `docker compose restart demo-app`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DemoAppDown.md</code></summary>

````markdown
# DemoAppDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | нет ни одной живой цели `job="demo-app"` 1 минуту (`or vector(0)` ловит пропажу из DNS SD) |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Ни одна реплика demo-app не отвечает на `/metrics`: контейнер остановлен, упал или не проходит старт.

## Влияние

- Items API недоступен (SLO доступности горит); edge отдаёт 502.
- Симптомные алерты `service=demo-app` (5xx, latency, пробы) подавлены inhibit-правилом.

## Диагностика

1. Контейнер, healthcheck, логи:

```bash
# [VM]
docker compose ps demo-app
docker compose logs --tail=100 demo-app
```

2. Не идёт ли chaos-сценарий:

```bash
# [VM]
pgrep -af 'chaos-test.sh app-down' || echo 'chaos app-down не запущен'
```

## Устранение

- `make up` (или `docker compose up -d demo-app`); после `make chaos-app-down` контейнер стартует сам.
- Падает на старте — ошибка импорта/зависимостей после правки `app/`: `docker compose build demo-app` и смотрите traceback.
- Нет подключения к БД на старте — приложение всё равно стартует (`/livez`), проблема БД видна по [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md).

## Связанные алерты

- [EndpointDown](EndpointDown.md)
- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DemoAppErrorLogBurst.md</code></summary>

```markdown
# DemoAppErrorLogBurst

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 30 записей уровня error от demo-app за минуту, 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по логам: всплеск ERROR в журнале приложения. Дополняет метрический [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md): ловит и ошибки, не дошедшие до HTTP-ответа (фоновые задачи, проверка БД).

## Влияние

- Как правило — пользовательские ошибки 5xx или потеря связи с БД.

## Диагностика

1. Logs Explorer: `{service="demo-app"} detected_level:=error` — сгруппируйте по `msg` (например, `| stats by (msg) count()` в Explore).

2. Поле `trace_id` записи → «Открыть трейс» — где именно ошибка.

## Устранение

- По тексту ошибки: `database error` → [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md); `chaos` → `make chaos-reset`.

## Связанные алерты

- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/DemoAppHigh5xxRate.md</code></summary>

````markdown
# DemoAppHigh5xxRate

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | доля 5xx > 5% (warning) или > 20% (critical) за 5 минут, 2 минуты |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

Симптомный алерт: заметная доля ответов demo-app — ошибки сервера. Учитываются все маршруты, включая синтетический `/api/error` (около 1.5% фона).

## Влияние

- Пользователи получают ошибки; бюджет SLO доступности расходуется.

## Диагностика

1. Demo App RED → «5xx ratio» и разбивка по маршрутам: ошибки на всех `/api/*` (chaos, БД) или на одном маршруте.

2. Chaos-режим и логи ошибок:

```bash
# [VM]
make chaos-status
docker compose logs --tail=50 demo-app | grep '"level": "error"'
```

3. Logs Explorer → `{service="demo-app"} detected_level:=error`; поле `trace_id` → «Открыть трейс» покажет, на каком спане ошибка (БД или само приложение).

## Устранение

- Chaos-режим — `make chaos-reset`.
- Ошибки БД (`database error`) — [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md) / [PostgresDown](PostgresDown.md).
- После выкладки новой версии — откат: предыдущий `demo_app_version` в terraform.tfvars → `make apply && make up`.

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)
- [DemoAppErrorLogBurst](DemoAppErrorLogBurst.md)
- [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DemoAppHighLatencyP95.md</code></summary>

````markdown
# DemoAppHighLatencyP95

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | p95 задержки > 0.5 с (warning) или > 1.5 с (critical) 5 минут |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

95-й перцентиль времени ответа demo-app вырос. В фоне есть медленный синтетический `/api/slow` (до 800 мс) — поэтому порог выше, чем в SLO Items API.

## Влияние

- Медленные ответы; расход бюджета SLO задержки.

## Диагностика

1. Demo App RED → «Latency by route»: медленный один маршрут или все.

2. Панель «Медленные трейсы demo-app (> 250 мс)»: откройте трейс — время в спане БД (`select_items demo`) или в самом обработчике.

3. Chaos-задержка и CPU:

```bash
# [VM]
make chaos-status
docker stats --no-stream demo-app 2>/dev/null || docker stats --no-stream
```

## Устранение

- Chaos latency — `make chaos-reset`.
- Медленные запросы БД — [PostgresLowCacheHitRatio](PostgresLowCacheHitRatio.md), индексы.
- Троттлинг CPU — [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md).

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)
- [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DemoAppNoTraffic.md</code></summary>

````markdown
# DemoAppNoTraffic

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-app.yml`, группа `obs-demo-app` (vmalert, MetricsQL) |
| **Условие** | `job:http_requests:rate5m == 0` 10 минут (info) |
| **Дашборд** | Demo App — RED metrics — `https://grafana.<LAB_DOMAIN>/d/obs-demo-red` |

## Что это значит

demo-app не получает запросов — скорее всего остановлен генератор трафика `traffic-gen`.

## Влияние

- Дашборды RED/SLO пустеют, алерты по ошибкам и задержкам не вычисляются (нет событий).

## Диагностика

1. Генератор трафика:

```bash
# [VM]
docker compose ps traffic-gen
docker compose logs --tail=20 traffic-gen
```

## Устранение

- `docker compose up -d traffic-gen` (или `make up`).
- `traffic_rps = 0` не поддерживается — минимум 1 запрос/с.

## Связанные алерты

- [DemoAppDown](DemoAppDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DetectionLatencyBudgetExceeded.md</code></summary>

````markdown
# DetectionLatencyBudgetExceeded

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | последний замер `obs_detection_latency_seconds{stage="notified"}` сценария больше `obs_detection_budget_seconds` (метки `scenario`, `alert`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Chaos-сценарий измерил время от инъекции сбоя до доставленного уведомления, и оно вышло за бюджет из `tests/e2e/scenarios.txt`. Это регрессия качества мониторинга: обещание «узнаем не позже чем через N секунд» не выполнено. Значение держится до следующего прогона сценария.

## Влияние

- Реальный сбой того же типа будет замечен позже, чем заявлено (MTTD растёт).

## Диагностика

1. Этапы последних замеров — какой этап вышел за свою ручку (строка с «!» в выводе сценария):

```bash
# [VM]
./scripts/chaos-test.sh report
make detection-report
```

2. Модель задержек для алерта — какая ручка даёт какую часть:

```bash
# [HOST] или [VM]
./scripts/detection-model.sh --alert <alert>
```

3. Что менялось недавно: `git log -p -- configs/vmagent/vmagent.yml configs/vmalert/ configs/alertmanager/ docker-compose.yml` (scrape_interval, interval группы, `for`, `group_wait`, `-rule.evalDelay`).

4. Сигнал опоздал (этап «сигнал»)? Перегруженная VM задерживает scrape: `VMAgentScrapeErrors`, загрузка CPU.

## Устранение

- Верните ручку, которая выросла, или осознанно поднимите бюджет в `tests/e2e/scenarios.txt` (и длительность сценария по умолчанию) — `make lint` (`model`) не даст бюджету стать меньше модели.
- Перемерьте: `./scripts/chaos-test.sh <scenario>` — алерт погаснет, когда новый замер уложится в бюджет.

## Связанные алерты

- [DetectionScenarioMissed](DetectionScenarioMissed.md)
- [AlertCoverageBelowThreshold](AlertCoverageBelowThreshold.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DetectionScenarioMissed.md</code></summary>

````markdown
# DetectionScenarioMissed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-measurement` (vmalert, MetricsQL) |
| **Условие** | `obs_detection_detected == 0` у последнего прогона сценария (метки `scenario`, `alert`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Chaos-сценарий внёс сбой, но ожидаемый алерт так и не дошёл до firing за время прогона. Это самый важный сигнал о мониторинге: режим отказа, который считался закрытым, сейчас **не обнаруживается**.

## Влияние

- Реальный сбой этого типа пройдёт незамеченным.

## Диагностика

1. Журнал замеров — на каком этапе всё остановилось (нет сигнала / нет pending / нет firing):

```bash
# [VM]
./scripts/chaos-test.sh report
make detection-report
```

2. Нет сигнала — метрика не собирается: `make verify` (раздел Scrape targets), `up{job="<job>"}` в Grafana Explore.

3. Сигнал есть, алерта нет — правило не загружено или с ошибкой: `https://vm.<LAB_DOMAIN>/vmalert/groups`, `make lint`, `make test`.

4. Сценарий короче модели: сравните длительность прогона с `./scripts/detection-model.sh --alert <alert>`.

## Устранение

- Почините цепочку на найденном этапе, затем `./scripts/chaos-test.sh <scenario>` — алерт погаснет после успешного прогона.
- Если правило сознательно изменено — обновите сценарий и бюджет в `tests/e2e/scenarios.txt`.

## Связанные алерты

- [DetectionLatencyBudgetExceeded](DetectionLatencyBudgetExceeded.md)
- [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md)
- [VMAgentScrapeErrors](VMAgentScrapeErrors.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/DnsProbeFailed.md</code></summary>

````markdown
# DnsProbeFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | DNS-проба встроенного DNS Docker (127.0.0.11) не проходит 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Внутренний DNS Docker не резолвит имена сервисов стека (`victoriametrics` и др.).

## Влияние

- Сервисы перестают находить друг друга: scrape, remote write, проксирование nginx — всё по именам.

## Диагностика

1. Резолвинг из контейнера:

```bash
# [VM]
docker compose exec blackbox-exporter nslookup victoriametrics 127.0.0.11
docker network inspect obs_monitoring --format '{{len .Containers}} контейнеров'
```

## Устранение

- `sudo systemctl restart docker` — встроенный DNS работает внутри dockerd.
- Проверьте, что сети стенда существуют (их создаёт Terraform): `docker network ls | grep obs_`.

## Связанные алерты

- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/EdgeBasicAuthBruteForce.md</code></summary>

````markdown
# EdgeBasicAuthBruteForce

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 20 ответов nginx с кодом 401 для одного `remote_addr` за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по access-логам edge: с одного адреса подбирают пароль — Basic Auth (`alerts.`, `vm.`, `logs.`) или вход в Grafana (её `/login` при неверном пароле тоже отвечает 401). Адрес уже прошёл IP allowlist, значит он из разрешённой сети.

## Влияние

- При слабом пароле — доступ к Alertmanager (silence заглушит любые алерты), VMUI и логам.

## Диагностика

1. Откуда и на какие хосты:

```bash
# [VM]
# Logs Explorer или curl в VictoriaLogs:
docker compose run --rm --no-deps -T toolbox -fsS -G http://victorialogs:9428/select/logsql/query --data-urlencode 'query=_time:15m {service="nginx"} status:=401 | stats by (remote_addr, http_host) count() as n'
```

2. Учебная имитация — `make chaos-basic-auth` (30 неверных паролей с самой VM).

## Устранение

- Свой браузер с устаревшим паролем — обновите пароль в менеджере паролей (`make passwords` покажет актуальный).
- Чужой адрес — сузьте `allowed_cidrs` в terraform.tfvars и `make apply`; пароль Basic Auth генерирует Terraform (`random_password`) — при подозрении на утечку пересоздайте: `terraform -chdir=terraform apply -replace=random_password.basic_auth`.
- fail2ban для nginx в стенде намеренно не настроен: access-лог живёт в контейнере и уходит в VictoriaLogs, а fail2ban читает файлы и journald. Граница доступа — `allowed_cidrs`.

## Связанные алерты

- [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md)
- [SSHBruteForceDetected](SSHBruteForceDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/EdgeHttp5xxLogBurst.md</code></summary>

```markdown
# EdgeHttp5xxLogBurst

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-app` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 30 ответов nginx с кодом ≥ 500 за минуту для одного `http_host`, 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по access-логам edge: nginx отдаёт много 5xx для хоста из метки `http_host`. Покрывает все UI (grafana, alerts, vm, logs), а не только demo-app.

## Влияние

- Пользователи этого хоста получают ошибки.

## Диагностика

1. Logs Explorer: `{service="nginx"} status:>=500` — поля `status`, `upstream_status`, `upstream_addr`.

2. 502/504 — upstream недоступен или не ответил вовремя; 500 от upstream — ошибка самого сервиса.

## Устранение

- Поднимите upstream; для demo-app — [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md).

## Связанные алерты

- [EndpointDown](EndpointDown.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/EndpointDown.md</code></summary>

````markdown
# EndpointDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | HTTPS-проба blackbox через nginx (`https_2xx` / `https_401`) не проходит 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Синтетическая проверка с точки зрения клиента: blackbox ходит на `https://<сервис>.<LAB_DOMAIN>` через тот же nginx и TLS, что и браузер. Падает при недоступном upstream, ошибке TLS, таймауте или неожиданном коде ответа.

## Влияние

- Пользователь не может открыть UI/API (метка `instance` — какой URL).

## Диагностика

1. Что отвечает edge:

```bash
# [VM]
curl -sS -o /dev/null -w '%{http_code}\n' --cacert .generated/tls/ca.crt --resolve grafana.<LAB_DOMAIN>:443:<VM_IP> https://grafana.<LAB_DOMAIN>/api/health
docker compose logs --tail=50 nginx
```

2. Детали пробы (причина fail):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -sS 'http://blackbox-exporter:9115/probe?module=https_2xx&target=https://grafana.<LAB_DOMAIN>/api/health&debug=true' | tail -n 30
```

3. Logs Explorer: `{service="nginx"} status:>=500` — 502 значит, что упал upstream.

## Устранение

- 502 — поднимите upstream-сервис (`docker compose ps`, `make up`).
- Ошибка TLS/истёк сертификат — [TlsCertExpiringSoon](TlsCertExpiringSoon.md), `make rotate-certs`.
- 403 — изменился allowlist: подсети Docker-сетей должны быть в `allowlist.conf` (рендерит Terraform).

## Связанные алерты

- [DemoAppDown](DemoAppDown.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)
- [TlsCertExpiringSoon](TlsCertExpiringSoon.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ExporterDown.md</code></summary>

````markdown
# ExporterDown

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up == 0` для cadvisor или blackbox-exporter, 3 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Не собираются метрики контейнеров (cAdvisor) или синтетики (blackbox).

## Влияние

- Алерты `Container*` или проб (`EndpointDown`, TLS) не вычисляются — слепая зона.

## Диагностика

1. Контейнер:

```bash
# [VM]
docker compose ps cadvisor blackbox-exporter
docker compose logs --tail=100 <service>
```

## Устранение

- `docker compose up -d <service>`. cAdvisor требует privileged и доступ к `/dev/kmsg` — после обновления ядра иногда нужен рестарт.

## Связанные алерты

- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ExternalDnsProbeFailed.md</code></summary>

````markdown
# ExternalDnsProbeFailed

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внешний DNS не резолвит `api.telegram.org` 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

DNS-сервер, указанный в пробе (`configs/vmagent/targets/blackbox-dns.yml`), не отвечает или не резолвит имя.

## Влияние

- Нет доставки в Telegram.

## Диагностика

1. DNS VM:

```bash
# [VM]
resolvectl query api.telegram.org
cat /etc/resolv.conf
```

## Устранение

- Исправьте DNS VM (netplan `nameservers`) или используйте офлайн-режим.

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [InternetEgressDown](InternetEgressDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ExternalEndpointUnreachable.md</code></summary>

````markdown
# ExternalEndpointUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | проба `https://api.telegram.org` из VM не проходит 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет исходящего доступа к Telegram Bot API: NAT VM, DNS или блокировка. Алерты в Telegram в это время не доставляются (сам этот алерт тоже может не дойти — смотрите Alertmanager UI).

## Влияние

- Уведомления не доставляются (режим `alerting_mode = "telegram"`).

## Диагностика

1. Сеть и DNS из контейнера Alertmanager:

```bash
# [VM]
docker compose exec alertmanager wget -qO- -T 5 https://api.telegram.org >/dev/null && echo OK
resolvectl query api.telegram.org
ip route
```

## Устранение

- Проверьте NAT-адаптер VM (README 4.4) и DNS (`/etc/resolv.conf`).
- Для полностью офлайн-стенда переключитесь на Mailpit: `alerting_mode = "offline"` → `make apply && make up`.

## Связанные алерты

- [InternetEgressDown](InternetEgressDown.md)
- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)
- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostClockNotSynchronising.md</code></summary>

````markdown
# HostClockNotSynchronising

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_timex_sync_status == 0` и `maxerror >= 16 s`, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

chrony не синхронизирует время: недоступны NTP-серверы или сервис остановлен.

## Влияние

- Время начнёт дрейфовать — затем сработает [HostClockSkew](HostClockSkew.md).

## Диагностика

1. Сервис и источники:

```bash
# [VM]
systemctl status chrony --no-pager
chronyc sources -v
chronyc activity
```

2. Есть ли исходящий UDP/123 (NAT VM):

```bash
# [VM]
timeout 5 chronyc -n sources | grep -c '^\^\*' || true
```

## Устранение

- `sudo systemctl restart chrony`.
- В офлайн-режиме задайте доступный NTP (хост-машина может раздавать время: `chronyd`/`w32tm`).

## Связанные алерты

- [HostClockSkew](HostClockSkew.md)
- [InternetEgressDown](InternetEgressDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostClockSkew.md</code></summary>

````markdown
# HostClockSkew

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | \|смещение NTP\| > 50 мс и не уменьшается, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Часы VM расходятся с NTP. Частая причина — пауза/снапшот/сон хоста: после пробуждения время в VM отстаёт.

## Влияние

- Неверные метки времени метрик и логов, ложные `absent`/`rate`, ошибки TLS «certificate not yet valid».

## Диагностика

1. Состояние chrony:

```bash
# [VM]
chronyc tracking
chronyc sources -v
timedatectl
```

## Устранение

- Принудительная синхронизация: `sudo chronyc makestep` (bootstrap уже разрешает шаг без ограничений: `makestep 1.0 -1`).
- Нет интернета — укажите локальный NTP-сервер хоста (переменная `NTP_SERVERS` для `vm-bootstrap.sh`).
- Включите синхронизацию времени гостя в гипервизоре (VirtualBox Guest Additions).

## Связанные алерты

- [HostClockNotSynchronising](HostClockNotSynchronising.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostDiskIOSaturation.md</code></summary>

````markdown
# HostDiskIOSaturation

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `rate(node_disk_io_time_seconds_total[5m]) > 0.9` 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Диск занят обслуживанием запросов более 90% времени — очередь IO растёт.

## Влияние

- Медленные запросы к VictoriaMetrics/VictoriaLogs, задержки PostgreSQL, рост load average.

## Диагностика

1. Кто нагружает диск:

```bash
# [VM]
iostat -x 1 5
sudo iotop -o -b -n 3 | head -n 20
vmstat 1 5   # колонки si/so — свопинг
```

## Устранение

- Свопинг — см. [HostSwapHigh](HostSwapHigh.md).
- Во время бэкапа (03:30) — ожидаемо кратковременно; `obs-backup.service` уже запущен с `IOSchedulingClass=best-effort` и низким приоритетом.
- Хост-диск HDD или переполненный — переместите диск VM на SSD.

## Связанные алерты

- [HostHighLoad](HostHighLoad.md)
- [HostSwapHigh](HostSwapHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostDiskSpaceLow.md</code></summary>

````markdown
# HostDiskSpaceLow

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | свободно меньше 15% (warning, 5m) или 5% (critical, 2m) на записываемой ФС |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На разделе VM заканчивается место. Типичные потребители: тома VictoriaMetrics/VictoriaLogs/VictoriaTraces, образы Docker, логи контейнеров, бэкапы в `BACKUP_ROOT`.

## Влияние

- При свободных < 1 ГБ VictoriaMetrics переходит в read-only (`-storage.minFreeDiskSpaceBytes`) — новые метрики не пишутся.
- Отказы PostgreSQL на запись, падение контейнеров.

## Диагностика

1. Где место:

```bash
# [VM]
df -h
sudo du -xh --max-depth=1 /var/lib/docker | sort -h | tail
docker system df
du -sh /var/backups/obs-lab/* 2>/dev/null | tail
```

2. Объём томов стека:

```bash
# [VM]
for v in $(docker volume ls -q --filter name=obs_); do printf '%s ' "$v"; sudo du -sh "$(docker volume inspect -f '{{.Mountpoint}}' "$v")" | cut -f1; done
```

3. Не остался ли файл chaos-теста:

```bash
# [VM]
ls -lh /var/tmp/obs-chaos/ 2>/dev/null || echo 'нет файлов chaos'
```

## Устранение

- Удалите файлы `make chaos-disk` (скрипт удаляет их сам; после аварийного выхода — `rm -f /var/tmp/obs-chaos/fill-*.bin`).
- Почистите Docker: `docker image prune -f && docker builder prune -f` (или `make clean`).
- Сократите retention: `vm_retention`, `vl_retention`, `vl_max_disk_usage`, `vt_max_disk_usage` в terraform.tfvars → `make apply && make up`.
- Уменьшите `backup_retention_days` или вынесите бэкапы на хост: `make backup-pull`.
- Увеличьте виртуальный диск VM и расширьте ФС (`growpart` + `resize2fs`).

## Связанные алерты

- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)
- [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostDiskWillFillIn24h.md</code></summary>

````markdown
# HostDiskWillFillIn24h

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `predict_linear(avail[6h], 24h) < 0` при свободных < 40%, 30 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Линейный прогноз по последним 6 часам: раздел заполнится в течение суток. Ранний сигнал до [HostDiskSpaceLow](HostDiskSpaceLow.md).

## Влияние

- Пока нет — это предупреждение с запасом времени.

## Диагностика

1. Lab Overview → «Disk usage by mountpoint»: найдите, когда начался рост.

2. Что растёт быстрее всего (повторите через 10-15 минут и сравните):

```bash
# [VM]
sudo du -xs /var/lib/docker/volumes/* 2>/dev/null | sort -n | tail -n 5
du -s /var/backups/obs-lab 2>/dev/null
```

3. Запущен ли `make chaos-disk` — он даёт именно такой рост.

## Устранение

- Те же меры, что для [HostDiskSpaceLow](HostDiskSpaceLow.md), но спокойно, в рабочее время.
- Резкий рост VictoriaMetrics — проверьте кардинальность: [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostExporterDown.md</code></summary>

````markdown
# HostExporterDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `up{job="node"} == 0` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не может собрать метрики node_exporter. Экспортер слушает только на `172.17.0.1:9100` (docker0), доступ из Docker-сетей открывает правило ufw.

## Влияние

- Метрики хоста (CPU, RAM, диск, время, systemd, бэкапы через textfile) перестают обновляться.
- Остальные `Host*`-алерты подавлены inhibit-правилом — пока этот алерт горит, хост «слепой».

## Диагностика

1. Контейнер и его логи:

```bash
# [VM]
docker compose ps node-exporter
docker compose logs --tail=50 node-exporter
```

2. Слушает ли экспортер docker0 и открыт ли порт для Docker-сетей:

```bash
# [VM]
ss -ltnp | grep 9100
ip -4 addr show docker0
sudo ufw status | grep 9100
```

3. Доступность из сети стенда (как её видит vmagent):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS -m 5 http://host.docker.internal:9100/metrics | head -n 3
```

## Устранение

- Контейнер остановлен — `make up` (или `docker compose up -d node-exporter`).
- Сменился адрес docker0 (`bip` в `/etc/docker/daemon.json`) — верните `172.17.0.1/16` или задайте `docker_host_gateway_ip` в terraform.tfvars и `make apply && make up`.
- Нет правила ufw — перезапустите `make bootstrap` (идемпотентен) или добавьте правило из `scripts/vm-bootstrap.sh` вручную.

## Связанные алерты

- [HostRebooted](HostRebooted.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostHighCpuUsage.md</code></summary>

````markdown
# HostHighCpuUsage

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `instance:node_cpu_utilisation:ratio > 0.85` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Средняя загрузка всех vCPU VM выше 85% пять минут подряд.

## Влияние

- Растут задержки demo-app, scrape и вычисления правил; возможен CPU-троттлинг контейнеров.
- При длительной перегрузке — пропуски scrape и ложные алерты по таймаутам.

## Диагностика

1. Кто потребляет CPU — процессы и контейнеры:

```bash
# [VM]
top -b -o %CPU -n 1 | head -n 20
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}'
```

2. Дашборд Lab Overview → панели «CPU by mode» (высокий `iowait` — проблема диска, а не CPU) и «Container CPU (cores) by service».

3. Не идёт ли chaos-тест:

```bash
# [VM]
pgrep -af 'while :; do :; done' || echo 'chaos cpu не запущен'
```

## Устранение

- Chaos-сценарий `make chaos-cpu` снимает нагрузку сам по окончании (или Ctrl+C).
- Снизьте фоновую нагрузку: `traffic_rps` в terraform.tfvars → `make apply && make up`.
- Добавьте vCPU виртуальной машине (VirtualBox: Settings → System → Processor).
- Если один контейнер упирается в `cpus` — смотрите [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md).

## Связанные алерты

- [HostHighLoad](HostHighLoad.md)
- [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostHighLoad.md</code></summary>

````markdown
# HostHighLoad

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_load5 / число vCPU > 2` 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Очередь на выполнение в 2+ раза длиннее числа vCPU. В load average входят и процессы в состоянии D (ожидание диска), поэтому причина бывает и в IO.

## Влияние

- Общая деградация отклика VM и всех сервисов стека.

## Диагностика

1. Разделите CPU и IO:

```bash
# [VM]
uptime
vmstat 1 5   # r — очередь на CPU, b и wa — ожидание IO
iostat -x 1 3
```

2. Процессы в состоянии D (заблокированы на IO):

```bash
# [VM]
ps -eo state,pid,cmd | awk '$1 == "D"'
```

## Устранение

- Высокий `wa`/`b` — см. [HostDiskIOSaturation](HostDiskIOSaturation.md): часто это swap или компакция VictoriaMetrics/VictoriaLogs.
- Высокий `r` при низком IO — как [HostHighCpuUsage](HostHighCpuUsage.md).
- Хронически — увеличьте ресурсы VM (README, раздел 4.2 Sizing).

## Связанные алерты

- [HostHighCpuUsage](HostHighCpuUsage.md)
- [HostDiskIOSaturation](HostDiskIOSaturation.md)
- [HostSwapHigh](HostSwapHigh.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostInodesLow.md</code></summary>

````markdown
# HostInodesLow

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | свободных inodes < 10% 5 минут (кроме tmpfs/overlay/squashfs и read-only ФС) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На файловой системе кончаются inodes: место есть, но новые файлы скоро перестанут создаваться (`No space left on device` при свободных гигабайтах). Обычная причина — миллионы мелких файлов: логи, кеши, слои образов, временные файлы.

## Влияние

- При нуле inodes падают записи в БД, логи, бэкапы и `docker pull` — так же, как при полном диске.
- [HostDiskSpaceLow](HostDiskSpaceLow.md) этого не видит: он смотрит на байты, а не на число файлов.

## Диагностика

1. Сколько inodes занято и где:

```bash
# [VM]
df -i
sudo du --inodes -x -d 3 / 2>/dev/null | sort -n | tail -n 15
```

2. Кандидаты — каталоги Docker и журналы:

```bash
# [VM]
sudo du --inodes -s /var/lib/docker/* 2>/dev/null | sort -n | tail
journalctl --disk-usage
```

## Устранение

- Неиспользуемые образы, слои и build-кеш: `docker system prune` (тома не трогает; посмотрите список перед подтверждением).
- Каталог с мелкими файлами приложения — найдите источник (обычно кеш или временные файлы) и почистите; в стенде таких по замыслу нет.
- Inodes ext4 задаются при создании ФС: если проблема постоянная — диск больше или пересоздание ФС с `-i`.

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostMemoryHigh.md</code></summary>

````markdown
# HostMemoryHigh

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | доступной памяти меньше 10% (warning, 5m) или 3% (critical, 2m) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

`MemAvailable` VM почти исчерпан. Учитывается вся VM, а не лимиты контейнеров.

## Влияние

- Риск OOM-kill процессов ядром (жертвой часто становится самый крупный — VictoriaMetrics или VictoriaLogs).
- Активный swap резко замедляет хранилища.

## Диагностика

1. Кто занимает память:

```bash
# [VM]
free -h
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}'
ps -eo rss,cmd --sort=-rss | head -n 10
```

2. Lab Overview → «Memory» и «Container memory vs mem_limit»: сумма `mem_limit` стека (README 2.3) не должна превышать RAM VM за вычетом ~1 ГБ на ОС.

3. Уже были OOM-kill?

```bash
# [VM]
dmesg -T | grep -i 'killed process' | tail -n 5
```

## Устранение

- Временная мера — остановить необязательное: `docker compose stop traffic-gen`.
- Уменьшите `-memory.allowedPercent` или `mem_limit` крупных сервисов в docker-compose.yml и `make up`.
- Добавьте RAM виртуальной машине (рекомендуется 8 ГБ, README 4.2).

## Связанные алерты

- [HostOomKillDetected](HostOomKillDetected.md)
- [HostSwapHigh](HostSwapHigh.md)
- [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostOomKillDetected.md</code></summary>

````markdown
# HostOomKillDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `increase(node_vmstat_oom_kill[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ядро VM убило процесс из-за нехватки памяти (глобальный OOM или OOM по лимиту cgroup контейнера).

## Влияние

- Упавший процесс перезапускается Docker (`restart: unless-stopped`), его данные в памяти потеряны.
- Если убит vmagent/VictoriaMetrics — пропуски в метриках.

## Диагностика

1. Кого убили:

```bash
# [VM]
dmesg -T | grep -iE 'out of memory|killed process' | tail -n 10
docker ps -a --filter status=exited --format 'table {{.Names}}\t{{.Status}}'
```

2. Был ли это лимит контейнера:

```bash
# [VM]
docker inspect --format '{{.Name}} OOMKilled={{.State.OOMKilled}}' $(docker ps -aq)
```

## Устранение

- OOM по лимиту контейнера — см. [ContainerOomKilled](ContainerOomKilled.md) и увеличьте `mem_limit`.
- Глобальный OOM — как [HostMemoryHigh](HostMemoryHigh.md).

## Связанные алерты

- [HostMemoryHigh](HostMemoryHigh.md)
- [ContainerOomKilled](ContainerOomKilled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostRebooted.md</code></summary>

````markdown
# HostRebooted

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | uptime VM меньше 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VM недавно загрузилась — плановая перезагрузка, сбой питания хоста или kernel panic.

## Влияние

- Короткий провал в метриках/логах; при внезапной перезагрузке — возможна потеря незаписанных данных.

## Диагностика

1. Причина и состояние стека:

```bash
# [VM]
last -x reboot | head -n 3
journalctl -b -1 -n 50 --no-pager   # хвост предыдущей загрузки
make status && make verify
```

## Устранение

- Стек поднимается сам (`restart: unless-stopped`, Docker `live-restore`). Если нет — `make up`.
- Неожиданная перезагрузка — проверьте хвост журнала прошлой загрузки на kernel panic / OOM.

## Связанные алерты

- [HostExporterDown](HostExporterDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostRootFilesystemReadOnly.md</code></summary>

````markdown
# HostRootFilesystemReadOnly

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_filesystem_readonly{mountpoint="/"} == 1` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Ядро перемонтировало корневую ФС только для чтения — так ext4 реагирует на ошибки ввода-вывода или повреждение (`errors=remount-ro`). Контейнеры и PostgreSQL перестают писать, хотя процессы живы.

## Влияние

- Записи в БД, логи, TSDB VictoriaMetrics и бэкапы падают с ошибками записи — тихо деградирует всё сразу.
- Частая причина в лаборатории — хост-диск переполнился и гипервизор приостановил запись VM.

## Диагностика

1. Причина в журнале ядра:

```bash
# [VM]
dmesg | grep -iE 'remount|I/O error|EXT4-fs error' | tail -n 20
journalctl -k -p err -b --no-pager | tail -n 20
```

2. Подтверждение и состояние диска:

```bash
# [VM]
findmnt -no OPTIONS /
sudo smartctl -H /dev/sda 2>/dev/null || echo 'SMART недоступен (виртуальный диск)'
```

3. На хосте: свободное место под образ диска VM (VirtualBox ставит VM на паузу и ломает запись при нехватке).

## Устранение

- Освободите место на хосте, если гипервизор упёрся в него.
- Перезагрузка VM с проверкой ФС: однократно добавьте параметр ядра `fsck.mode=force` (systemd-fsck) в меню GRUB.
- Повторяется — диск умирает: восстановление на новый диск из бэкапа вне VM (`make backup-offsite`, docs/adr/0012).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [BackupOffsiteTooOld](BackupOffsiteTooOld.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostSwapHigh.md</code></summary>

````markdown
# HostSwapHigh

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | swap занят > 50% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VM активно использует swap — оперативной памяти не хватает рабочему набору.

## Влияние

- Многократное замедление хранилищ (VictoriaMetrics/VictoriaLogs читают данные постранично).

## Диагностика

1. Интенсивность свопинга:

```bash
# [VM]
vmstat 1 5   # si/so > 0 постоянно — активный свопинг
free -h
sudo smem -s swap -r 2>/dev/null | head || true
```

## Устранение

- Как [HostMemoryHigh](HostMemoryHigh.md): уменьшите лимиты или добавьте RAM.
- После устранения нехватки памяти swap освободится сам (или `sudo swapoff -a && sudo swapon -a` при достаточной RAM).

## Связанные алерты

- [HostMemoryHigh](HostMemoryHigh.md)
- [HostDiskIOSaturation](HostDiskIOSaturation.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/HostSystemdUnitFailed.md</code></summary>

````markdown
# HostSystemdUnitFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-host.yml`, группа `obs-host` (vmalert, MetricsQL) |
| **Условие** | `node_systemd_unit_state{state="failed"} == 1` 5 минут (юниты из `--collector.systemd.unit-include`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Отслеживаемый systemd-юнит (docker, containerd, ssh, chrony, fail2ban, ufw, journald, obs-backup) в состоянии failed.

## Влияние

- Зависит от юнита: `obs-backup.service` — бэкап/проверка не прошли; `docker.service` — весь стек; `fail2ban` — нет защиты SSH.

## Диагностика

1. Причина:

```bash
# [VM]
systemctl status <имя> --no-pager
journalctl -u <имя> -n 100 --no-pager
```

2. Логи юнита есть и в VictoriaLogs: Logs Explorer → панель journald или запрос `{job="systemd-journal", unit="<имя>"}`.

## Устранение

- Устраните причину из логов и `sudo systemctl restart <имя>`.
- Для `obs-backup.service` — см. [BackupFailed](BackupFailed.md) и [BackupVerifyFailed](BackupVerifyFailed.md); статус сбросится при следующем успешном запуске (`sudo systemctl reset-failed obs-backup.service`).

## Связанные алерты

- [BackupFailed](BackupFailed.md)
- [BackupVerifyFailed](BackupVerifyFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/IcmpUnreachable.md</code></summary>

````markdown
# IcmpUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внутренняя ICMP-проба (`scope=internal`) не проходит 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет ответа на ping от внутреннего адреса (шлюз docker0 / VM). Обычно означает проблему сети Docker или правила ufw.

## Влияние

- Связность между контейнерами и хостом под вопросом — следом могут упасть scrape node_exporter и пробы.

## Диагностика

1. Проверка с VM и из контейнера blackbox:

```bash
# [VM]
ping -c 3 172.17.0.1
docker compose exec blackbox-exporter ping -c 3 host.docker.internal
sudo ufw status verbose | head -n 20
```

## Устранение

- `sudo systemctl restart docker` (Docker пересоздаст правила iptables).
- Проверьте, не включено ли блокирующее правило ufw для ICMP.

## Связанные алерты

- [TcpPortUnreachable](TcpPortUnreachable.md)
- [HostExporterDown](HostExporterDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/InternetEgressDown.md</code></summary>

````markdown
# InternetEgressDown

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | внешняя ICMP-проба (`scope=external`) не проходит 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Нет выхода в интернет из VM. В офлайн-режиме это ожидаемо.

## Влияние

- Не работают Telegram-уведомления, установка плагинов Grafana, `make pull`. Следствия подавлены inhibit-правилом.

## Диагностика

1. Маршрут по умолчанию и DNS:

```bash
# [VM]
ip route
ping -c 3 1.1.1.1
resolvectl status | head -n 20
```

## Устранение

- Включите NAT-адаптер VM или используйте `alerting_mode = "offline"`.

## Связанные алерты

- [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md)
- [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/LogsWatchdog.md</code></summary>

````markdown
# LogsWatchdog

| | |
|---|---|
| **Severity** | `none` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-watchdog` (vmalert-logs, LogsQL) |
| **Условие** | `* \| stats count()` — горит всегда (severity `none`, маршрут `blackhole`) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Heartbeat алертинга по логам: VictoriaLogs → vmalert-logs → Alertmanager. Пропал — не работает vmalert-logs или VictoriaLogs.

## Влияние

- Алерты по логам (SSH, всплески ошибок) не вычисляются.

## Диагностика

1. Проверка цепочки:

```bash
# [VM]
docker compose ps vmalert-logs victorialogs
docker compose logs --tail=50 vmalert-logs
make verify   # раздел 4/8
```

## Устранение

- Поднимите vmalert-logs/VictoriaLogs; ошибки правил — `make lint` (dryRun с `-rule.defaultRuleType=vlogs`).

## Связанные алерты

- [Watchdog](Watchdog.md)
- [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/MonitoringComponentDown.md</code></summary>

````markdown
# MonitoringComponentDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up == 0` для victoriametrics, vmalert, vmalert-logs, alertmanager, victorialogs, victoriatraces, grafana или alloy, 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Компонент самого стека наблюдаемости не отвечает на scrape. Метка `job` — какой именно.

## Влияние

- victoriametrics/vmalert — алерты по метрикам не вычисляются; alertmanager — уведомления не уходят; victorialogs/alloy — логи не собираются; victoriatraces — трейсы теряются; grafana — нет UI.

## Диагностика

1. Контейнер, healthcheck и логи:

```bash
# [VM]
docker compose ps <service>
docker compose logs --tail=100 <service>
make verify
```

## Устранение

- `docker compose up -d <service>`; ошибка конфигурации — `make lint`.
- Distroless-образы (victorialogs, victoriatraces) проверяются флагом `-healthcheck`; если healthcheck падает при работающем сервисе — README, Troubleshooting «healthcheck distroless».

## Связанные алерты

- [VMAgentDown](VMAgentDown.md)
- [Watchdog](Watchdog.md)
- [LogsWatchdog](LogsWatchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresDeadlocksDetected.md</code></summary>

````markdown
# PostgresDeadlocksDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `increase(pg_stat_database_deadlocks[10m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

PostgreSQL обнаружил взаимоблокировку и откатил одну из транзакций.

## Влияние

- Отдельные запросы завершаются ошибкой; при регулярности — признак ошибки в логике приложения.

## Диагностика

1. Детали из лога PostgreSQL (`log_lock_waits=on`):

```bash
# [VM]
docker compose logs postgres | grep -iA5 deadlock | tail -n 40
```

## Устранение

- Единый порядок захвата строк/таблиц в транзакциях приложения, короче транзакции.
- Демо-приложение не создаёт deadlock само — ищите ручные сессии `make psql`.

## Связанные алерты

- [PostgresHighRollbackRatio](PostgresHighRollbackRatio.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresDown.md</code></summary>

````markdown
# PostgresDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `pg_up == 0` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

postgres_exporter не может подключиться к базе `demo`: PostgreSQL остановлен, перегружен или отклоняет подключения.

## Влияние

- demo-app отвечает 503 на все запросы к БД; симптомные алерты приложения подавлены inhibit-правилом.

## Диагностика

1. Состояние и логи:

```bash
# [VM]
docker compose ps postgres
docker compose logs --tail=100 postgres
docker compose exec postgres pg_isready -U postgres -d demo
```

## Устранение

- Контейнер остановлен/упал — `docker compose up -d postgres`; при `PANIC`/повреждении — восстановление из бэкапа: `make restore BACKUP=<ts> ARGS="--only pg"`.
- Исчерпаны подключения — [PostgresTooManyConnections](PostgresTooManyConnections.md).
- Нет места на диске — [HostDiskSpaceLow](HostDiskSpaceLow.md).

## Связанные алерты

- [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md)
- [PostgresTooManyConnections](PostgresTooManyConnections.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresExporterDown.md</code></summary>

````markdown
# PostgresExporterDown

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `up{job="postgres"} == 0` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не может забрать метрики postgres_exporter. Сам PostgreSQL при этом может работать.

## Влияние

- Нет метрик БД — алерты `Postgres*` не вычисляются.

## Диагностика

1. Контейнер и подключение экспортера:

```bash
# [VM]
docker compose ps postgres-exporter
docker compose logs --tail=100 postgres-exporter
```

## Устранение

- Ошибка аутентификации — пароль роли `postgres_exporter` создаётся при инициализации тома pg_data (`app/initdb/10-roles.sh`); при пересозданном секрете и старом томе синхронизируйте пароль: `make psql` → `ALTER ROLE postgres_exporter PASSWORD '<значение .generated/secrets/pg_exporter_password>';`.
- Контейнер остановлен — `docker compose up -d postgres-exporter`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresHighRollbackRatio.md</code></summary>

````markdown
# PostgresHighRollbackRatio

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | доля откатов транзакций в БД `demo` > 10% 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Приложение часто откатывает транзакции — ошибки запросов, конфликты или отменённые операции.

## Влияние

- Косвенный признак ошибок приложения и лишней нагрузки на БД.

## Диагностика

1. Logs Explorer: `{service="demo-app"} "database error"` — какие операции падают.

2. Ошибки на стороне PostgreSQL:

```bash
# [VM]
docker compose logs postgres | grep -E 'ERROR|FATAL' | tail -n 20
```

## Устранение

- Исправить причину ошибок из логов; во время `make chaos-*` — ожидаемо.

## Связанные алерты

- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [PostgresDeadlocksDetected](PostgresDeadlocksDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresLongRunningTransaction.md</code></summary>

````markdown
# PostgresLongRunningTransaction

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | `pg_stat_activity_max_tx_duration > 300` 2 минуты |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

В базе `demo` есть транзакция дольше 5 минут. Метрика `pg_stat_activity_max_tx_duration` зависит от версии postgres_exporter (см. README: возможная проверка при первом запуске).

## Влияние

- Держит блокировки и мешает autovacuum (раздувание таблиц).

## Диагностика

1. Найти виновника:

```bash
# [VM]
make psql
SELECT pid, now() - xact_start AS dur, state, query FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY dur DESC LIMIT 5;
```

## Устранение

- Завершите сессию: `SELECT pg_cancel_backend(<pid>);` (или `pg_terminate_backend`).
- Забытая интерактивная сессия `make psql` с `BEGIN` — закройте её.

## Связанные алерты

- [PostgresTooManyConnections](PostgresTooManyConnections.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresLowCacheHitRatio.md</code></summary>

````markdown
# PostgresLowCacheHitRatio

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | cache hit ratio БД `demo` < 90% при заметной нагрузке, 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Большая доля чтений идёт с диска, а не из `shared_buffers` (128MB).

## Влияние

- Рост задержек запросов к БД и IO на VM.

## Диагностика

1. Demo App RED → «PostgreSQL»: cache hit ratio и `app_db_query_duration_seconds`.

2. Медленные запросы (`log_min_duration_statement=500`):

```bash
# [VM]
docker compose logs postgres | grep -i 'duration:' | tail -n 20
```

## Устранение

- Увеличьте `shared_buffers` в command сервиса postgres (и `mem_limit`), `make up`.
- Для стенда обычно временно: после перезапуска кэш прогревается за минуты.

## Связанные алерты

- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/PostgresTooManyConnections.md</code></summary>

````markdown
# PostgresTooManyConnections

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-postgres.yml`, группа `obs-postgres` (vmalert, MetricsQL) |
| **Условие** | подключений > 80% `max_connections` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Пул подключений PostgreSQL близок к исчерпанию (`max_connections=100`).

## Влияние

- Новые подключения получат `too many clients` — ошибки 503 в приложении.

## Диагностика

1. Кто держит подключения:

```bash
# [VM]
make psql
-- в psql:
SELECT usename, application_name, state, count(*) FROM pg_stat_activity GROUP BY 1,2,3 ORDER BY 4 DESC;
```

## Устранение

- demo-app держит не больше 10 подключений (`AsyncConnectionPool max_size=10`) на реплику — при `--scale demo-app=N` их N×10.
- Повисшие `idle in transaction` — завершите: `SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE state = 'idle in transaction' AND now() - state_change > interval '5 min';`.

## Связанные алерты

- [PostgresDown](PostgresDown.md)
- [PostgresLongRunningTransaction](PostgresLongRunningTransaction.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ProbeSlow.md</code></summary>

````markdown
# ProbeSlow

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | средняя длительность HTTPS-пробы > 1 с за 5 минут, 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Edge отвечает медленно: upstream долго обрабатывает запрос или nginx ограничивает скорость.

## Влияние

- Медленные UI/API.

## Диагностика

1. Logs Explorer: `{service="nginx"}` — поля `request_time`, `upstream_response_time` для `http_host` из метки `instance`.

2. Нагрузка VM:

```bash
# [VM]
uptime
docker stats --no-stream
```

## Устранение

- Медленный upstream — смотрите соответствующий сервис; для demo-app — [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md).

## Связанные алерты

- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)
- [HostHighLoad](HostHighLoad.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/README.md</code></summary>

```markdown
# Runbooks — индекс

Один файл на алерт: `docs/runbooks/<ИмяАлерта>.md`. Каждое правило vmalert/vmalert-logs
содержит аннотацию `runbook_url: "{{ $externalURL }}/runbooks/<ИмяАлерта>.md"`;
`-external.url` обоих vmalert — `https://grafana.<LAB_DOMAIN>`, а nginx отдаёт этот каталог
по адресу `https://grafana.<LAB_DOMAIN>/runbooks/` (как текст, без рендера; тот же IP allowlist, что
у Grafana). Ссылка «Runbook» есть в сообщениях Telegram и письмах Mailpit.

Соответствие «алерт ↔ runbook» проверяет `scripts/readme-sync.sh` (таблица в чеклисте README):
новый алерт без runbook получит отметку ⚠️.

**Структура каждого runbook:** severity и условие → что это значит → влияние →
диагностика (команды с пометкой `[VM]`/`[HOST]`) → устранение → связанные алерты.

## Хост VM и бэкапы

Правила: `configs/vmalert/rules/alerts-host.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [BackupFailed](BackupFailed.md) | warning | `obs_backup_last_status == 0` (textfile collector) |
| [BackupOffsiteTooOld](BackupOffsiteTooOld.md) | warning | `time() - obs_backup_offsite_newest_backup_timestamp_seconds > 50 * 3600` 1 час (отметку ставит `scripts/backup-offsite.sh`) |
| [BackupTooOld](BackupTooOld.md) | warning | последний успешный бэкап старше 26 часов |
| [BackupVerifyFailed](BackupVerifyFailed.md) | warning | `obs_backup_verify_last_status == 0` (пишет `scripts/backup-verify.sh`) |
| [HostClockNotSynchronising](HostClockNotSynchronising.md) | warning | `node_timex_sync_status == 0` и `maxerror >= 16 s`, 10 минут |
| [HostClockSkew](HostClockSkew.md) | warning | \|смещение NTP\| > 50 мс и не уменьшается, 10 минут |
| [HostDiskIOSaturation](HostDiskIOSaturation.md) | warning | `rate(node_disk_io_time_seconds_total[5m]) > 0.9` 15 минут |
| [HostDiskSpaceLow](HostDiskSpaceLow.md) | warning, critical | свободно меньше 15% (warning, 5m) или 5% (critical, 2m) на записываемой ФС |
| [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md) | warning | `predict_linear(avail[6h], 24h) < 0` при свободных < 40%, 30 минут |
| [HostExporterDown](HostExporterDown.md) | critical | `up{job="node"} == 0` 2 минуты |
| [HostHighCpuUsage](HostHighCpuUsage.md) | warning | `instance:node_cpu_utilisation:ratio > 0.85` 5 минут |
| [HostHighLoad](HostHighLoad.md) | warning | `node_load5 / число vCPU > 2` 10 минут |
| [HostInodesLow](HostInodesLow.md) | warning | свободных inodes < 10% 5 минут (кроме tmpfs/overlay/squashfs и read-only ФС) |
| [HostMemoryHigh](HostMemoryHigh.md) | warning, critical | доступной памяти меньше 10% (warning, 5m) или 3% (critical, 2m) |
| [HostOomKillDetected](HostOomKillDetected.md) | warning | `increase(node_vmstat_oom_kill[10m]) > 0` |
| [HostRebooted](HostRebooted.md) | info | uptime VM меньше 10 минут (info) |
| [HostRootFilesystemReadOnly](HostRootFilesystemReadOnly.md) | critical | `node_filesystem_readonly{mountpoint="/"} == 1` 1 минуту |
| [HostSwapHigh](HostSwapHigh.md) | warning | swap занят > 50% 15 минут |
| [HostSystemdUnitFailed](HostSystemdUnitFailed.md) | warning | `node_systemd_unit_state{state="failed"} == 1` 5 минут (юниты из `--collector.systemd.unit-include`) |

## Контейнеры

Правила: `configs/vmalert/rules/alerts-containers.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ContainerCpuThrottlingHigh](ContainerCpuThrottlingHigh.md) | warning | доля периодов CFS с троттлингом > 50% 15 минут |
| [ContainerMemoryNearLimit](ContainerMemoryNearLimit.md) | warning | `service:container_memory_limit:ratio > 0.90` 5 минут |
| [ContainerOomKilled](ContainerOomKilled.md) | warning | `increase(container_oom_events_total[10m]) > 0` |
| [ContainerRestartLoop](ContainerRestartLoop.md) | warning | `changes(container_start_time_seconds[15m]) > 2` |

## PostgreSQL

Правила: `configs/vmalert/rules/alerts-postgres.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [PostgresDeadlocksDetected](PostgresDeadlocksDetected.md) | warning | `increase(pg_stat_database_deadlocks[10m]) > 0` |
| [PostgresDown](PostgresDown.md) | critical | `pg_up == 0` 1 минуту |
| [PostgresExporterDown](PostgresExporterDown.md) | warning | `up{job="postgres"} == 0` 2 минуты |
| [PostgresHighRollbackRatio](PostgresHighRollbackRatio.md) | warning | доля откатов транзакций в БД `demo` > 10% 10 минут |
| [PostgresLongRunningTransaction](PostgresLongRunningTransaction.md) | warning | `pg_stat_activity_max_tx_duration > 300` 2 минуты |
| [PostgresLowCacheHitRatio](PostgresLowCacheHitRatio.md) | warning | cache hit ratio БД `demo` < 90% при заметной нагрузке, 15 минут |
| [PostgresTooManyConnections](PostgresTooManyConnections.md) | warning | подключений > 80% `max_connections` 5 минут |

## Демо-приложение (симптомы)

Правила: `configs/vmalert/rules/alerts-app.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [DemoAppDbUnhealthy](DemoAppDbUnhealthy.md) | critical | `max(app_db_up) == 0` 1 минуту |
| [DemoAppDown](DemoAppDown.md) | critical | нет ни одной живой цели `job="demo-app"` 1 минуту (`or vector(0)` ловит пропажу из DNS SD) |
| [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md) | warning, critical | доля 5xx > 5% (warning) или > 20% (critical) за 5 минут, 2 минуты |
| [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md) | warning, critical | p95 задержки > 0.5 с (warning) или > 1.5 с (critical) 5 минут |
| [DemoAppNoTraffic](DemoAppNoTraffic.md) | info | `job:http_requests:rate5m == 0` 10 минут (info) |

## SLO и error budget

Правила: `configs/vmalert/rules/slo-demo-app.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md) | critical | burn rate > 14.4 в окнах 1h и 5m или > 6 в окнах 6h и 30m, 2 минуты |
| [SLOErrorBudgetBurnTicket](SLOErrorBudgetBurnTicket.md) | warning | burn rate > 3 в окнах 1d и 2h или > 1 в окнах 3d и 6h, 15 минут |

## Синтетика, edge, TLS

Правила: `configs/vmalert/rules/alerts-blackbox.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [DnsProbeFailed](DnsProbeFailed.md) | warning | DNS-проба встроенного DNS Docker (127.0.0.11) не проходит 5 минут |
| [EndpointDown](EndpointDown.md) | critical | HTTPS-проба blackbox через nginx (`https_2xx` / `https_401`) не проходит 2 минуты |
| [ExternalDnsProbeFailed](ExternalDnsProbeFailed.md) | info | внешний DNS не резолвит `api.telegram.org` 10 минут (info) |
| [ExternalEndpointUnreachable](ExternalEndpointUnreachable.md) | warning | проба `https://api.telegram.org` из VM не проходит 10 минут |
| [IcmpUnreachable](IcmpUnreachable.md) | warning | внутренняя ICMP-проба (`scope=internal`) не проходит 2 минуты |
| [InternetEgressDown](InternetEgressDown.md) | info | внешняя ICMP-проба (`scope=external`) не проходит 10 минут (info) |
| [ProbeSlow](ProbeSlow.md) | info | средняя длительность HTTPS-пробы > 1 с за 5 минут, 10 минут (info) |
| [TcpPortUnreachable](TcpPortUnreachable.md) | warning | TCP-проба `blackbox-tcp` не проходит 2 минуты (цели — `configs/vmagent/targets/blackbox-tcp.yml`) |
| [TlsCertExpiringSoon](TlsCertExpiringSoon.md) | warning, critical | до истечения серверного сертификата edge < 30 дней (warning) или < 7 дней (critical) |

## Self-monitoring стека (метрики, логи, трейсы, алертинг)

Правила: `configs/vmalert/rules/alerts-selfmon.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [AlertCoverageBelowThreshold](AlertCoverageBelowThreshold.md) | info | `obs_alert_coverage_ratio{level="unit"} < obs_alert_coverage_min_ratio` (textfile, пишет `make up`) |
| [AlertmanagerConfigReloadFailed](AlertmanagerConfigReloadFailed.md) | warning | `alertmanager_config_last_reload_successful == 0` 1 минуту |
| [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md) | warning | `rate(alertmanager_notifications_failed_total[5m]) > 0` 5 минут (метка `integration`) |
| [AlloyLogsDropped](AlloyLogsDropped.md) | warning | `rate(loki_write_dropped_entries_total[5m]) > 0` 5 минут |
| [AlloyTracesExportFailing](AlloyTracesExportFailing.md) | warning | `rate(otelcol_exporter_send_failed_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| [AlloyTracesRefused](AlloyTracesRefused.md) | warning | `rate(otelcol_receiver_refused_spans_total{job="alloy"}[5m]) > 0` 10 минут |
| [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md) | warning | `obs_deadman_configured == 1 and obs_deadman_ping_ok == 0` 10 минут (пишет `scripts/deadman-ping.sh`) |
| [DetectionLatencyBudgetExceeded](DetectionLatencyBudgetExceeded.md) | warning | последний замер `obs_detection_latency_seconds{stage="notified"}` сценария больше `obs_detection_budget_seconds` (метки `scenario`, `alert`) |
| [DetectionScenarioMissed](DetectionScenarioMissed.md) | warning | `obs_detection_detected == 0` у последнего прогона сценария (метки `scenario`, `alert`) |
| [ExporterDown](ExporterDown.md) | warning | `up == 0` для cadvisor или blackbox-exporter, 3 минуты |
| [MonitoringComponentDown](MonitoringComponentDown.md) | critical | `up == 0` для victoriametrics, vmalert, vmalert-logs, alertmanager, victorialogs, victoriatraces, grafana или alloy, 2 минуты |
| [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md) | warning | `max_over_time(scrape_series_limit_samples_dropped[5m]) > 0` 1 минуту (метки `job`, `instance`, `service`) |
| [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md) | info | `scrape_series_current / scrape_series_limit > 0.8` 15 минут, если ряды ещё не отбрасываются |
| [VMAgentDown](VMAgentDown.md) | critical | `up{job="vmagent-watchdog"} == 0` 2 минуты (независимый scraper VictoriaMetrics) |
| [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md) | critical | `increase(vm_persistentqueue_bytes_dropped_total[5m]) > 0` |
| [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md) | warning | в дисковом буфере vmagent > 10 МБ неотправленных данных, 10 минут |
| [VMAgentScrapeErrors](VMAgentScrapeErrors.md) | info | ошибки scrape у vmagent 10 минут (info) |
| [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md) | warning | рост `vmagent_hourly_series_limit_rows_dropped_total` или `vmagent_daily_series_limit_rows_dropped_total` за 5 минут |
| [VMAgentSeriesLimitNearlyReached](VMAgentSeriesLimitNearlyReached.md) | info | занято больше 80% часового или суточного лимита уникальных рядов vmagent 15 минут (метка `window`: `1h` или `24h`) |
| [VMAlertConfigReloadFailed](VMAlertConfigReloadFailed.md) | warning | `vmalert_config_last_reload_successful != 1` 1 минуту |
| [VMAlertNotifierErrors](VMAlertNotifierErrors.md) | critical | ошибки отправки алертов vmalert/vmalert-logs в Alertmanager, 5 минут |
| [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md) | warning | ошибки вычисления правил vmalert или vmalert-logs за 5 минут, 5 минут |
| [VMComponentErrorLogs](VMComponentErrorLogs.md) | warning | `increase(vm_log_messages_total{level="error"}[5m]) > 0` 5 минут |
| [VictoriaLogsIngestionStalled](VictoriaLogsIngestionStalled.md) | warning | `rate(vl_rows_ingested_total[10m]) == 0` 10 минут |
| [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md) | warning | `vm_free_disk_space_bytes < 2 GiB` 5 минут |
| [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md) | warning | доля новых рядов среди вставляемых строк > 10% 15 минут |
| [VictoriaMetricsRowsIgnored](VictoriaMetricsRowsIgnored.md) | warning | `increase(vm_rows_ignored_total[5m]) > 0` 5 минут (метка `reason`) |
| [Watchdog](Watchdog.md) | none | `vector(1)` — горит всегда (severity `none`, маршрут `blackhole`) |

## Алерты по логам (vmalert-logs, LogsQL)

Правила: `configs/vmalert/rules-logs/logs-alerts.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ContainerFatalLogs](ContainerFatalLogs.md) | warning | в логах контейнера есть записи уровня fatal/panic (за минуту) |
| [DemoAppErrorLogBurst](DemoAppErrorLogBurst.md) | warning | ≥ 30 записей уровня error от demo-app за минуту, 2 минуты |
| [EdgeBasicAuthBruteForce](EdgeBasicAuthBruteForce.md) | warning | ≥ 20 ответов nginx с кодом 401 для одного `remote_addr` за 2 минуты |
| [EdgeHttp5xxLogBurst](EdgeHttp5xxLogBurst.md) | warning | ≥ 30 ответов nginx с кодом ≥ 500 за минуту для одного `http_host`, 2 минуты |
| [LogsWatchdog](LogsWatchdog.md) | none | `* \| stats count()` — горит всегда (severity `none`, маршрут `blackhole`) |
| [SSHBruteForceDetected](SSHBruteForceDetected.md) | warning | ≥ 10 сообщений `Invalid user` / `Failed password` / `Failed publickey` от одного IP за 2 минуты (журнал `ssh.service`) |
| [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md) | warning | успешный вход SSH (`Accepted`) с IPv4 вне 10/8, 172.16/12, 192.168/16, 127/8 и 100.64/10 (CGNAT, Tailscale) за 2 минуты |
| [SudoAuthFailure](SudoAuthFailure.md) | warning | хоть одна строка sudo с `incorrect password attempt`, `NOT in sudoers` или `authentication failure` за 2 минуты |

## Тестовые

Правила: `configs/vmalert/rules/alerts-chaos.yml`

| Алерт | Severity | Условие |
|-------|----------|---------|
| [ChaosE2ETest](ChaosE2ETest.md) | warning | ряд `obs_chaos_e2e_trigger{test_id}` > 0 (записывает `scripts/chaos-test.sh alert-e2e`) |

## Как добавить runbook для нового алерта

1. Добавьте в правило аннотацию `runbook_url: "{{ $externalURL }}/runbooks/<ИмяАлерта>.md"`.
2. Создайте `docs/runbooks/<ИмяАлерта>.md` по структуре выше (любой существующий файл — образец).
3. Добавьте строку в этот индекс, выполните `./scripts/readme-sync.sh` и `make test`
   (если правило покрыто unit-тестом, ожидаемые аннотации в `tests/vmalert/` тоже обновите).
```

</details>

<details>
<summary><code>docs/runbooks/SLOErrorBudgetBurnPage.md</code></summary>

````markdown
# SLOErrorBudgetBurnPage

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/slo-demo-app.yml`, группа `obs-slo-alerts` (vmalert, MetricsQL) |
| **Условие** | burn rate > 14.4 в окнах 1h и 5m или > 6 в окнах 6h и 30m, 2 минуты |
| **Дашборд** | Demo App — SLO & error budget — `https://grafana.<LAB_DOMAIN>/d/obs-demo-slo` |

## Что это значит

Бюджет ошибок SLO Items API (`demo-app-availability`: 99.5% без 5xx; `demo-app-latency`: 99% быстрее 250 мс) сгорает так быстро, что при сохранении темпа закончится за часы-дни. Метка `slo` показывает, какой SLO. Это главный «пейджинговый» алерт приложения: он про пользователей, а не про отдельные метрики.

## Влияние

- Пользователи массово получают ошибки или медленные ответы прямо сейчас.
- 2% месячного бюджета уходит за час (порог 14.4) — промедление дорого.

## Диагностика

1. Дашборд Demo App SLO: какой SLO горит, в каких окнах burn rate выше порога, сколько бюджета осталось.

2. Demo App RED: маршрут и тип проблемы (5xx или задержка); симптомные алерты [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md) / [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md) обычно горят параллельно.

3. Logs Explorer `{service="demo-app"} detected_level:=error` → поле `trace_id` → трейс: БД или код.

4. Chaos-сценарий (`make chaos-slo` вызывает этот алерт намеренно):

```bash
# [VM]
make chaos-status
```

## Устранение

- Остановить источник ошибок: `make chaos-reset`, откат версии, восстановление БД.
- После устранения алерт гаснет быстро благодаря короткому окну (5m/30m), даже если длинное окно ещё «помнит» всплеск.
- Разбор: сколько бюджета потрачено (дашборд SLO) — при исчерпании бюджета по политике SLO заморозьте рискованные изменения до восстановления.

## Связанные алерты

- [SLOErrorBudgetBurnTicket](SLOErrorBudgetBurnTicket.md)
- [DemoAppHigh5xxRate](DemoAppHigh5xxRate.md)
- [DemoAppHighLatencyP95](DemoAppHighLatencyP95.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/SLOErrorBudgetBurnTicket.md</code></summary>

```markdown
# SLOErrorBudgetBurnTicket

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/slo-demo-app.yml`, группа `obs-slo-alerts` (vmalert, MetricsQL) |
| **Условие** | burn rate > 3 в окнах 1d и 2h или > 1 в окнах 3d и 6h, 15 минут |
| **Дашборд** | Demo App — SLO & error budget — `https://grafana.<LAB_DOMAIN>/d/obs-demo-slo` |

## Что это значит

Медленное, но устойчивое сжигание бюджета ошибок: до конца 30-дневного окна бюджета не хватит. Не требует ночного подъёма — заведите задачу.

## Влияние

- Постоянная доля ошибок/задержек выше допустимой по SLO.

## Диагностика

1. Дашборд Demo App SLO → «Burn rate: 1h / 6h / 3d» и остаток бюджета.

2. Demo App RED → какие маршруты дают фоновые ошибки/задержки.

## Устранение

- Исправить системную причину (медленный запрос, нехватка ресурсов, частые ошибки зависимости).
- Если SLO нереалистичен для стенда — пересмотрите цель в `configs/vmalert/rules/slo-demo-app.yml` осознанно, а не порог алерта.

## Связанные алерты

- [SLOErrorBudgetBurnPage](SLOErrorBudgetBurnPage.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/SSHBruteForceDetected.md</code></summary>

````markdown
# SSHBruteForceDetected

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | ≥ 10 сообщений `Invalid user` / `Failed password` / `Failed publickey` от одного IP за 2 минуты (журнал `ssh.service`) |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: кто-то перебирает пользователей или ключи SSH. IP источника — в метке `ip`. Метрик об этом нет вовсе — такие события видны только в логах.

## Влияние

- Риск компрометации при слабых учётных данных (на стенде вход только по ключу, `AllowGroups sshusers`).

## Диагностика

1. Logs Explorer → панель journald или запрос LogsQL: `{unit="ssh.service"} "Invalid user" | extract "from <ip> port " | stats by (ip) count()`.

2. fail2ban уже заблокировал адрес?

```bash
# [VM]
sudo fail2ban-client status sshd
journalctl -u ssh -n 30 --no-pager
```

## Устранение

- fail2ban банит после 5 попыток за 10 минут на 1 час (`scripts/vm-bootstrap.sh`); `127.0.0.1` в исключениях — поэтому учебный `make chaos-ssh` безопасен.
- Внешний источник — ограничьте SSH на уровне сети (только host-only адаптер) или правилом ufw.
- Ручная блокировка: `sudo fail2ban-client set sshd banip <ip>`.

## Связанные алерты

- [HostSystemdUnitFailed](HostSystemdUnitFailed.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/SSHLoginFromPublicAddress.md</code></summary>

````markdown
# SSHLoginFromPublicAddress

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | успешный вход SSH (`Accepted`) с IPv4 вне 10/8, 172.16/12, 192.168/16, 127/8 и 100.64/10 (CGNAT, Tailscale) за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: кто-то вошёл по SSH с публичного адреса. Стенд живёт в host-only сети, `make` с хоста ходит из частной сети — такой вход либо сознательный проброс порта, либо скомпрометированный ключ.

## Влияние

- Если вход не ваш — у злоумышленника shell на VM с правами пользователя из `sshusers` (и docker-группой — это root на VM).

## Диагностика

1. Кто и откуда вошёл:

```bash
# [VM]
journalctl -u ssh --since '-1h' --no-pager | grep Accepted
last -i | head -n 10
who
```

2. Logs Explorer: `{unit="ssh.service"} "Accepted" | extract "from <ip> port " | stats by (ip) count()`.

3. Какие ключи разрешены:

```bash
# [VM]
cat ~/.ssh/authorized_keys
sudo grep -E '^(AllowGroups|PasswordAuthentication|PermitRootLogin)' /etc/ssh/sshd_config.d/*.conf
```

## Устранение

- Вход ваш (VPN без CGNAT, проброс порта на роутере) — добавьте свою сеть в исключения выражения алерта или закройте проброс.
- Вход не ваш — немедленно: `sudo fail2ban-client set sshd banip <ip>`, удалите чужой ключ из `authorized_keys`, смените свой ключ, проверьте `docker ps` и crontab на посторонние задачи; надёжнее — пересоздать VM из бэкапа.
- IPv6-входы выражение не проверяет (сеть стенда — IPv4); если VM получила публичный IPv6 — закройте SSH для него в ufw.

## Связанные алерты

- [SSHBruteForceDetected](SSHBruteForceDetected.md)
- [SudoAuthFailure](SudoAuthFailure.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ScrapeTargetSeriesLimitExceeded.md</code></summary>

````markdown
# ScrapeTargetSeriesLimitExceeded

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | `max_over_time(scrape_series_limit_samples_dropped[5m]) > 0` 1 минуту (метки `job`, `instance`, `service`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Target отдаёт больше уникальных рядов, чем разрешает `series_limit` (demo-app — 2000, остальные — `VMAGENT_SERIES_LIMIT_PER_TARGET`, 20000). vmagent продолжает собирать уже известные ряды, а **новые ряды этого target отбрасывает** до суточного сброса лимитера. Так лимит превращает «взрыв кардинальности» в контролируемую потерю части рядов одного источника вместо деградации всей VictoriaMetrics.

## Влияние

- Новые метрики/значения меток этого target не сохраняются: графики по ним пустые, алерты по ним молчат.
- Остальные цели и уже существующие ряды target не затронуты.

## Диагностика

1. VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`), фильтр `{job="<job>"}`: какая метрика и какая метка дают больше всего рядов.

2. Топ метрик прямо из ответа target (пример — demo-app):

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS http://demo-app:8000/metrics \
  | grep -v '^#' | sed 's/[{ ].*//' | sort | uniq -c | sort -rn | head
```

3. Сколько рядов отдаёт target сейчас и какой у него лимит (Grafana Explore):

```promql
scrape_series_current{job="demo-app"}
scrape_series_limit{job="demo-app"}
```

4. Если идёт сценарий `make chaos-cardinality` — это ожидаемая реакция (метрика `app_chaos_cardinality_series`).

## Устранение

- Исправьте источник: в метках только ограниченные значения (шаблон маршрута, класс статуса), никаких id запросов, пользователей, timestamp.
- Временно отрежьте лишнюю метку: `metric_relabel_configs` (labeldrop или drop по `__name__`) в `configs/vmagent/vmagent.yml`, затем `make lint && make sync && make reload`.
- Лимитер держит уже принятые ряды до суточного сброса; после исправления сбросьте его перезапуском vmagent: `make restart SERVICE=vmagent` (дисковый буфер сохраняется).
- Поднимать `series_limit` — только осознанно, если рост рядов легитимен (больше реплик, новых маршрутов).

## Связанные алерты

- [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md)
- [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/ScrapeTargetSeriesNearLimit.md</code></summary>

```markdown
# ScrapeTargetSeriesNearLimit

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | `scrape_series_current / scrape_series_limit > 0.8` 15 минут, если ряды ещё не отбрасываются |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Target использует больше 80% своего лимита уникальных рядов за сутки. Предупреждение заранее: когда лимит кончится, новые ряды target перестанут сохраняться ([ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)).

## Влияние

- Пока нет: данные сохраняются полностью.

## Диагностика

1. Динамика `scrape_series_current{job="<job>"}` за сутки в Grafana Explore: плавный рост (новые маршруты, реплики) или скачок (метка с уникальными значениями).

2. VMUI → Cardinality explorer с фильтром по job — какая метрика растёт.

## Устранение

- Скачок — найдите и уберите метку с уникальными значениями (см. ScrapeTargetSeriesLimitExceeded).
- Легитимный рост — увеличьте `series_limit` у job в `configs/vmagent/vmagent.yml` (или `vmagent_series_limit_per_target` в terraform.tfvars) и `make reload` / `make apply && make up`.

## Связанные алерты

- [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/SudoAuthFailure.md</code></summary>

````markdown
# SudoAuthFailure

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules-logs/logs-alerts.yml`, группа `obs-logs-security` (vmalert-logs, LogsQL) |
| **Условие** | хоть одна строка sudo с `incorrect password attempt`, `NOT in sudoers` или `authentication failure` за 2 минуты |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

Алерт по ЛОГАМ: попытка повышения привилегий не удалась — неверный пароль sudo или пользователь не в sudoers. Удачный sudo — норма (`make backup-timer-install` и др.) и алерта не вызывает.

## Влияние

- Если это не вы — кто-то с доступом к shell пытается стать root.

## Диагностика

1. Кто, откуда и что пытался выполнить:

```bash
# [VM]
journalctl -t sudo --since '-1h' --no-pager | tail -n 20
last -i | head -n 10
```

2. Logs Explorer: `{syslog_identifier="sudo"} ("incorrect password attempt" or "NOT in sudoers")`.

## Устранение

- Опечатка в пароле — алерт снимется сам через 2 минуты.
- Пользователь не ваш или вход не ваш — см. [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md): блокировка адреса, ревизия ключей, лучше — пересоздание VM.

## Связанные алерты

- [SSHLoginFromPublicAddress](SSHLoginFromPublicAddress.md)
- [SSHBruteForceDetected](SSHBruteForceDetected.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/TcpPortUnreachable.md</code></summary>

````markdown
# TcpPortUnreachable

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | TCP-проба `blackbox-tcp` не проходит 2 минуты (цели — `configs/vmagent/targets/blackbox-tcp.yml`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Не устанавливается TCP-соединение с сервисом (например, PostgreSQL 5432 или SSH VM).

## Влияние

- Сервис по этому порту недоступен для клиентов в сети стенда.

## Диагностика

1. Сервис и порт:

```bash
# [VM]
docker compose ps
sudo ufw status
ss -ltn
```

## Устранение

- Поднимите сервис; проверьте, что цель в targets-файле актуальна (файл перечитывается каждые 30 с).

## Связанные алерты

- [IcmpUnreachable](IcmpUnreachable.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/TlsCertExpiringSoon.md</code></summary>

````markdown
# TlsCertExpiringSoon

| | |
|---|---|
| **Severity** | `warning`, `critical` |
| **Правило** | `configs/vmalert/rules/alerts-blackbox.yml`, группа `obs-blackbox` (vmalert, MetricsQL) |
| **Условие** | до истечения серверного сертификата edge < 30 дней (warning) или < 7 дней (critical) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Сертификат nginx (выпущен Terraform от локального CA) скоро истечёт. Terraform перевыпускает его автоматически при `make apply`, если осталось меньше `cert_early_renewal_days`.

## Влияние

- После истечения браузеры и blackbox получат ошибку TLS — все UI недоступны.

## Диагностика

1. Срок действия:

```bash
# [HOST]
openssl s_client -connect grafana.<LAB_DOMAIN>:443 -servername grafana.<LAB_DOMAIN> </dev/null 2>/dev/null | openssl x509 -noout -dates
```

## Устранение

- `make apply` (перевыпуск по early_renewal) или принудительно `make rotate-certs` — новый ключ и сертификат, передача на VM и перезапуск nginx.
- CA не меняется — переустанавливать доверие на хосте не нужно.

## Связанные алерты

- [EndpointDown](EndpointDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAgentDown.md</code></summary>

````markdown
# VMAgentDown

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-targets` (vmalert, MetricsQL) |
| **Условие** | `up{job="vmagent-watchdog"} == 0` 2 минуты (независимый scraper VictoriaMetrics) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не отвечает. Его собственные метрики в этот момент не собираются вообще, поэтому сторожем служит встроенный scraper VictoriaMetrics (`configs/victoriametrics/scrape.yml`).

## Влияние

- Сбор ВСЕХ метрик остановлен: дашборды застывают, алерты по метрикам перестают обновляться (кроме этого и Watchdog).

## Диагностика

1. Контейнер и логи:

```bash
# [VM]
docker compose ps vmagent
docker compose logs --tail=100 vmagent
```

## Устранение

- Ошибка в `configs/vmagent/vmagent.yml` после правки — `make lint`, исправить, `make sync && docker compose up -d vmagent`.
- OOM — увеличьте `mem_limit` vmagent. После старта vmagent досылает буфер с диска (`-remoteWrite.tmpDataPath`).

## Связанные алерты

- [MonitoringComponentDown](MonitoringComponentDown.md)
- [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAgentPersistentQueueDropping.md</code></summary>

````markdown
# VMAgentPersistentQueueDropping

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_persistentqueue_bytes_dropped_total[5m]) > 0` |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Дисковый буфер vmagent переполнен (`VMAGENT_MAX_DISK_USAGE`) — старые данные отбрасываются.

## Влияние

- Безвозвратная потеря метрик за период недоступности VictoriaMetrics.

## Диагностика

1. Почему VictoriaMetrics не принимает данные:

```bash
# [VM]
docker compose ps victoriametrics
docker compose logs --tail=100 victoriametrics
```

## Устранение

- Срочно восстановить VictoriaMetrics; затем при необходимости поднять `vmagent_max_disk_usage`.

## Связанные алерты

- [VMAgentRemoteWriteBacklog](VMAgentRemoteWriteBacklog.md)
- [VictoriaMetricsDiskLow](VictoriaMetricsDiskLow.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAgentRemoteWriteBacklog.md</code></summary>

````markdown
# VMAgentRemoteWriteBacklog

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | в дисковом буфере vmagent > 10 МБ неотправленных данных, 10 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

vmagent не успевает отправить данные в VictoriaMetrics и копит их на диске (`/vmagentdata`).

## Влияние

- Метрики приходят с задержкой; при переполнении буфера — потеря данных ([VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)).

## Диагностика

1. Состояние VictoriaMetrics и ошибки remote write:

```bash
# [VM]
docker compose ps victoriametrics
docker compose logs --tail=50 vmagent | grep -i remote
```

## Устранение

- Восстановите VictoriaMetrics — после этого буфер досылается автоматически.
- При долгом простое увеличьте `vmagent_max_disk_usage`.

## Связанные алерты

- [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAgentScrapeErrors.md</code></summary>

````markdown
# VMAgentScrapeErrors

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | ошибки scrape у vmagent 10 минут (info) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Часть целей отвечает с ошибками (таймаут, connection refused, неверный формат).

## Влияние

- Пропуски метрик конкретных целей; если цель недоступна совсем — сработает свой `*Down`-алерт.

## Диагностика

1. VMUI (`https://vm.<LAB_DOMAIN>/vmui/`) → запрос `up == 0` и `scrape_duration_seconds > 5`.

2. Страница целей vmagent (нужен enable_debug_ports = true):

```bash
# [HOST]
make tunnel   # затем http://localhost:8429/targets
```

## Устранение

- Устраните причину у цели; лишнюю цель уберите из `configs/vmagent/vmagent.yml` и `make reload`.

## Связанные алерты

- [ExporterDown](ExporterDown.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAgentSeriesLimitDropping.md</code></summary>

```markdown
# VMAgentSeriesLimitDropping

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | рост `vmagent_hourly_series_limit_rows_dropped_total` или `vmagent_daily_series_limit_rows_dropped_total` за 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Исчерпан глобальный лимит уникальных рядов vmagent за час (`VMAGENT_MAX_HOURLY_SERIES`, 200000) или за сутки (`VMAGENT_MAX_DAILY_SERIES`, 500000). Лимит общий для всех целей: vmagent отбрасывает новые ряды **любого** источника, пока окно не сменится.

## Влияние

- Новые ряды всех целей (новый контейнер, новая метка) не попадают в VictoriaMetrics — графики и алерты по ним молчат.
- Существующие ряды продолжают записываться.

## Диагностика

1. Какой лимит: в Grafana Explore `vmagent_hourly_series_limit_current_series / vmagent_hourly_series_limit_max_series` и то же для `daily`.

2. Источник роста: VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`) — сравните «сегодня» и «вчера»; цели с наибольшим числом рядов — запрос `topk(5, scrape_series_current)`.

3. Совпало с деплоем? Аннотации Deployments на дашбордах (`make annotate`).

## Устранение

- Уберите источник кардинальности (relabel в `configs/vmagent/vmagent.yml`, исправление метрик в коде), `make reload`.
- Если рост легитимен — увеличьте `vmagent_max_hourly_series` / `vmagent_max_daily_series` в terraform.tfvars, затем `make apply && make up` (память лимитера — около 2 байт на ряд).

## Связанные алерты

- [VMAgentSeriesLimitNearlyReached](VMAgentSeriesLimitNearlyReached.md)
- [ScrapeTargetSeriesLimitExceeded](ScrapeTargetSeriesLimitExceeded.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/VMAgentSeriesLimitNearlyReached.md</code></summary>

```markdown
# VMAgentSeriesLimitNearlyReached

| | |
|---|---|
| **Severity** | `info` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-cardinality` (vmalert, MetricsQL) |
| **Условие** | занято больше 80% часового или суточного лимита уникальных рядов vmagent 15 минут (метка `window`: `1h` или `24h`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Число уникальных рядов, прошедших через vmagent за окно, приближается к лимиту. Через какое-то время vmagent начнёт отбрасывать новые ряды всех целей ([VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)).

## Влияние

- Пока нет — это ранний сигнал.

## Диагностика

1. График `vmagent_hourly_series_limit_current_series` (или `daily`) за неделю: тренд или скачок.

2. VMUI → Cardinality explorer: какие метрики добавились.

## Устранение

- Скачок — найдите и уберите источник (см. VMAgentSeriesLimitDropping).
- Плавный рост стенда — поднимите лимиты в terraform.tfvars (`vmagent_max_hourly_series`, `vmagent_max_daily_series`) и `make apply && make up`.

## Связанные алерты

- [VMAgentSeriesLimitDropping](VMAgentSeriesLimitDropping.md)
- [ScrapeTargetSeriesNearLimit](ScrapeTargetSeriesNearLimit.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/VMAlertConfigReloadFailed.md</code></summary>

````markdown
# VMAlertConfigReloadFailed

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | `vmalert_config_last_reload_successful != 1` 1 минуту |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

После `make reload` vmalert (или vmalert-logs) не смог загрузить новые правила и продолжает работать со старыми.

## Влияние

- Изменения правил не применены — может молчать новый алерт или гореть удалённый.

## Диагностика

1. Ошибка загрузки:

```bash
# [VM]
docker compose logs --tail=50 vmalert vmalert-logs | grep -i -E 'error|cannot'
```

## Устранение

- `make lint` (vmalert -dryRun) и `make test` (unit-тесты правил) — исправить, затем `make sync && make reload`.

## Связанные алерты

- [VMAlertRuleEvaluationErrors](VMAlertRuleEvaluationErrors.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAlertNotifierErrors.md</code></summary>

````markdown
# VMAlertNotifierErrors

| | |
|---|---|
| **Severity** | `critical` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | ошибки отправки алертов vmalert/vmalert-logs в Alertmanager, 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Разорвана цепочка vmalert → Alertmanager: алерты вычисляются, но не доставляются.

## Влияние

- Ни одно уведомление не уйдёт, пока цепочка не восстановлена.

## Диагностика

1. Alertmanager и сеть monitoring:

```bash
# [VM]
docker compose ps alertmanager
docker compose logs --tail=50 vmalert vmalert-logs | grep -i notif
```

## Устранение

- Поднимите Alertmanager (`docker compose up -d alertmanager`); при ошибке конфигурации — `make lint`.

## Связанные алерты

- [AlertmanagerNotificationsFailing](AlertmanagerNotificationsFailing.md)
- [Watchdog](Watchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMAlertRuleEvaluationErrors.md</code></summary>

````markdown
# VMAlertRuleEvaluationErrors

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-alerting` (vmalert, MetricsQL) |
| **Условие** | ошибки вычисления правил vmalert или vmalert-logs за 5 минут, 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Правило не вычисляется: синтаксис принят при загрузке, но запрос падает (таймаут, недоступный datasource, ошибка выполнения).

## Влияние

- Алерт молчит, даже если проблема есть — опасная слепая зона.

## Диагностика

1. UI правил: `https://vm.<LAB_DOMAIN>/vmalert/groups` (метрики) — колонка Last error; для vmalert-logs — `make tunnel` → `http://localhost:8881/` (enable_debug_ports).

2. Логи:

```bash
# [VM]
docker compose logs --tail=100 vmalert vmalert-logs | grep -i error
```

## Устранение

- Datasource недоступен — поднимите VictoriaMetrics/VictoriaLogs.
- Ошибка запроса — исправьте правило, `make lint && make test`, `make sync && make reload`.

## Связанные алерты

- [VMAlertConfigReloadFailed](VMAlertConfigReloadFailed.md)
- [MonitoringComponentDown](MonitoringComponentDown.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VMComponentErrorLogs.md</code></summary>

````markdown
# VMComponentErrorLogs

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_log_messages_total{level="error"}[5m]) > 0` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Компонент VictoriaMetrics-стека (метка `job`: victoriametrics, vmagent, vmalert, vmalert-logs, victorialogs, victoriatraces) пишет ERROR в лог.

## Влияние

- Зависит от ошибки: от единичного таймаута до неработающей функции.

## Диагностика

1. Logs Explorer: сервис из метки `job`, уровень `error` (поле `msg` — текст ошибки).

2. Или напрямую:

```bash
# [VM]
docker compose logs --tail=200 <service> | grep '"level":"error"'
```

## Устранение

- По тексту ошибки; разовые ошибки при рестарте соседних сервисов ожидаемы и уйдут из окна за 5 минут.

## Связанные алерты

- [ContainerFatalLogs](ContainerFatalLogs.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VictoriaLogsIngestionStalled.md</code></summary>

````markdown
# VictoriaLogsIngestionStalled

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-logs` (vmalert, MetricsQL) |
| **Условие** | `rate(vl_rows_ingested_total[10m]) == 0` 10 минут |
| **Дашборд** | Logs Explorer (VictoriaLogs) — `https://grafana.<LAB_DOMAIN>/d/obs-logs-explorer` |

## Что это значит

VictoriaLogs не принимает логи: Alloy не отправляет, docker-socket-proxy недоступен или VictoriaLogs отклоняет записи.

## Влияние

- Новые логи не сохраняются, алерты по логам (vmalert-logs) молчат.

## Диагностика

1. Цепочка Alloy → VictoriaLogs:

```bash
# [VM]
docker compose ps alloy docker-socket-proxy victorialogs
docker compose logs --tail=100 alloy | grep -i -E 'error|warn'
```

## Устранение

- Поднимите упавший компонент; ошибки конфигурации Alloy — `make lint` (alloy validate).
- docker-socket-proxy не стартует — проверьте `DISABLE_IPV6=1` и `docker compose logs docker-socket-proxy`.

## Связанные алерты

- [AlloyLogsDropped](AlloyLogsDropped.md)
- [LogsWatchdog](LogsWatchdog.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VictoriaMetricsDiskLow.md</code></summary>

````markdown
# VictoriaMetricsDiskLow

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `vm_free_disk_space_bytes < 2 GiB` 5 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

На томе VictoriaMetrics мало места. При < 1 ГБ (`-storage.minFreeDiskSpaceBytes`) хранилище перестанет принимать данные.

## Влияние

- Скоро — read-only VictoriaMetrics и потеря новых метрик (vmagent будет буферизовать).

## Диагностика

1. Место:

```bash
# [VM]
df -h /var/lib/docker
docker system df
```

## Устранение

- Те же шаги, что [HostDiskSpaceLow](HostDiskSpaceLow.md); быстрее всего освобождает место уменьшение `vm_retention` (данные старше удаляются в течение суток).

## Связанные алерты

- [HostDiskSpaceLow](HostDiskSpaceLow.md)
- [VMAgentPersistentQueueDropping](VMAgentPersistentQueueDropping.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/VictoriaMetricsHighChurn.md</code></summary>

```markdown
# VictoriaMetricsHighChurn

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | доля новых рядов среди вставляемых строк > 10% 15 минут |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Постоянно создаются новые временные ряды — признак высокой кардинальности: в метку попадает уникальное значение (id запроса, путь с параметрами, timestamp).

## Влияние

- Рост RAM и диска VictoriaMetrics, медленные запросы.

## Диагностика

1. VMUI → Cardinality explorer (`https://vm.<LAB_DOMAIN>/vmui/#/cardinality`): метрики и метки с наибольшим числом значений.

2. Типичные виновники: метка `route` без шаблонизации (в demo-app уже используется шаблон маршрута), cAdvisor `id`/`name` для короткоживущих контейнеров `docker compose run`.

## Устранение

- Уберите метку через `metric_relabel_configs` (labeldrop) в `configs/vmagent/vmagent.yml` и `make reload`.
- В коде приложения используйте ограниченные значения меток (шаблон маршрута, класс статуса).

## Связанные алерты

- [HostDiskWillFillIn24h](HostDiskWillFillIn24h.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
```

</details>

<details>
<summary><code>docs/runbooks/VictoriaMetricsRowsIgnored.md</code></summary>

````markdown
# VictoriaMetricsRowsIgnored

| | |
|---|---|
| **Severity** | `warning` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-victoriametrics` (vmalert, MetricsQL) |
| **Условие** | `increase(vm_rows_ignored_total[5m]) > 0` 5 минут (метка `reason`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

VictoriaMetrics отбрасывает часть входящих строк: слишком старые/будущие метки времени, слишком длинные метки, превышение лимитов.

## Влияние

- Часть данных молча теряется.

## Диагностика

1. Причина в логах:

```bash
# [VM]
docker compose logs victoriametrics | grep -i ignor | tail -n 20
```

## Устранение

- `reason=too_small_timestamp`/`too_big_timestamp` — рассинхрон часов: [HostClockSkew](HostClockSkew.md).
- Длинные метки — укоротите на источнике или в relabel.

## Связанные алерты

- [HostClockSkew](HostClockSkew.md)
- [VictoriaMetricsHighChurn](VictoriaMetricsHighChurn.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>docs/runbooks/Watchdog.md</code></summary>

````markdown
# Watchdog

| | |
|---|---|
| **Severity** | `none` |
| **Правило** | `configs/vmalert/rules/alerts-selfmon.yml`, группа `obs-selfmon-watchdog` (vmalert, MetricsQL) |
| **Условие** | `vector(1)` — горит всегда (severity `none`, маршрут `blackhole`) |
| **Дашборд** | Lab Overview — VM & Containers — `https://grafana.<LAB_DOMAIN>/d/obs-lab-overview` |

## Что это значит

Heartbeat цепочки алертинга по метрикам. Его ОТСУТСТВИЕ в Alertmanager означает, что vmalert или VictoriaMetrics не работают.

## Влияние

- Если пропал — алерты по метрикам не вычисляются или не доставляются.

## Диагностика

1. Есть ли Watchdog в Alertmanager:

```bash
# [VM]
docker compose run --rm --no-deps -T toolbox -fsS -G http://alertmanager:9093/api/v2/alerts --data-urlencode 'filter=alertname="Watchdog"' | head -c 300
make verify
```

## Устранение

- Восстановите vmalert/VictoriaMetrics.
- Пропажу Watchdog замечает внешний dead man's switch (ADR-0012): `scripts/deadman-ping.sh` раз в минуту проверяет его в Alertmanager и пингует внешний сервис; пока Watchdog нет — шлёт `/fail`, а если мертва вся VM — пинги просто прекращаются. Включение: переменная Terraform `deadman_url` → `make apply && make deadman-install`.

## Связанные алерты

- [LogsWatchdog](LogsWatchdog.md)
- [VMAlertNotifierErrors](VMAlertNotifierErrors.md)
- [DeadManSwitchPingFailing](DeadManSwitchPingFailing.md)

---
_Runbook стенда Observability Lab. `<LAB_DOMAIN>` — значение `lab_domain` из terraform.tfvars (по умолчанию `lab.local`). Команды `[VM]` выполняются в каталоге стенда на VM (`make ssh`), `[HOST]` — в корне репозитория на хост-машине. Индекс: [README.md](README.md)._
````

</details>

<details>
<summary><code>make.env.example</code></summary>

```dotenv
# make.env.example -> cp make.env.example make.env (make.env в .gitignore).
# Параметры подключения Makefile к VM; любую переменную можно также передать
# в командной строке: make up VM_IP=192.168.122.10
VM_IP=192.168.56.10
VM_USER=ops
SSH_PORT=22
SSH_KEY=~/.ssh/obs-lab_ed25519
BOOTSTRAP_USER=ops
REMOTE_DIR=/opt/observability
BACKUP_ROOT=/var/backups/obs-lab
```

</details>

<details>
<summary><code>renovate.json</code></summary>

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "description": "Renovate для observability-lab: образы Compose/CI, провайдеры Terraform, Python-зависимости, pre-commit. Обновления приходят merge request'ами и проходят тот же CI (lint, тесты правил, terraform test, trivy).",
  "extends": [
    "config:recommended",
    ":dependencyDashboard",
    ":semanticCommitTypeAll(chore)"
  ],
  "labels": ["dependencies"],
  "schedule": ["before 6am on monday"],
  "prConcurrentLimit": 5,
  "pre-commit": {
    "enabled": true
  },
  "packageRules": [
    {
      "description": "Компоненты VictoriaMetrics обязаны иметь один тег (проверяет scripts/lint.sh versions) — одно MR на всех.",
      "matchDatasources": ["docker"],
      "matchPackageNames": [
        "victoriametrics/victoria-metrics",
        "victoriametrics/vmagent",
        "victoriametrics/vmalert",
        "victoriametrics/vmbackup",
        "victoriametrics/vmrestore",
        "victoriametrics/vmalert-tool"
      ],
      "groupName": "VictoriaMetrics"
    },
    {
      "description": "OpenTelemetry Python: ядро (1.x) и contrib (0.xbY) выпускаются парами — обновлять вместе.",
      "matchDatasources": ["pypi"],
      "matchPackageNames": ["/^opentelemetry-/"],
      "groupName": "OpenTelemetry Python"
    },
    {
      "description": "Сканеры безопасности: только точные версии и ручное подтверждение (история компрометации trivy 0.69.4-0.69.6).",
      "matchPackageNames": ["aquasec/trivy", "ghcr.io/gitleaks/gitleaks"],
      "dependencyDashboardApproval": true
    },
    {
      "description": "Мажорные версии стека — только после ревью changelog и ручного подтверждения.",
      "matchUpdateTypes": ["major"],
      "dependencyDashboardApproval": true
    }
  ],
  "customManagers": [
    {
      "customType": "regex",
      "description": "Образы инструментов CI и базовые образы в ARG Dockerfile: *_IMAGE=<образ>:<тег>",
      "managerFilePatterns": [
        "/(^|/)ci/tool-versions\\.env$/",
        "/(^|/)\\.gitlab-ci\\.yml$/",
        "/(^|/)Dockerfile$/"
      ],
      "matchStrings": [
        "_IMAGE[=:][ \\t]*\"?(?<depName>[a-z0-9./_-]+):(?<currentValue>[A-Za-z0-9._-]+)\"?"
      ],
      "datasourceTemplate": "docker"
    },
    {
      "customType": "regex",
      "description": "Версия yamllint для CI",
      "managerFilePatterns": [
        "/(^|/)ci/tool-versions\\.env$/",
        "/(^|/)\\.gitlab-ci\\.yml$/"
      ],
      "matchStrings": [
        "YAMLLINT_VERSION[=:][ \\t]*\"?(?<currentValue>[0-9.]+)\"?"
      ],
      "depNameTemplate": "yamllint",
      "datasourceTemplate": "pypi"
    },
    {
      "customType": "regex",
      "description": "Плагин Grafana VictoriaLogs в GF_PLUGINS_PREINSTALL",
      "managerFilePatterns": ["/(^|/)docker-compose\\.yml$/"],
      "matchStrings": [
        "GF_PLUGINS_PREINSTALL:[ \\t]*(?<depName>victoriametrics-logs-datasource)@(?<currentValue>[0-9.]+)"
      ],
      "datasourceTemplate": "github-releases",
      "packageNameTemplate": "VictoriaMetrics/victorialogs-datasource",
      "extractVersionTemplate": "^v(?<version>.+)$"
    }
  ]
}
```

</details>

<details>
<summary><code>scripts/alert-coverage.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/alert-coverage.sh — покрытие правил алертинга как измеряемая величина
# (README 2.9, ADR-0010). Уровни для каждого алерта (по имени):
#   none  правило есть, но никто не видел, как оно срабатывает;
#   unit  vmalert-tool unittest доказывает firing (позитивный кейс); колонка «−»
#         показывает, есть ли и негативный кейс (алерт молчит / resolved);
#   e2e   chaos-сценарий поднимает алерт на живом стенде до уведомления
#         (tests/e2e/scenarios.txt); подтверждено — последний замер
#         obs_detection_detected=1 (только на VM, из textfile).
# Правила по логам (vmalert-logs) unit-тестом не покрыть: vmalert-tool не умеет
# VictoriaLogs — для них достижимы только none и e2e.
#   ./scripts/alert-coverage.sh                  # сводка + таблица Markdown
#   ./scripts/alert-coverage.sh --summary        # одна строка
#   ./scripts/alert-coverage.sh --tsv            # alert|severity|unit|negative|e2e|level
#   ./scripts/alert-coverage.sh --check          # код 1, если unit-покрытие ниже tests/alert-coverage.min
#   ./scripts/alert-coverage.sh --prom           # метрики obs_alert_coverage* (Prometheus text)
#   ./scripts/alert-coverage.sh --write-textfile # [VM] то же — в textfile collector node_exporter
#   ./scripts/alert-coverage.sh --graveyard [ДНЕЙ=30]  # [VM] «кладбище алертов»: не срабатывали
#                                                # N дней и ничем не проверены — вероятно, мертвы
# Метка алерта в метриках — alert, а не alertname: alertname зарезервирована конвейером
# алертинга (vmalert ставит в неё имя правила).
# Нужны только bash/awk/sed/grep (graveyard и write-textfile — ещё docker/jq на VM).
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
MODE="${1:---markdown}"
MIN_FILE="tests/alert-coverage.min"
SCENARIOS="tests/e2e/scenarios.txt"

# alert|severity|файл — по одному разу на имя. Severity — СТАРШАЯ из правил с этим именем:
# у двухуровневых алертов (warning + critical под одним именем) класс критичности — critical,
# потому что такой алерт может разбудить человека.
alerts() {
  awk 'function rank(x) { return x == "critical" ? 3 : x == "warning" ? 2 : x == "info" ? 1 : x == "none" ? 0 : -1 }
       /^[[:space:]]*- (name|record):/ { n = ""; next }
       /^[[:space:]]*- alert:/ { n = $3; if (!(n in S)) { S[n] = "-"; F[n] = FILENAME; O[++k] = n } next }
       /^[[:space:]]*severity:/ && n != "" { if (rank($2) > rank(S[n])) S[n] = $2 }
       END { for (i = 1; i <= k; i++) print O[i] "|" S[O[i]] "|" F[O[i]] }' \
    configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml
}

# alert|pos|neg — по unit-тестам: exp_alerts с элементами — позитивный кейс, [] — негативный
unit_cases() {
  awk '/^[[:space:]]*alertname:/ { a = $2 }
       /^[[:space:]]*exp_alerts:/ && a != "" { if ($0 ~ /\[\]/) neg[a] = 1; else pos[a] = 1 }
       END { for (x in pos) print x "|1|" (x in neg); for (x in neg) if (!(x in pos)) print x "|0|1" }' \
    tests/vmalert/*.test.yml
}

e2e_cases() {  # alert|сценарий
  awk -F';' '/^[[:space:]]*(#|$)/ { next } { print $2 "|" $1 }' "${SCENARIOS}"
}

table_tsv() {
  local u e
  u="$(unit_cases)"
  e="$(e2e_cases)"
  alerts | awk -F'|' -v u="${u}" -v e="${e}" '
    BEGIN { n = split(u, L, "\n"); for (i = 1; i <= n; i++) { split(L[i], p, "|"); POS[p[1]] = p[2]; NEG[p[1]] = p[3] }
            # значение считаем до присваивания: mawk создаёт элемент массива раньше проверки "in"
            n = split(e, L, "\n"); for (i = 1; i <= n; i++) { split(L[i], p, "|"); k = p[1]; if (k == "") continue
              v = (k in E2E) ? E2E[k] "," p[2] : p[2]; E2E[k] = v } }
    { a = $1; un = (POS[a] == 1) ? 1 : 0; ng = (NEG[a] == 1) ? 1 : 0; sc = (a in E2E) ? E2E[a] : "-"
      lvl = (sc != "-") ? "e2e" : (un ? "unit" : "none")
      print a "|" $2 "|" un "|" ng "|" sc "|" lvl }'
}

stats() {  # всего unit_% e2e_% any_% unit e2e any none
  table_tsv | awk -F'|' '{ t++; if ($3) u++; if ($5 != "-") e++; if ($3 || $5 != "-") a++ }
    END { printf "%d %d %d %d %d %d %d %d\n", t, (t ? 100 * u / t : 0), (t ? 100 * e / t : 0), (t ? 100 * a / t : 0), u, e, a, t - a }'
}

min_unit() { awk -F= '$1 == "unit" && $2 ~ /^[0-9]+$/ { print $2; exit }' "${MIN_FILE}" 2>/dev/null || true; }

summary() {
  local t up ep ap u e a none
  read -r t up ep ap u e a none < <(stats)
  echo "Покрытие правил: всего ${t}; unit-тест ${u} (${up}%), e2e-сценарий ${e} (${ep}%), хоть чем-то ${a} (${ap}%), не проверено ${none}; порог unit ≥ $(min_unit)%"
  table_tsv | awk -F'|' '$2 == "critical" { c++; if ($3) t++ } END { printf "Critical (могут разбудить): %d, с позитивным unit-тестом %d — инвариант: все\n", c, t }'
}

# Critical без позитивного unit-теста — ошибка, независимо от процента: храповик держит
# общий уровень, а этот инвариант — класс алертов, которые будят человека.
critical_untested() { table_tsv | awk -F'|' '$2 == "critical" && $3 != 1 { print $1 }'; }

prom() {
  local t u e a min
  read -r t _ _ _ u e a _ < <(stats)
  min="$(min_unit)"
  echo '# HELP obs_alert_coverage 1 if the alert is covered at the level (unit test or e2e chaos scenario).'
  echo '# TYPE obs_alert_coverage gauge'
  table_tsv | while IFS='|' read -r a _ un _ sc _; do
    echo "obs_alert_coverage{alert=\"${a}\",level=\"unit\"} ${un}"
    echo "obs_alert_coverage{alert=\"${a}\",level=\"e2e\"} $([[ "${sc}" != "-" ]] && echo 1 || echo 0)"
  done
  echo '# HELP obs_alert_coverage_ratio Share of alerts covered at the level.'
  echo '# TYPE obs_alert_coverage_ratio gauge'
  awk -v t="${t}" -v u="${u}" -v e="${e}" -v a="${a}" 'BEGIN {
    printf "obs_alert_coverage_ratio{level=\"unit\"} %.4f\n", (t ? u / t : 0)
    printf "obs_alert_coverage_ratio{level=\"e2e\"} %.4f\n", (t ? e / t : 0)
    printf "obs_alert_coverage_ratio{level=\"any\"} %.4f\n", (t ? a / t : 0) }'
  echo '# HELP obs_alert_coverage_min_ratio Minimum unit coverage enforced in CI (tests/alert-coverage.min).'
  echo '# TYPE obs_alert_coverage_min_ratio gauge'
  awk -v m="${min:-0}" 'BEGIN { printf "obs_alert_coverage_min_ratio{level=\"unit\"} %.4f\n", m / 100 }'
}

markdown() {
  echo "> $(summary)."
  echo
  echo "| Алерт | Severity | Unit: firing | Unit: молчит/resolved | E2E-сценарий | Уровень |"
  echo "|-------|----------|--------------|-----------------------|--------------|---------|"
  table_tsv | while IFS='|' read -r a sev un ng sc lvl; do
    printf '| `%s` | %s | %s | %s | %s | %s |\n' "${a}" "${sev}" "$([[ "${un}" == 1 ]] && echo ✅ || echo —)" \
      "$([[ "${ng}" == 1 ]] && echo ✅ || echo —)" "$([[ "${sc}" != "-" ]] && echo "\`${sc}\`" || echo —)" "${lvl}"
  done
}

case "${MODE}" in
  --markdown) markdown ;;
  --summary) summary ;;
  --tsv) table_tsv ;;
  --prom) prom ;;
  --check)
    read -r _ up _ _ _ _ _ _ < <(stats)
    min="$(min_unit)"
    [[ -n "${min}" ]] || { echo "нет порога unit=NN в ${MIN_FILE}" >&2; exit 1; }
    summary
    bad="$(critical_untested)"
    if [[ -n "${bad}" ]]; then
      echo "Critical-алерты без позитивного unit-теста (допишите tests/vmalert/*.test.yml):" >&2
      sed 's/^/  /' <<<"${bad}" >&2
      exit 1
    fi
    if (( up < min )); then
      echo "Покрытие unit-тестами ${up}% ниже порога ${min}% (${MIN_FILE}): допишите tests/vmalert/*.test.yml" >&2
      exit 1
    fi
    if (( up > min )); then
      echo "Храповик: покрытие ${up}% выше порога ${min}% — поднимите unit=${up} в ${MIN_FILE}, чтобы оно не откатилось незаметно."
    fi
    ;;
  --write-textfile)
    # shellcheck source=scripts/lib/common.sh
    source "${ROOT}/scripts/lib/common.sh"
    write_textfile_metrics obs_alert_coverage "$(prom)"
    log "$(summary)"
    ;;
  --graveyard)
    # shellcheck source=scripts/lib/common.sh
    source "${ROOT}/scripts/lib/common.sh"
    load_env
    days="${2:-30}"
    [[ "${days}" =~ ^[0-9]+$ ]] || die "число дней: целое"
    fired="$(vm_query "count by (alertname) (max_over_time(ALERTS{alertstate=\"firing\"}[${days}d]))" \
      | jq -r '.data.result[]?.metric.alertname' 2>/dev/null || true)"
    log "Кладбище алертов: не срабатывали ${days} дней И не покрыты ни unit-тестом, ни e2e-сценарием"
    table_tsv | awk -F'|' -v fired="${fired}" '
      BEGIN { n = split(fired, L, "\n"); for (i = 1; i <= n; i++) F[L[i]] = 1 }
      $1 == "Watchdog" || $1 == "LogsWatchdog" { next }
      { total++ }
      !($1 in F) && $6 == "none" { c++; printf "    %-36s %-9s — кандидат: удалить, переписать или покрыть тестом\n", $1, $2 }
      END { printf "\n    Итого кандидатов: %d из %d (тихие, но проверенные тестами алерты сюда не попадают)\n", c + 0, total }'
    ;;
  *) echo "использование: $0 [--markdown|--summary|--tsv|--check|--prom|--write-textfile|--graveyard [ДНЕЙ]]" >&2; exit 2 ;;
esac
```

</details>

<details>
<summary><code>scripts/annotate.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/backup-offsite-schedule.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/backup-offsite.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/backup-verify.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/backup.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/chaos-test.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/chaos-test.sh — безопасные chaos-сценарии и сквозные проверки. [VM]
#
#   health                         все /health и scrape targets (= verify.sh)
#   cpu [сек=840]                  нагрузка на все vCPU      -> HostHighCpuUsage (warning; окно 5m + for 5m)
#   disk [процент=90] [сек=540]    временный файл до N% диска -> HostDiskSpaceLow (warning, for 5m)
#   app-down [сек=180]             остановка demo-app         -> DemoAppDown (critical, 1m)
#   errors [сек=420] [доля=0.5]    chaos-режим 5xx            -> DemoAppHigh5xxRate (warning/critical, 2m)
#   latency [сек=600] [мс=800]     доп. задержка              -> DemoAppHighLatencyP95 (warning, 5m)
#   slo [сек=900] [доля=0.5]       длительные 5xx на Items API -> SLOErrorBudgetBurnPage (critical, ~10-15 мин)
#   ssh [попыток=15]               входы несуществующим юзером -> SSHBruteForceDetected (алерт по ЛОГАМ)
#   basic-auth [запросов=30]       неверный пароль Basic Auth на edge -> EdgeBasicAuthBruteForce (по ЛОГАМ nginx)
#   cardinality [сек=300] [рядов=5000]  взрыв кардинальности demo-app -> ScrapeTargetSeriesLimitExceeded (warning, 1m)
#   status | reset                 состояние / сброс chaos-режима demo-app
#   alert-e2e [таймаут=180]        vmalert -> Alertmanager -> Telegram/Mailpit + resolved
#   correlation                    запрос с request_id через nginx и поиск его логов
#   report                         журнал замеров времени обнаружения (make detection-report)
#
# Сценарии с алертом замеряют время обнаружения по этапам (scripts/lib/detection.sh):
# сигнал в TSDB -> pending -> firing -> уведомление, против модели и бюджета
# tests/e2e/scenarios.txt; результат — в выводе, журнале и метриках obs_detection_*.
#
# Все нагрузки ограничены по времени и снимаются по Ctrl+C (trap).
# Длительности по умолчанию не меньше бюджета из tests/e2e/scenarios.txt (модель:
# окно выражения + слои записи + evalDelay + for + group_wait), иначе алерт не успеет.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
# shellcheck source=scripts/lib/detection.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/detection.sh"
load_env
require_cmd docker jq curl

CHAOS_DIR="${CHAOS_DIR:-/var/tmp/obs-chaos}"
EDGE_IP="${EDGE_BIND_IP}"
[[ "${EDGE_IP}" == "0.0.0.0" ]] && EDGE_IP="${VM_IP}"
CA_FILE="${STACK_DIR}/.generated/tls/ca.crt"

# Справка — шапка файла до закрывающей линии "# ===" (не зависит от числа строк).
usage() { awk 'NR > 1 { print } NR > 2 && /^# =+$/ { exit }' "$0"; exit 1; }

# Глобальные (trap выполняется уже после выхода из функций, local там недоступны).
CPU_PIDS=()
CHAOS_FILE=""
E2E_PUSHER_PID=""
E2E_ID=""

alert_state() {
  # alert_state ALERTNAME -> "firing", "pending" или "" (по данным vmalert)
  incurl http://vmalert:8880/api/v1/alerts \
    | jq -r --arg a "$1" '[.data.alerts[] | select(.name == $a) | .state] | if length == 0 then "" else (if index("firing") then "firing" else .[0] end) end'
}

watch_progress() {
  # watch_progress СЕКУНДЫ АЛЕРТ PROMQL — печатает метрику и состояние алерта каждые 30 с
  local seconds="$1" alert="$2" expr="$3" end
  end=$(( $(date +%s) + seconds ))
  while (( $(date +%s) < end )); do
    sleep 30
    printf '    %s  метрика=%s  %s=%s\n' "$(date +%H:%M:%S)" \
      "$(vm_scalar "${expr}" | awk '{ printf "%.3f", $1 }')" "${alert}" "$(alert_state "${alert}" || true)"
  done
}

chaos_api() {
  # chaos_api METHOD [JSON] -> вызов /admin/chaos demo-app изнутри сети app
  if [[ -n "${2:-}" ]]; then
    incurl -X "$1" -H 'Content-Type: application/json' -d "$2" http://demo-app:8000/admin/chaos
  else
    incurl -X "$1" http://demo-app:8000/admin/chaos
  fi
  echo
}

alert_not_firing() { [[ "$(alert_state "$1")" != "firing" ]]; }

cardinality_api() {
  # cardinality_api METHOD [JSON] -> /admin/chaos/cardinality demo-app
  if [[ -n "${2:-}" ]]; then
    incurl -X "$1" -H 'Content-Type: application/json' -d "$2" http://demo-app:8000/admin/chaos/cardinality
  else
    incurl -X "$1" http://demo-app:8000/admin/chaos/cardinality
  fi
  echo
}

cardinality_cleanup() {
  cardinality_api DELETE >/dev/null 2>&1 || true
  log "Синтетические ряды убраны из /metrics demo-app."
  # Лимитер target помнит принятые ряды до суточного сброса: без перезапуска
  # ~1600 синтетических рядов занимали бы квоту demo-app ещё до 24 часов.
  if dc restart vmagent >/dev/null 2>&1; then
    log "vmagent перезапущен: счётчики series_limit сброшены (дисковый буфер сохранён)."
  else
    warn "Не удалось перезапустить vmagent — выполните: docker compose restart vmagent"
  fi
}

cmd_cardinality() {
  local dur="${1:-300}" series="${2:-5000}"
  [[ "${dur}" =~ ^[0-9]+$ && "${dur}" -ge 120 && "${dur}" -le 3600 ]] || die "длительность: 120..3600 секунд"
  [[ "${series}" =~ ^[0-9]+$ && "${series}" -ge 2500 && "${series}" -le 20000 ]] \
    || die "число рядов: 2500..20000 (series_limit job demo-app = 2000, иначе лимит не будет превышен)"
  log "Взрыв кардинальности: demo-app отдаст ${series} синтетических рядов app_chaos_cardinality_series{series_id} на ${dur}s."
  log "vmagent примет ряды только до series_limit=2000 для target, остальные отбросит."
  log "Ожидается ScrapeTargetSeriesLimitExceeded (warning) через ~1-2 минуты; TSDB при этом не раздувается."
  trap cardinality_cleanup EXIT INT TERM
  det_begin cardinality
  cardinality_api POST "{\"series\": ${series}, \"duration_s\": ${dur}}"
  watch_progress "${dur}" ScrapeTargetSeriesLimitExceeded 'max(scrape_series_limit_samples_dropped{job="demo-app"})'
  det_finish
  log "Принято рядов app_chaos_cardinality_series: $(vm_scalar 'count(last_over_time(app_chaos_cardinality_series[10m]))' || echo '?') из ${series}."
}

cmd_cpu() {
  # 840 с по умолчанию: rate[5m] доходит до 85 % за ~255 с, затем for 5m, слой записи и
  # evalDelay — модель (scripts/detection-model.sh) даёт ~12 минут до уведомления.
  local dur="${1:-840}" cores
  cores="$(nproc)"
  log "CPU: ${cores} busy-loop на ${dur}s. Ожидается HostHighCpuUsage (>85% по окну 5m, for 5m)."
  det_begin cpu
  for _ in $(seq "${cores}"); do
    timeout "${dur}" sh -c 'while :; do :; done' &
    CPU_PIDS+=("$!")
  done
  trap 'kill "${CPU_PIDS[@]}" 2>/dev/null || true; log "CPU-нагрузка снята"' EXIT INT TERM
  watch_progress "${dur}" HostHighCpuUsage 'instance:node_cpu_utilisation:ratio'
  det_finish
  wait "${CPU_PIDS[@]}" 2>/dev/null || true
}

cmd_disk() {
  local target="${1:-90}" dur="${2:-540}" size used avail need min_free
  [[ "${target}" =~ ^[0-9]+$ && "${target}" -ge 50 && "${target}" -le 95 ]] || die "процент должен быть 50..95"
  mkdir -p "${CHAOS_DIR}"
  read -r size used avail < <(df -B1 --output=size,used,avail "${CHAOS_DIR}" | tail -n1)
  need=$(( size * target / 100 - used ))
  min_free=$(( 2 * 1024 * 1024 * 1024 ))
  if (( need <= 0 )); then
    warn "Диск уже заполнен более чем на ${target}% — ничего не создаю"
    return 0
  fi
  if (( avail - need < min_free )); then
    need=$(( avail - min_free ))
    (( need > 0 )) || die "свободно меньше 2 ГиБ — тест небезопасен"
    warn "Ограничиваю размер, чтобы оставить 2 ГиБ свободными"
  fi
  CHAOS_FILE="${CHAOS_DIR}/fill-$(date +%s).bin"
  trap 'rm -f "${CHAOS_FILE}"; log "Временный файл ${CHAOS_FILE} удалён"' EXIT INT TERM
  det_begin disk
  fallocate -l "${need}" "${CHAOS_FILE}"
  log "Создан ${CHAOS_FILE} ($(numfmt --to=iec "${need}")), держу ${dur}s. Ожидается HostDiskSpaceLow (warning)."
  df -h "${CHAOS_DIR}" | tail -n1
  watch_progress "${dur}" HostDiskSpaceLow "1 - max(instance:node_filesystem_avail:ratio)"
  det_finish
}

cmd_app_down() {
  local dur="${1:-180}"
  log "Останавливаю demo-app на ${dur}s. Ожидается DemoAppDown (critical);"
  log "EndpointDown/5xx для service=demo-app будут подавлены inhibit_rules."
  trap 'dc start demo-app >/dev/null; log "demo-app запущено обратно"' EXIT INT TERM
  det_begin app-down
  dc stop demo-app
  watch_progress "${dur}" DemoAppDown '(sum(up{job="demo-app"}) or vector(0))'
  det_finish
  dc start demo-app
  trap - EXIT INT TERM
  wait_until 240 10 "DemoAppDown resolved" alert_not_firing DemoAppDown || true
}

cmd_errors() {
  local dur="${1:-420}" rate="${2:-0.5}"
  log "Chaos-режим demo-app: доля ошибок ${rate} на ${dur}s. Ожидается DemoAppHigh5xxRate (warning, затем critical)."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin errors
  chaos_api POST "{\"error_rate\": ${rate}, \"extra_latency_ms\": 0, \"duration_s\": ${dur}}"
  watch_progress "${dur}" DemoAppHigh5xxRate 'job:http_requests_5xx:ratio_rate5m{job="demo-app"}'
  det_finish
}

cmd_latency() {
  local dur="${1:-600}" ms="${2:-800}"
  log "Chaos-режим demo-app: +${ms}ms к /api/* на ${dur}s. Ожидается DemoAppHighLatencyP95 (p95 по 5m > 0.5 с, for 5m)."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin latency
  chaos_api POST "{\"error_rate\": 0, \"extra_latency_ms\": ${ms}, \"duration_s\": ${dur}}"
  watch_progress "${dur}" DemoAppHighLatencyP95 'job:http_request_duration_seconds:p95_5m{job="demo-app"}'
  det_finish
}

cmd_slo() {
  local dur="${1:-900}" rate="${2:-0.5}"
  log "SLO burn: доля ошибок ${rate} на ${dur}s. Burn rate 1h доступности вырастет выше 14.4;"
  log "SLOErrorBudgetBurnPage (critical) ожидается примерно через 10-15 минут (окна 1h и 5m + for 2m)."
  log "Параллельно сработает симптомный DemoAppHigh5xxRate — сравните тайминги на дашборде Demo App SLO."
  trap 'chaos_api DELETE >/dev/null; log "chaos-режим сброшен"' EXIT INT TERM
  det_begin slo
  chaos_api POST "{\"error_rate\": ${rate}, \"extra_latency_ms\": 0, \"duration_s\": ${dur}}"
  watch_progress "${dur}" SLOErrorBudgetBurnPage 'max(slo:burn_rate:ratio_rate1h{slo="demo-app-availability"})'
  det_finish
  log "Остаток бюджета (30d): $(vm_scalar 'slo:error_budget_remaining:ratio{slo="demo-app-availability"}' | awk '{ printf "%.1f%%", $1 * 100 }')"
}

logs_alert_firing() {
  # logs_alert_firing ALERTNAME — алерт firing в vmalert-logs (правила по логам)
  incurl http://vmalert-logs:8880/api/v1/alerts \
    | jq -e --arg a "$1" '[.data.alerts[] | select(.name == $a and .state == "firing")] | length > 0' >/dev/null
}

cmd_ssh() {
  local attempts="${1:-15}" port="${SSH_PORT:-22}" i n
  [[ "${attempts}" =~ ^[0-9]+$ && "${attempts}" -ge 10 && "${attempts}" -le 50 ]] || die "число попыток: 10..50"
  require_cmd ssh
  log "SSH: ${attempts} входов несуществующим пользователем на 127.0.0.1:${port}."
  log "Безопасно: fail2ban не банит 127.0.0.0/8 (ignoreip), ufw не ограничивает loopback."
  det_begin ssh
  for i in $(seq "${attempts}"); do
    ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
      -o ConnectTimeout=5 -o LogLevel=ERROR -p "${port}" "obs-chaos-invalid-${i}@127.0.0.1" true \
      >/dev/null 2>&1 || true
  done
  log "Попытки отправлены. Жду доставки journald -> Alloy -> VictoriaLogs..."
  sleep 20
  n="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode 'query=_time:5m {job="systemd-journal", unit="ssh.service"} "Invalid user" | stats count() as n' \
    | jq -r '.n // "0"' || echo 0)"
  log "VictoriaLogs: записей \"Invalid user\" за 5 минут: ${n}"
  wait_until 300 15 "vmalert-logs: SSHBruteForceDetected firing" logs_alert_firing SSHBruteForceDetected || true
  det_finish
  log "Запрос в Grafana Explore (VictoriaLogs): {unit=\"ssh.service\"} \"Invalid user\" | extract \"from <ip> port \""
}

cmd_basic_auth() {
  local n="${1:-30}" i code got
  [[ "${n}" =~ ^[0-9]+$ && "${n}" -ge 20 && "${n}" -le 100 ]] || die "число запросов: 20..100 (порог алерта — 20 за 2 минуты)"
  log "Basic Auth: ${n} запросов с неверным паролем к https://alerts.${LAB_DOMAIN}/ (через ${EDGE_IP})."
  log "Безопасно: пользователь выдуманный, fail2ban на nginx не настроен (только sshd), с VM адрес в allowlist."
  det_begin basic-auth
  # Один процесс-источник: все запросы с одного адреса (stats by remote_addr).
  for i in $(seq "${n}"); do
    creds="obs-chaos:wrong-${i}"  # gitleaks:allow — намеренно неверный пароль учебной атаки
    code="$(curl -sS -o /dev/null -m 5 -w '%{http_code}' --cacert "${CA_FILE}" -u "${creds}" \
      --resolve "alerts.${LAB_DOMAIN}:443:${EDGE_IP}" "https://alerts.${LAB_DOMAIN}/chaos-basic-auth" 2>/dev/null || echo 000)"
    [[ "${code}" == 401 ]] || { warn "ответ ${code} вместо 401 (403 — адрес вне allowlist; 000 — TLS/сеть)"; break; }
  done
  log "Запросы отправлены. Жду доставки docker -> Alloy -> VictoriaLogs..."
  sleep 15
  got="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode 'query=_time:5m {service="nginx"} status:=401 | stats count() as n' \
    | jq -r '.n // "0"' || echo 0)"
  log "VictoriaLogs: ответов 401 за 5 минут: ${got}"
  wait_until 300 15 "vmalert-logs: EdgeBasicAuthBruteForce firing" logs_alert_firing EdgeBasicAuthBruteForce || true
  det_finish
  log "Запрос в Grafana Explore (VictoriaLogs): {service=\"nginx\"} status:=401 | stats by (remote_addr) count()"
}

am_notifications() {
  # сумма alertmanager_notifications(_failed)_total для интеграции: am_notifications METRIC INTEGRATION
  incurl http://alertmanager:9093/metrics \
    | awk -v m="$1" -v i="integration=\"$2\"" '$1 ~ "^"m"\\{" && index($1, i) { s += $2 } END { printf "%d", s }'
}

mailpit_has() {
  # mailpit_has TEST_ID SUBJECT_PREFIX
  incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=$1" \
    | jq -e --arg p "$2" '[.messages[]? | select(.Subject | startswith($p))] | length > 0' >/dev/null
}

e2e_cleanup() {
  [[ -n "${E2E_PUSHER_PID}" ]] && kill "${E2E_PUSHER_PID}" 2>/dev/null
  [[ -n "${E2E_ID}" ]] && vm_import "obs_chaos_e2e_trigger{test_id=\"${E2E_ID}\"} 0" >/dev/null 2>&1
  return 0
}

cmd_alert_e2e() {
  local timeout="${1:-180}" id mode base_total=0 base_failed=0
  id="e2e-$(date +%s)"
  E2E_ID="${id}"
  mode="telegram"
  [[ "${ALERTMANAGER_CONFIG}" == "alertmanager.offline.yml" ]] && mode="mailpit"
  log "Сквозной тест доставки: test_id=${id}, канал=${mode}"
  if [[ "${mode}" == "telegram" ]]; then
    base_total="$(am_notifications alertmanager_notifications_total telegram)"
    base_failed="$(am_notifications alertmanager_notifications_failed_total telegram)"
  fi

  det_begin alert-e2e
  ( while :; do vm_import "obs_chaos_e2e_trigger{test_id=\"${id}\"} 1" >/dev/null 2>&1 || true; sleep 10; done ) &
  E2E_PUSHER_PID=$!
  trap e2e_cleanup EXIT INT TERM

  wait_until "${timeout}" 5 "vmalert: ChaosE2ETest firing" e2e_firing_in_vmalert "${id}"
  wait_until 90 5 "Alertmanager получил алерт" e2e_in_alertmanager "${id}"
  if [[ "${mode}" == "mailpit" ]]; then
    wait_until 90 5 "Mailpit: письмо [FIRING]" mailpit_has "${id}" "[FIRING"
  else
    wait_until 90 5 "Telegram: Alertmanager отправил уведомление (+1)" \
      e2e_telegram_sent "$(( base_total + 1 ))"
  fi

  det_finish
  log "Снимаю триггер -> ожидаем RESOLVED"
  e2e_cleanup
  E2E_PUSHER_PID=""
  wait_until "${timeout}" 5 "vmalert: алерт больше не firing" e2e_not_firing_in_vmalert "${id}"
  if [[ "${mode}" == "mailpit" ]]; then
    wait_until 120 5 "Mailpit: письмо [RESOLVED]" mailpit_has "${id}" "[RESOLVED"
    log "Письма: https://alerts.${LAB_DOMAIN}/mailpit/ (поиск: ${id})"
  else
    wait_until 120 5 "Telegram: отправлено уведомление RESOLVED (+2)" \
      e2e_telegram_sent "$(( base_total + 2 ))"
    local failed_now
    failed_now="$(am_notifications alertmanager_notifications_failed_total telegram)"
    if (( failed_now > base_failed )); then
      fail "есть ошибки отправки в Telegram (+$(( failed_now - base_failed ))) — см. README Troubleshooting #9"
      return 1
    fi
    log "Проверьте чат Telegram: два сообщения ChaosE2ETest (FIRING и RESOLVED) с test_id=${id}"
  fi
  trap - EXIT INT TERM
}

e2e_firing_in_vmalert() {
  incurl http://vmalert:8880/api/v1/alerts \
    | jq -e --arg id "$1" '[.data.alerts[] | select(.labels.test_id == $id and .state == "firing")] | length > 0' >/dev/null
}

e2e_not_firing_in_vmalert() { ! e2e_firing_in_vmalert "$1"; }

e2e_in_alertmanager() {
  incurl -G http://alertmanager:9093/api/v2/alerts --data-urlencode "filter=test_id=\"$1\"" \
    | jq -e 'length > 0' >/dev/null
}

e2e_telegram_sent() {
  (( $(am_notifications alertmanager_notifications_total telegram) >= $1 ))
}

cmd_correlation() {
  local rid code rows
  rid="corr-$(date +%s)-${RANDOM}"
  log "Запрос через nginx (TLS) с X-Request-ID: ${rid} -> /api/error?code=500"
  code="$(curl -sS -o /dev/null -w '%{http_code}' --cacert "${CA_FILE}" \
    --resolve "app.${LAB_DOMAIN}:443:${EDGE_IP}" -H "X-Request-ID: ${rid}" \
    "https://app.${LAB_DOMAIN}/api/error?code=500")"
  log "Ответ: HTTP ${code}. Жду доставки логов (Alloy -> VictoriaLogs)..."
  sleep 15
  rows="$(incurl -G http://victorialogs:9428/select/logsql/query \
    --data-urlencode "query=_time:15m request_id:=\"${rid}\" | fields _time, service, detected_level, status, _msg" || true)"
  if [[ -z "${rows}" ]]; then
    fail "логи с request_id=${rid} не найдены (подождите ещё 30 с и повторите запрос из инструкции ниже)"
  else
    printf '%s\n' "${rows}" | jq -r '"    \(._time)  \(.service)  [\(.detected_level)]  status=\(.status // "-")  \(._msg)"'
    ok "найдено записей: $(printf '%s\n' "${rows}" | grep -c .) (ожидается >= 2: nginx и demo-app)"
  fi
  cat <<EOF

  Как найти этот запрос в Grafana:
    1) Дашборд Logs Explorer:
       https://grafana.${LAB_DOMAIN}/d/obs-logs-explorer?var-request_id=${rid}
    2) Или Explore -> источник VictoriaLogs -> запрос (LogsQL):
       request_id:="${rid}"
    3) Время запроса: $(date '+%F %T %Z') — сузьте диапазон до ±5 минут.
EOF
}

[[ $# -ge 1 ]] || usage
action="$1"
shift
case "${action}" in
  health) exec "${STACK_DIR}/scripts/verify.sh" ;;
  cpu) cmd_cpu "$@" ;;
  disk) cmd_disk "$@" ;;
  app-down) cmd_app_down "$@" ;;
  errors) cmd_errors "$@" ;;
  latency) cmd_latency "$@" ;;
  slo) cmd_slo "$@" ;;
  ssh) cmd_ssh "$@" ;;
  basic-auth) cmd_basic_auth "$@" ;;
  cardinality) cmd_cardinality "$@" ;;
  report) det_report ;;
  status) chaos_api GET ;;
  reset) chaos_api DELETE ;;
  alert-e2e) cmd_alert_e2e "$@" ;;
  correlation) cmd_correlation ;;
  *) usage ;;
esac
```

</details>

<details>
<summary><code>scripts/deadman-ping.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/deadman-ping.sh — внешний dead man's switch (ADR-0012). Где: [VM].
#
# Раз в минуту (systemd: obs-deadman.timer) спрашивает Alertmanager, жива ли
# цепочка алертинга, и сообщает об этом внешнему heartbeat-сервису
# (healthchecks.io, Better Stack Heartbeats и аналоги):
#   цепочка жива           -> GET  <url>       «всё хорошо»;
#   цепочка рвётся 2 такта -> POST <url>/fail  с причиной в теле: инцидент сразу;
#   VM, Docker или таймер мертвы -> запросов нет — сервис поднимет инцидент
#                            по ПРОПАЖЕ пинга (period 1 min + grace 5 min).
#
# «Цепочка жива» означает, что в Alertmanager одновременно:
#   * есть Watchdog      — vmalert вычисляет правила в VictoriaMetrics и доставляет
#                          алерты в Alertmanager;
#   * есть LogsWatchdog  — то же для vmalert-logs и VictoriaLogs;
#   * НЕТ активного (не заглушённого) AlertmanagerNotificationsFailing — иначе
#     Alertmanager не может доставить уведомление и о беде не узнает никто.
# Пропавший Watchdog Alertmanager держит до endsAt (≈ 4 интервала группы, 4 мин),
# поэтому смерть vmalert видна внешнему сервису за ~4–6 мин.
#
# URL — секрет (кто его знает, может «пинговать» за стенд):
# .generated/secrets/deadman_url, его кладёт Terraform (переменная deadman_url).
# Пусто — switch выключен: скрипт пишет obs_deadman_configured 0 и выходит с 0,
# make verify / make doctor об этом предупреждают.
#
# Использование:
#   ./scripts/deadman-ping.sh              # проверка + пинг (так зовёт systemd)
#   ./scripts/deadman-ping.sh --dry-run    # только решение, без запросов наружу (make deadman-check)
#   ./scripts/deadman-ping.sh --test-fail  # учебный /fail: убедиться, что внешний канал будит
#                                          # (следующий плановый пинг через минуту снимет инцидент)
# Переменные окружения:
#   DEADMAN_FAIL_MODE=suffix|none   none — при беде просто молчать (сервисы без /fail)
#   DEADMAN_FAIL_AFTER=2            сколько тактов подряд беда, прежде чем слать /fail
#                                   (рестарт Alertmanager на make deploy не должен будить)
#   DEADMAN_BLOCKING_ALERTS="AlertmanagerNotificationsFailing"  через пробел
# Метрики (node_exporter textfile, obs_deadman.prom): obs_deadman_configured,
#   obs_deadman_healthy, obs_deadman_unhealthy_streak, obs_deadman_ping_ok,
#   obs_deadman_last_run_timestamp_seconds, obs_deadman_last_ping_timestamp_seconds.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd curl jq docker

MODE="${1:-run}"
URL_FILE="${STACK_DIR}/.generated/secrets/deadman_url"
FAIL_MODE="${DEADMAN_FAIL_MODE:-suffix}"
FAIL_AFTER="${DEADMAN_FAIL_AFTER:-2}"
BLOCKING="${DEADMAN_BLOCKING_ALERTS:-AlertmanagerNotificationsFailing}"
PROM="${TEXTFILE_DIR}/obs_deadman.prom"

case "${MODE}" in
  run | --dry-run | --test-fail) ;;
  *) echo "использование: $0 [--dry-run|--test-fail]" >&2; exit 2 ;;
esac
[[ "${FAIL_MODE}" == suffix || "${FAIL_MODE}" == none ]] || die "DEADMAN_FAIL_MODE: suffix или none"
[[ "${FAIL_AFTER}" =~ ^[1-9][0-9]*$ ]] || die "DEADMAN_FAIL_AFTER: целое ≥ 1"

url=""
[[ -r "${URL_FILE}" ]] && url="$(tr -d '[:space:]' <"${URL_FILE}")"

# Значение метрики из прошлого запуска (состояние живёт в том же textfile).
prev() { awk -v m="$1" '$1 == m { print $2; exit }' "${PROM}" 2>/dev/null || true; }

# Причины «цепочка не жива», по одной на строку; пусто — всё хорошо.
assess() {
  local alerts
  # wget внутри контейнера Alertmanager: порт наружу не опубликован, а одноразовый
  # toolbox каждую минуту плодил бы новые контейнеры (и ряды cAdvisor).
  if ! alerts="$(dc exec -T alertmanager wget -qO- -T 10 \
      'http://127.0.0.1:9093/api/v2/alerts?active=true&silenced=true&inhibited=true' 2>/dev/null)"; then
    echo "Alertmanager API не отвечает (контейнер alertmanager или сам Docker)"
    return 0
  fi
  jq -r --arg blocking "${BLOCKING}" '
    ([.[].labels.alertname] | unique) as $names
    | (["Watchdog", "LogsWatchdog"] - $names
       | .[] | "нет \(.) в Alertmanager: цепочка правил -> Alertmanager разорвана")
    , (.[] | select(.status.state == "active")
       | select(.labels.alertname | IN($blocking | split(" ") | .[]))
       | "активен \(.labels.alertname)\(if .labels.integration then " (" + .labels.integration + ")" else "" end): уведомления не доставляются")
  ' <<<"${alerts}" 2>/dev/null || echo "ответ Alertmanager API не разобран (jq)"
}

# Запрос к сервису. URL — через конфиг curl (-K), чтобы секрет не светился в ps.
# stderr копим и показываем только при окончательной неудаче: с -S curl печатает строку
# и про переходную ошибку, поэтому успешный ретрай оставлял в журнале obs-deadman
# «curl: (22) ... 503», хотя запрос в итоге прошёл, — а runbook отправляет туда смотреть.
ping_service() {  # ping_service SUFFIX [ТЕЛО]
  local target="${url}$1" err rc=0
  err="$(
    if [[ $# -ge 2 ]]; then
      curl -fsS -m 10 --retry 2 --retry-max-time 30 -o /dev/null \
        -K <(printf 'url = "%s"\n' "${target}") --data-binary @- <<<"$2" 2>&1
    else
      curl -fsS -m 10 --retry 2 --retry-max-time 30 -o /dev/null \
        -K <(printf 'url = "%s"\n' "${target}") 2>&1
    fi
  )" || rc=$?
  (( rc == 0 )) || printf '%s\n' "${err}" >&2
  return "${rc}"
}

write_metrics() {  # write_metrics CONFIGURED [HEALTHY STREAK PING_OK LAST_PING]
  local body now
  now="$(date +%s)"
  body="# HELP obs_deadman_configured 1 if the external dead man's switch URL is set (ADR-0012).
# TYPE obs_deadman_configured gauge
obs_deadman_configured $1
# HELP obs_deadman_last_run_timestamp_seconds Unix time of the last deadman-ping.sh run.
# TYPE obs_deadman_last_run_timestamp_seconds gauge
obs_deadman_last_run_timestamp_seconds ${now}"
  if [[ "$1" == 1 ]]; then
    body+="
# HELP obs_deadman_healthy 1 if Watchdog and LogsWatchdog are in Alertmanager and no blocking alert is active.
# TYPE obs_deadman_healthy gauge
obs_deadman_healthy $2
# HELP obs_deadman_unhealthy_streak Consecutive runs with a broken alerting chain.
# TYPE obs_deadman_unhealthy_streak gauge
obs_deadman_unhealthy_streak $3
# HELP obs_deadman_ping_ok 1 if the last request to the external service succeeded (or none was due).
# TYPE obs_deadman_ping_ok gauge
obs_deadman_ping_ok $4
# HELP obs_deadman_last_ping_timestamp_seconds Unix time of the last request accepted by the external service.
# TYPE obs_deadman_last_ping_timestamp_seconds gauge
obs_deadman_last_ping_timestamp_seconds $5"
  fi
  write_textfile_metrics obs_deadman "${body}"
}

# ----------------------------- не настроен -----------------------------------
if [[ -z "${url}" ]]; then
  case "${MODE}" in
    run) write_metrics 0; exit 0 ;;
    --dry-run) warn "dead man's switch выключен: задайте deadman_url (terraform.tfvars или TF_VAR_deadman_url) и make apply — ADR-0012"; exit 0 ;;
    --test-fail) die "dead man's switch выключен: нечего проверять (deadman_url пуст)" ;;
  esac
fi
[[ "${url}" == https://* ]] || die "${URL_FILE}: ожидается https://-URL"

# ----------------------------- учебный /fail ---------------------------------
if [[ "${MODE}" == --test-fail ]]; then
  [[ "${FAIL_MODE}" == suffix ]] || die "DEADMAN_FAIL_MODE=none: сервис без /fail. Проверка: sudo systemctl stop obs-deadman.timer на grace-период, затем start"
  ping_service /fail "obs-lab: учебная проверка внешнего канала (make deadman-test), $(date -u +%FT%TZ)" \
    || die "внешний сервис не принял /fail: проверьте URL и исходящий HTTPS с VM"
  log "Отправлен учебный /fail. Внешний сервис должен прислать уведомление «down» по своему каналу;"
  log "следующий плановый пинг таймера (≤ 1 мин) переведёт проверку обратно в «up»."
  exit 0
fi

# ----------------------------- оценка и пинг ---------------------------------
reasons="$(assess)"
prev_healthy="$(prev obs_deadman_healthy)"
prev_streak="$(prev obs_deadman_unhealthy_streak)"
last_ping="$(prev obs_deadman_last_ping_timestamp_seconds)"
[[ "${prev_streak}" =~ ^[0-9]+$ ]] || prev_streak=0
if [[ -z "${reasons}" ]]; then
  healthy=1 streak=0
else
  healthy=0 streak=$(( prev_streak + 1 ))
fi

if [[ "${MODE}" == --dry-run ]]; then
  if (( healthy )); then
    ok "цепочка алертинга жива: таймер отправил бы «всё хорошо»"
  else
    warn "цепочка алертинга рвётся (такт ${streak} из ${FAIL_AFTER} до /fail):"
    sed 's/^/        /' <<<"${reasons}" >&2
  fi
  when="никогда"
  [[ "${last_ping:-0}" =~ ^[1-9][0-9]*$ ]] && when="$(date -d "@${last_ping}" '+%F %T %Z' 2>/dev/null || echo "${last_ping}")"
  log "Пинг не отправлялся (--dry-run). Последний запрос, принятый сервисом: ${when}"
  exit 0
fi

# Первые такты беды (streak < FAIL_AFTER) и режим none — молчим: сервис ждёт grace.
ping_ok=1 sent=0 rc=0
if (( healthy )); then
  sent=1
  ping_service "" || ping_ok=0
elif (( streak >= FAIL_AFTER )) && [[ "${FAIL_MODE}" == suffix ]]; then
  sent=1
  ping_service /fail "obs-lab: цепочка алертинга рвётся ${streak} такт(а) подряд:
${reasons}" || ping_ok=0
fi
if (( sent && ping_ok )); then last_ping="$(date +%s)"; fi

# Журнал — только смены состояния и ошибки: строка в минуту никому не нужна.
if [[ "${healthy}" != "${prev_healthy:-1}" ]]; then
  if (( healthy )); then log "цепочка алертинга снова жива"; else log "цепочка алертинга рвётся: ${reasons//$'\n'/; }"; fi
fi
if (( ! ping_ok )); then
  fail "внешний сервис не принял запрос (сеть, DNS или URL): пинги не доходят — DeadManSwitchPingFailing"
  rc=1
fi
write_metrics 1 "${healthy}" "${streak}" "${ping_ok}" "${last_ping:-0}"
exit "${rc}"
```

</details>

<details>
<summary><code>scripts/detection-model.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/detection-model.sh — модель времени обнаружения: верхняя граница задержки
# от сбоя до доставленного уведомления для каждого алерта. Каждое слагаемое —
# ровно одна ручка конфигурации, поэтому любое изменение конфига видно как
# изменение числа (README 2.9, ADR-0010):
#   S  scrape_interval job-ов, от которых зависит выражение (сбой -> сэмпл в TSDB)
#   R  слои recording rules под выражением: каждый слой — свой такт и свой evalDelay
#   D  -rule.evalDelay vmalert (данные моложе D не видны)
#   G  interval группы правил, иначе -evaluationInterval (ожидание такта оценки)
#   W  накопление окна выражения ([5m], *_rate1h, *_5m) — оценка сверху
#   F  for: правила, округлённое вверх до такта G (pending -> firing)
#   N  group_wait маршрута Alertmanager (firing -> первое уведомление новой группы)
# Граница без окна: S + R + D + G + ceil(F/G)*G + N; с окном: + W.
#
# Модель СТРОГАЯ — молчаливых умолчаний нет (ревью 1.3: из-за подстановки
# глобального интервала две строки таблицы тихо занижали границу):
#   * job-ы разрешаются транзитивно — через recording rules — по ОБОИМ scrape-конфигам
#     (vmagent.yml и сторож configs/victoriametrics/scrape.yml); S — худший интервал;
#   * не разрешился job — ошибка, пока алерт не описан явно в ci/detection-jobs.txt
#     (с причиной); устаревшая запись там — тоже ошибка;
#   * -rule.evalDelay и -evaluationInterval обоих vmalert и global scrape_interval
#     обоих scrape-конфигов должны быть заданы явно — апстримные дефолты не берутся;
#   * в ветвях `or` верхнего уровня алерт срабатывает по самой быстрой ветви
#     (min), внутри ветви — по самой медленной части (max); хвост `unless` не ждём.
# Окна max/last/present_over_time обнаружение не задерживают и в W не входят.
#
#   ./scripts/detection-model.sh                 # таблица Markdown по всем алертам
#   ./scripts/detection-model.sh --tsv           # alert|severity|S|R|D|G|W|F|N|без окна|с окном|job|маршрут
#   ./scripts/detection-model.sh --alert NAME    # ключ=значение для первого правила с этим именем
#   ./scripts/detection-model.sh --check         # make lint (model): разрешимость, явные флаги, бюджеты
# Нужны только bash/awk/sed/grep. Где: [HOST], [VM], CI.
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
MODE="${1:---markdown}"
ALERT="${2:-}"
SCRAPE_CFGS=(configs/vmagent/vmagent.yml configs/victoriametrics/scrape.yml)
COMPOSE="docker-compose.yml"
AM_CFG="configs/alertmanager/alertmanager.yml"
JOBMAP="ci/detection-jobs.txt"
SCENARIOS="tests/e2e/scenarios.txt"

DUR_AWK='function dur(d,   s, n, u) { s = 0
  while (match(d, /^[0-9]+[smhdw]/)) { n = substr(d, 1, RLENGTH - 1) + 0; u = substr(d, RLENGTH, 1)
    s += n * (u == "s" ? 1 : u == "m" ? 60 : u == "h" ? 3600 : u == "d" ? 86400 : 604800); d = substr(d, RLENGTH + 1) }
  return s }'

# ---- S: "job секунды файл"; файл без global scrape_interval — строка "! файл" -----
scrape_intervals() {
  local f
  for f in "${SCRAPE_CFGS[@]}"; do
    awk "${DUR_AWK}"'
      /^global:/ { g = 1; next }
      /^[a-z_]+:/ { g = 0 }
      g && /^  scrape_interval:/ { gl = dur($2) }
      /^  - job_name:/ { if (job != "") print job, (ji != "" ? ji : gl), FILENAME; job = $3; ji = "" }
      job != "" && /^    scrape_interval:/ { ji = dur($2) }
      END { if (gl == "") { print "!", FILENAME; exit } if (job != "") print job, (ji != "" ? ji : gl), FILENAME }
    ' "${f}"
  done
}

# ---- D и G: "сервис evalDelay evaluationInterval" (MISSING — флаг не задан явно) ---
vmalert_settings() {
  awk "${DUR_AWK}"'
    /^  [a-z0-9-]+:[[:space:]]*$/ { if (svc != "") print svc, ed, ei; svc = ""
      name = $1; sub(":", "", name)
      if (name == "vmalert" || name == "vmalert-logs") { svc = name; ed = "MISSING"; ei = "MISSING" } }
    svc != "" && /-rule\.evalDelay=/ { v = $0; sub(/.*-rule\.evalDelay=/, "", v); ed = dur(v) }
    svc != "" && /-evaluationInterval=/ { v = $0; sub(/.*-evaluationInterval=/, "", v); ei = dur(v) }
    END { if (svc != "") print svc, ed, ei }
  ' "${COMPOSE}"
}

# ---- N: маршруты Alertmanager по порядку: "receiver<TAB>group_wait<TAB>матчер;матчер" ---
am_routes() {
  awk "${DUR_AWK}"'
    function flush() { if (rcv != "") print rcv "\t" (gw == "" ? top : gw) "\t" m; rcv = ""; gw = ""; m = "" }
    /^route:/ { in_r = 1; next }
    in_r && /^[a-z_]+:/ { flush(); in_r = 0 }
    in_r && /^  group_wait:/ { top = dur($2) }
    in_r && /^    - receiver:/ { flush(); rcv = $3 }
    in_r && rcv != "" && /^      group_wait:/ { gw = dur($2) }
    in_r && rcv != "" && /^        - [a-z_]+(=|=~)"/ { v = $0; sub(/^ *- /, "", v); m = (m == "" ? v : m ";" v) }
    END { flush(); print "__top__\t" top "\t" }
  ' "${AM_CFG}"
}

# ---- правила: "тип<TAB>файл<TAB>группа<TAB>interval<TAB>имя<TAB>for<TAB>severity<TAB>expr" ----
alert_rules() {
  awk '
    function emit() { if (name != "") { gsub(/[[:space:]]+/, " ", ex)
      print kind "\t" rf "\t" grp "\t" gi "\t" name "\t" fr "\t" sev "\t" ex } name = "" }
    FNR == 1 { emit(); grp = ""; gi = "" }
    /^  - name:/ { emit(); grp = $3; gi = ""; next }
    /^    interval:/ { gi = $2; next }
    /^      - (alert|record):/ { emit(); inex = 0; kind = $2; sub(":", "", kind)
      name = $3; rf = FILENAME; fr = "0s"; sev = "-"; ex = ""; next }
    name == "" { next }
    inex && (/^          / || /^[[:space:]]*$/) { ex = ex " " $0; next }
    { inex = 0 }
    /^        expr:/ { v = $0; sub(/^        expr:[[:space:]]*/, "", v)
      if (v ~ /^[|>][-+]?$/) { inex = 1; ex = "" } else { ex = v }; next }
    /^        for:/ { fr = $2; next }
    /^          severity:/ { sev = $2; next }
    END { emit() }
  ' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml
}

model_tsv() {
  local si vs routes jm
  si="$(scrape_intervals)"
  vs="$(vmalert_settings)"
  routes="$(am_routes)"
  jm="$(sed 's/#.*//' "${JOBMAP}" 2>/dev/null | awk 'NF >= 2 { print $1 "\t" $2 }' || true)"
  alert_rules | awk -F'\t' -v si="${si}" -v vs="${vs}" -v routes="${routes}" -v jm="${jm}" -v jmfile="${JOBMAP}" "${DUR_AWK}"'
    # RSTART/RLENGTH глобальны: dur() внутри цикла их перетирает — сдвиг считаем до вызова.
    function maxwin(e,   w, m, t, nx, v) { w = 0
      gsub(/(max|last|present)_over_time\([^()]*\[[0-9smhdw:]+\]\)/, "X", e)
      t = e
      while (match(t, /\[[0-9]+[smhdw][0-9smhdw]*(:[0-9smhdw]*)?\]/)) {
        m = substr(t, RSTART + 1, RLENGTH - 2); nx = RSTART + RLENGTH; sub(/:.*/, "", m)
        v = dur(m); if (v > w) w = v; t = substr(t, nx) }
      t = e; gsub(/"[^"]*"/, "", t)
      while (match(t, /(rate|count|_)[0-9]+[smhd]([^a-zA-Z0-9_]|$)/)) {
        m = substr(t, RSTART, RLENGTH); nx = RSTART + RLENGTH; sub(/^(rate|count|_)/, "", m); sub(/[^0-9smhd]$/, "", m)
        v = dur(m); if (v > w) w = v; t = substr(t, nx) }
      return w }
    # Имена с двоеточием вне кавычек — кандидаты в recording rules (уровень:метрика:операции).
    function deps(e,   t, out, nx) { out = ""; t = e; gsub(/"[^"]*"/, "", t)
      while (match(t, /[a-zA-Z_][a-zA-Z0-9_]*:[a-zA-Z0-9_:]*[a-zA-Z0-9_]/)) {
        out = out " " substr(t, RSTART, RLENGTH); nx = RSTART + RLENGTH; t = substr(t, nx) }
      return out }
    # Прямые ссылки на job: job="X" и job=~"A|B" (по известным job-ам); job!= игнорируем.
    function jobs(e, ctx,   t, m, v, nx, op, k, j, hit) { out_j = ""; t = e
      while (match(t, /job[[:space:]]*(=~|=)[[:space:]]*"[^"]*"/)) {
        m = substr(t, RSTART, RLENGTH); nx = RSTART + RLENGTH; t = substr(t, nx)
        op = (m ~ /=~/) ? "=~" : "="; v = m; sub(/^[^"]*"/, "", v); sub(/"$/, "", v)
        if (op == "=") { if (v in SI) out_j = out_j " " v; else ERR[++ne] = ctx ": неизвестный job \"" v "\" (нет ни в одном scrape-конфиге)" }
        else { hit = 0; for (j in SI) if (j ~ ("^(" v ")$")) { out_j = out_j " " j; hit = 1 }
          if (!hit) ERR[++ne] = ctx ": регулярка job=~\"" v "\" не совпала ни с одним job" } }
      return out_j }
    # Ветви верхнего уровня: `or` вне скобок и кавычек; после `unless` — не ждём.
    function branches(e, B,   i, n, ch, d, q, start, nb, low) { n = length(e); d = 0; q = 0; start = 1; nb = 0
      for (i = 1; i <= n; i++) { ch = substr(e, i, 1)
        if (q) { if (ch == "\"") q = 0; continue }
        if (ch == "\"") { q = 1; continue }
        if (ch == "(" || ch == "{" || ch == "[") { d++; continue }
        if (ch == ")" || ch == "}" || ch == "]") { d--; continue }
        if (d == 0 && ch == " ") { low = substr(e, i, 8)
          if (low ~ /^ or[ (]/) { B[++nb] = substr(e, start, i - start); start = i + 4 }
          else if (low ~ /^ unless[ (]/) { B[++nb] = substr(e, start, i - start); return nb } } }
      B[++nb] = substr(e, start); return nb }
    function constant(e,   t) { t = e; gsub(/vector\([0-9.]+\)/, "", t); gsub(/[0-9.]+/, "", t)
      gsub(/[[:space:]()<>=!+*\/-]/, "", t); gsub(/(and|or|unless|bool)/, "", t); return t == "" }
    # Цепочка recording rules: задержка слоёв (каждый — свой такт и evalDelay), окно (CHW)
    # и транзитивные job-ы (CHJ).
    function chain(n, depth,   k, i, ds, best, bw, bj, dd) {
      if (depth > 6) { CHW = 0; CHJ = ""; return 0 }
      best = 0; bw = 0; bj = RJOBS[n]
      k = split(RDEPS[n], ds, " ")
      for (i = 1; i <= k; i++) if ((ds[i] in RG) && ds[i] != n) {
        dd = chain(ds[i], depth + 1); if (dd > best) best = dd; if (CHW > bw) bw = CHW; bj = bj " " CHJ }
      CHW = (RW[n] > bw) ? RW[n] : bw; CHJ = bj
      return RD[n] + RG[n] + best }
    function maxint(list,   k, i, a, m) { m = -1; k = split(list, a, " ")
      for (i = 1; i <= k; i++) if (a[i] in SI && SI[a[i]] > m) m = SI[a[i]]
      return m }
    function uniq(list,   k, i, a, seen, o) { o = ""; k = split(list, a, " ")
      for (i = 1; i <= k; i++) if (!(a[i] in seen)) { seen[a[i]] = 1; o = (o == "" ? a[i] : o "," a[i]) }
      return o }
    function route(a, sev,   i, n, parts, f, k, ms, mm, ok, j, lhs, rhs, op, val) {
      n = split(routes, parts, "\n")
      for (i = 1; i <= n; i++) {
        split(parts[i], f, "\t")
        if (f[1] == "__top__") { RT = "по умолчанию"; return f[2] }
        k = split(f[3], ms, ";"); ok = 1
        for (j = 1; j <= k; j++) {
          mm = ms[j]; op = (mm ~ /=~/) ? "=~" : "="
          lhs = mm; sub(/=.*/, "", lhs); rhs = mm; sub(/^[a-z_]+=~?"/, "", rhs); sub(/"$/, "", rhs)
          val = (lhs == "alertname") ? a : (lhs == "severity") ? sev : ""
          if (op == "=" && val != rhs) ok = 0
          if (op == "=~" && val !~ ("^(" rhs ")$")) ok = 0
        }
        if (ok) { RT = f[3]; if (f[1] == "blackhole") return -1; return f[2] }
      }
      return 0 }
    BEGIN {
      n = split(si, L, "\n")
      for (i = 1; i <= n; i++) { split(L[i], p, " ")
        if (p[1] == "!") ERR[++ne] = p[2] ": нет явного global.scrape_interval"
        else if (p[1] != "") { SI[p[1]] = p[2]; SF[p[1]] = p[3] } }
      n = split(vs, L, "\n")
      for (i = 1; i <= n; i++) { split(L[i], p, " "); if (p[1] == "") continue
        if (p[2] == "MISSING") ERR[++ne] = "docker-compose.yml: у " p[1] " нет явного -rule.evalDelay"
        if (p[3] == "MISSING") ERR[++ne] = "docker-compose.yml: у " p[1] " нет явного -evaluationInterval"
        ED[p[1]] = p[2] + 0; EI[p[1]] = p[3] + 0 }
      n = split(jm, L, "\n")
      for (i = 1; i <= n; i++) { split(L[i], p, "\t"); if (p[1] == "") continue; JM[p[1]] = p[2] }
    }
    {
      svc = ($2 ~ /rules-logs/) ? "vmalert-logs" : "vmalert"
      g = ($4 != "") ? dur($4) : EI[svc]
      if ($1 == "record") {
        if (!($5 in RG) || g > RG[$5]) RG[$5] = g
        RD[$5] = ED[svc]; w = (svc == "vmalert-logs") ? 0 : maxwin($8); if (w > RW[$5]) RW[$5] = w
        RDEPS[$5] = RDEPS[$5] deps($8)
        if (svc != "vmalert-logs") RJOBS[$5] = RJOBS[$5] jobs($8, $2 " -> " $5)
        next
      }
      na++; AN[na] = $5; AS[na] = $7; AF[na] = dur($6); AX[na] = $8; AV[na] = svc; AG[na] = g; AFILE[na] = $2
      ALL[$5] = 1
    }
    END {
      for (a in JM) if (!(a in ALL)) ERR[++ne] = jmfile ": запись для несуществующего алерта " a " — удалите её"
      for (x = 1; x <= na; x++) {
        a = AN[x]; svc = AV[x]; G = AG[x]; D = ED[svc]; job = "-"
        if (svc == "vmalert-logs") { S = 0; R = 0; W = G; job = "логи" }
        else {
          nb = branches(AX[x], BR); bestfull = -1
          for (b = 1; b <= nb; b++) {
            br = BR[b]
            if (constant(br) && nb > 1) continue
            bj = jobs(br, AFILE[x] " -> " a); bR = 0; bW = maxwin(br)
            k = split(deps(br), ds, " ")
            for (i = 1; i <= k; i++) if (ds[i] in RG) { dd = chain(ds[i], 1); if (dd > bR) bR = dd; if (CHW > bW) bW = CHW; bj = bj " " CHJ }
            if (bj ~ /[^ ]/) { bS = maxint(bj); bjob = uniq(bj) }
            else if (constant(br)) { bS = 0; bjob = "нет scrape" }
            else if (a in JM) {
              if (JM[a] == "-") { bS = 0; bjob = "нет scrape" }
              else { lst = JM[a]; gsub(/,/, " ", lst)
                star = (lst == "*vmagent")
                if (star) { lst = ""; for (j in SF) if (SF[j] ~ /vmagent\.yml$/) lst = lst " " j }
                bS = maxint(lst); bjob = (star ? "все цели vmagent" : uniq(lst)) " (явно)"
                if (bS < 0) ERR[++ne] = jmfile ": у " a " неизвестный job в «" JM[a] "»" }
            }
            else { ERR[++ne] = AFILE[x] " -> " a ": job не разрешается ни в выражении, ни через recording rules — опишите алерт в " jmfile " (job или «-», если scrape нет) с причиной"; bS = 0; bjob = "?" }
            full = bS + bR + bW
            if (bestfull < 0 || full < bestfull) { bestfull = full; S = bS; R = bR; W = bW; job = bjob }
          }
          if (bestfull < 0) { S = 0; R = 0; W = 0; job = "нет scrape" }
        }
        F = (AF[x] > 0) ? int((AF[x] + G - 1) / G) * G : 0
        N = route(a, AS[x])
        if (N < 0) { base = -1; full = -1; rt = "blackhole" } else { base = S + R + D + G + F + N; full = base + W; rt = RT }
        OUT[x] = a "|" AS[x] "|" S "|" R "|" D "|" G "|" W "|" F "|" N "|" base "|" full "|" job "|" rt
      }
      if (ne > 0) { for (i = 1; i <= ne; i++) print "detection-model: " ERR[i] > "/dev/stderr"; exit 1 }
      for (x = 1; x <= na; x++) print OUT[x]
    }'
}

hd() {  # секунды -> 1h2m3s
  awk -v s="$1" 'BEGIN { if (s < 0) { print "—"; exit } if (s == 0) { print "0"; exit }
    h = int(s / 3600); m = int((s % 3600) / 60); x = s % 60; o = ""
    if (h) o = o h "h"; if (m) o = o m "m"; if (x) o = o x "s"; print o }'
}

check_budgets() {
  # бюджет сценария >= граница «без окна» + накопление окна для силы сбоя сценария,
  # а накопление не больше окна модели W: обещание нельзя «купить» заниженным накоплением
  local tsv rc=0 sc al budget acc _ line base w
  tsv="$1"
  while IFS=';' read -r sc al budget acc _; do
    [[ -z "${sc}" || "${sc}" == \#* ]] && continue
    line="$(awk -F'|' -v a="${al}" '$1 == a { print $10 " " $7; exit }' <<<"${tsv}")"
    if [[ -z "${line}" ]]; then echo "сценарий ${sc}: алерт ${al} не найден в правилах" >&2; rc=1; continue; fi
    read -r base w <<<"${line}"
    if ! [[ "${budget}" =~ ^[0-9]+$ && "${acc}" =~ ^[0-9]+$ ]]; then
      echo "сценарий ${sc}: бюджет и накопление — целые секунды (формат: сценарий;алерт;бюджет;накопление;сигнал)" >&2; rc=1; continue
    fi
    if (( acc > w )); then
      echo "сценарий ${sc}: накопление ${acc} с больше окна модели ${w} с для ${al}" >&2; rc=1
    elif (( base + acc > budget )); then
      echo "сценарий ${sc}: бюджет ${budget} с меньше модели ${base} с + накопление ${acc} с для ${al} — поднимите бюджет и длительность сценария или верните ручку" >&2
      rc=1
    else
      echo "сценарий ${sc}: ${al} — ${base} с + накопление ${acc} с ≤ бюджет ${budget} с"
    fi
  done <"${SCENARIOS}"
  return "${rc}"
}

case "${MODE}" in
  --tsv) model_tsv ;;
  --alert)
    [[ -n "${ALERT}" ]] || { echo "использование: $0 --alert ИМЯ" >&2; exit 2; }
    model_tsv | awk -F'|' -v a="${ALERT}" '$1 == a {
      printf "S=%s\nR=%s\nD=%s\nG=%s\nW=%s\nF=%s\nN=%s\nBASE=%s\nFULL=%s\nJOB=%s\nSEVERITY=%s\nROUTE=%s\n", $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $2, $13
      found = 1; exit } END { exit !found }'
    ;;
  --check | --check-budgets)
    tsv="$(model_tsv)" || { echo "Модель не построена: исправьте ошибки выше" >&2; exit 1; }
    echo "Модель: $(wc -l <<<"${tsv}" | tr -d ' ') правил, job разрешены, флаги vmalert и scrape-конфигов заданы явно"
    check_budgets "${tsv}"
    ;;
  --markdown)
    tsv="$(model_tsv)"
    echo "| Алерт | Severity | S scrape | R записи | D evalDelay | G такт | W окно | F for↑G | N group_wait | Без окна | С окном |"
    echo "|-------|----------|----------|----------|-------------|--------|--------|---------|--------------|----------|---------|"
    while IFS='|' read -r a sev s r d g w f n base full job _; do
      [[ "${job}" == "-" ]] && js="" || js=" (${job})"
      printf '| `%s` | %s | %s%s | %s | %s | %s | %s | %s | %s | **%s** | %s |\n' "${a}" "${sev}" \
        "$(hd "${s}")" "${js}" "$(hd "${r}")" "$(hd "${d}")" "$(hd "${g}")" "$(hd "${w}")" "$(hd "${f}")" "$(hd "${n}")" "$(hd "${base}")" "$(hd "${full}")"
    done <<<"${tsv}"
    ;;
  *) echo "использование: $0 [--markdown|--tsv|--alert ИМЯ|--check]" >&2; exit 2 ;;
esac
```

</details>

<details>
<summary><code>scripts/doctor.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/fetch-dashboards.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/fetch-dashboards.sh — загрузка community-дашбордов grafana.com по ID
# в configs/grafana/dashboards/Community/ (папка "Community" в Grafana).
#
# Где выполняется: [HOST] (нужны curl и jq), затем `make sync`.
# Использование:
#   ./scripts/fetch-dashboards.sh            # ревизии из dashboards.lock (или latest при первом запуске)
#   ./scripts/fetch-dashboards.sh --update   # обновить ревизии до последних и переписать lock
#
# Что делает с JSON:
#   * удаляет __inputs/__requires/__elements/id;
#   * заменяет ${DS_*} на datasource UID "victoriametrics" (тип prometheus);
#   * задаёт стабильный uid "community-<id>", префикс "[Community]" и тег.
# Повторный запуск идемпотентен. Ошибка одного дашборда не останавливает остальные.
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-${ROOT}/configs/grafana/dashboards/Community}"
LOCK_FILE="${OUT_DIR}/dashboards.lock"
DS_UID="${DS_UID:-victoriametrics}"
API="${GRAFANA_COM_API:-https://grafana.com/api/dashboards}"
UPDATE=false
[[ "${1:-}" == "--update" ]] && UPDATE=true

# id|имя файла  (описание)
DASHBOARDS=(
  "1860|node-exporter-full.json"           # Node Exporter Full
  "10229|victoriametrics-single.json"      # VictoriaMetrics - single-node
  "12683|victoriametrics-vmagent.json"     # VictoriaMetrics - vmagent
  "14950|victoriametrics-vmalert.json"     # VictoriaMetrics - vmalert
  "22084|victorialogs-single.json"         # VictoriaLogs - single-node
  "9628|postgresql-exporter.json"          # PostgreSQL Database (postgres_exporter)
  "13659|blackbox-http-prober.json"        # Blackbox Exporter (HTTP prober)
  "14282|cadvisor-exporter.json"           # cAdvisor exporter
  "9578|alertmanager.json"                 # Alertmanager
)

for bin in curl jq; do
  command -v "${bin}" >/dev/null 2>&1 || { echo "Нужен ${bin}" >&2; exit 1; }
done
mkdir -p "${OUT_DIR}"
touch "${LOCK_FILE}"

locked_revision() {
  awk -F'|' -v id="$1" '$1 == id { print $2 }' "${LOCK_FILE}"
}

write_lock() {
  local id="$1" rev="$2" tmp
  tmp="$(mktemp)"
  awk -F'|' -v id="${id}" '$1 != id' "${LOCK_FILE}" >"${tmp}"
  printf '%s|%s\n' "${id}" "${rev}" >>"${tmp}"
  sort -t'|' -k1,1n "${tmp}" >"${LOCK_FILE}"
  rm -f "${tmp}"
}

JQ_PROGRAM='
def fixds:
  if type == "object" then
    (if has("datasource") and (.datasource | type) == "string" and (.datasource | test("^\\$\\{DS_"))
       then .datasource = {"type": "prometheus", "uid": $ds} else . end)
    | (if has("uid") and (.uid | type) == "string" and (.uid | test("^\\$\\{DS_"))
       then .uid = $ds else . end)
  else . end;
del(.__inputs, .__requires, .__elements, .id)
| walk(fixds)
| .uid = ("community-" + $id)
| .title = ("[Community] " + (.title // ("dashboard " + $id)))
| .tags = (((.tags // []) + ["obs-lab-community"]) | unique)
| .editable = false
'

ok=0
failed=0
for entry in "${DASHBOARDS[@]}"; do
  id="${entry%%|*}"
  file="${entry#*|}"
  rev="$(locked_revision "${id}")"
  if [[ -z "${rev}" || "${UPDATE}" == "true" ]]; then
    if ! rev="$(curl -fsSL --max-time 30 "${API}/${id}" | jq -r '.revision')" || [[ -z "${rev}" || "${rev}" == "null" ]]; then
      echo "WARN: не удалось узнать ревизию дашборда ${id}" >&2
      failed=$((failed + 1))
      continue
    fi
  fi
  tmp="$(mktemp)"
  if curl -fsSL --max-time 60 "${API}/${id}/revisions/${rev}/download" -o "${tmp}" \
     && jq --arg ds "${DS_UID}" --arg id "${id}" "${JQ_PROGRAM}" "${tmp}" >"${OUT_DIR}/${file}.new"; then
    mv "${OUT_DIR}/${file}.new" "${OUT_DIR}/${file}"
    chmod 0644 "${OUT_DIR}/${file}"
    write_lock "${id}" "${rev}"
    echo "OK   ${id} rev ${rev} -> Community/${file}"
    ok=$((ok + 1))
  else
    rm -f "${OUT_DIR}/${file}.new"
    echo "WARN: не удалось скачать/обработать дашборд ${id} (rev ${rev})" >&2
    failed=$((failed + 1))
  fi
  rm -f "${tmp}"
done

echo "Готово: ${ok} успешно, ${failed} с ошибками. Ревизии зафиксированы в ${LOCK_FILE#"${ROOT}"/}."
echo "Дальше: make sync  (Grafana подхватит файлы в папку Community за ~60 с)"
[[ "${failed}" -eq 0 ]]
```

</details>

<details>
<summary><code>scripts/grafana-rbac.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/label-lint.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/label-lint.sh — статический линт измерений меток: бюджет кардинальности
# начинается до того, как правка уедет на машину (README 2.8, ADR-0010).
# Точное число рядов статически не предсказать, но «правка добавляет метку» и
# «у метки неограниченный домен значений» видно по тексту:
#   * denylist — метки, чьи значения не ограничены (id, user, email, ip, path, url,
#     request_id, trace_id, session, timestamp, message, ...): в метках метрик и
#     потоков логов запрещены; исключение — только ci/label-allowlist.txt с обоснованием;
#   * храповик — каждое НОВОЕ измерение (источник + метка) против ci/label-baseline.txt
#     требует осознанного решения: ревью домена значений, затем --update.
# Источники: app/*.py (метрики prometheus_client), vmagent.yml и targets/*.yml (target_label,
# метки целей), правила vmalert (labels:, label_set/label_replace), Alloy (метки потоков логов).
#   ./scripts/label-lint.sh            # проверка (make lint: labels)
#   ./scripts/label-lint.sh --list     # все измерения: источник<TAB>метка
#   ./scripts/label-lint.sh --update   # переписать baseline (после ревью новых меток)
# Нужны только bash/awk/sed/grep/sort/comm.
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
BASELINE="ci/label-baseline.txt"
ALLOWLIST="ci/label-allowlist.txt"
DENY='^(id|uuid|guid|user|user_id|username|email|ip|client_ip|remote_addr|addr|path|url|uri|query|request_id|trace_id|span_id|session|session_id|token|timestamp|time|message|msg|error|series_id)$'

extract() {
  # app: имя метрики и список меток определения (определение может занимать несколько строк)
  awk '
    /= *(Counter|Gauge|Histogram|Summary)\(/ { inside = 1; buf = ""; depth = 0 }
    inside {
      buf = buf " " $0; line = $0
      o = gsub(/\(/, "(", line); c = gsub(/\)/, ")", line); depth += o - c
      if (depth <= 0) {
        inside = 0; name = "?"
        if (match(buf, /"[a-zA-Z_:][a-zA-Z0-9_:]*"/)) name = substr(buf, RSTART + 1, RLENGTH - 2)
        rest = buf; sub(/buckets=\([^)]*\)/, "", rest)
        if (match(rest, /\[[^]]*\]/)) {
          l = substr(rest, RSTART + 1, RLENGTH - 2)
          while (match(l, /"[a-zA-Z_][a-zA-Z0-9_]*"/)) { print "app:" name "\t" substr(l, RSTART + 1, RLENGTH - 2); l = substr(l, RSTART + RLENGTH) }
        }
      }
    }' app/*.py

  # vmagent: target_label и ключи static labels — по job
  awk '
    /^  - job_name:/ { job = $3; inl = 0 }
    /target_label:/ { v = $0; sub(/.*target_label:[[:space:]]*/, "", v); gsub(/["\047[:space:]]/, "", v)
      if (v !~ /^__/) print "vmagent:" job "\t" v }
    inl { if (match($0, /[^ ]/) > li && $0 !~ /^[[:space:]]*-/) { k = $1; sub(/:.*/, "", k); print "vmagent:" job "\t" k; next } else inl = 0 }
    /^[[:space:]]*labels:[[:space:]]*$/ { li = match($0, /[^ ]/); inl = 1 }
  ' configs/vmagent/vmagent.yml
  # file_sd: метки целей в configs/vmagent/targets/<job>.yml
  awk '
    FNR == 1 { job = FILENAME; sub(/.*\//, "", job); sub(/\.ya?ml$/, "", job); inl = 0 }
    inl { if (match($0, /[^ ]/) > li && $0 !~ /^[[:space:]]*-/) { k = $1; sub(/:.*/, "", k); if (k !~ /^__/) print "vmagent:" job "\t" k; next } else inl = 0 }
    /^[[:space:]]*labels:[[:space:]]*$/ { li = match($0, /[^ ]/); inl = 1 }
  ' configs/vmagent/targets/*.yml

  # правила: статические метки алертов и назначения label_set/label_replace
  awk '
    function short(f) { sub(/.*\//, "", f); return f }
    # имя метки — первая строка в кавычках после первой запятой ВЕРХНЕГО уровня вызова:
    # в первом аргументе label_set(...) свои кавычки ({job="vmagent"}) и запятые
    function lbl_arg(t,   i, n, ch, d, q, rest) { d = 0; q = 0; n = length(t)
      for (i = 1; i <= n; i++) { ch = substr(t, i, 1)
        if (q) { if (ch == "\"") q = 0; continue }
        if (ch == "\"") { q = 1; continue }
        if (ch == "(" || ch == "{" || ch == "[") d++
        else if (ch == ")" || ch == "}" || ch == "]") { if (d == 0) return ""; d-- }
        else if (ch == "," && d == 0) { rest = substr(t, i + 1)
          if (match(rest, /"[a-zA-Z_][a-zA-Z0-9_]*"/)) return substr(rest, RSTART + 1, RLENGTH - 2); return "" } }
      return "" }
    /^        labels:[[:space:]]*$/ { inl = 1; next }
    inl && /^          [a-zA-Z_][a-zA-Z0-9_]*:/ { k = $1; sub(/:.*/, "", k); print "rules:" short(FILENAME) "\t" k; next }
    inl && !/^          / { inl = 0 }
    { t = $0
      while (match(t, /label_(set|replace)\(/)) {
        t = substr(t, RSTART + RLENGTH); m = lbl_arg(t)
        if (m != "") print "rules:" short(FILENAME) "\t" m } }
  ' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml

  # Alloy: метки потоков логов (каждое значение — отдельный поток VictoriaLogs)
  awk '
    /target_label[[:space:]]*=/ { v = $0; sub(/.*target_label[[:space:]]*=[[:space:]]*"/, "", v); sub(/".*/, "", v)
      if (v !~ /^__/) print "alloy\t" v }
    /(^|[^_a-z])(values|labels)[[:space:]]*=[[:space:]]*\{/ { t = $0; sub(/.*=[[:space:]]*\{/, "", t); sub(/\}.*/, "", t)
      n = split(t, kv, ","); for (i = 1; i <= n; i++) { k = kv[i]; sub(/=.*/, "", k); gsub(/[[:space:]"]/, "", k); if (k != "") print "alloy\t" k } }
  ' configs/alloy/config.alloy
}

list() { extract | LC_ALL=C sort -u; }

allowed() {  # allowed ИСТОЧНИК МЕТКА — есть ли строка в allowlist (комментарии после #)
  [[ -f "${ALLOWLIST}" ]] && sed 's/#.*//' "${ALLOWLIST}" | awk -v s="$1" -v l="$2" '$1 == s && $2 == l { f = 1 } END { exit !f }'
}

case "${1:-}" in
  --list) list ;;
  --update)
    {
      echo "# ci/label-baseline.txt — известные измерения меток (scripts/label-lint.sh --update)."
      echo "# Новая строка в диффе = новое измерение: ревьюер проверяет, что домен значений ограничен."
      list
    } >"${BASELINE}"
    echo "Обновлён ${BASELINE}: $(list | wc -l | tr -d ' ') измерений"
    ;;
  "")
    rc=0
    cur="$(list)"
    while IFS=$'\t' read -r src lbl; do
      [[ -z "${lbl}" ]] && continue
      if [[ "${lbl}" =~ ${DENY} ]] && ! allowed "${src}" "${lbl}"; then
        echo "НЕОГРАНИЧЕННАЯ МЕТКА: ${src} -> ${lbl} — у таких меток нет предела значений (каждый id/путь/IP — новый ряд)." >&2
        echo "  Уберите метку или добавьте в ${ALLOWLIST} строку «${src} ${lbl}  # почему это безопасно»." >&2
        rc=1
      fi
    done <<<"${cur}"
    [[ -f "${BASELINE}" ]] || { echo "нет ${BASELINE}: ./scripts/label-lint.sh --update" >&2; exit 1; }
    new="$(LC_ALL=C comm -23 <(printf '%s\n' "${cur}") <(grep -v '^#' "${BASELINE}" | LC_ALL=C sort -u) || true)"
    if [[ -n "${new}" ]]; then
      echo "Новые измерения меток (нет в ${BASELINE}):" >&2
      printf '  %s\n' "${new//$'\t'/ -> }" >&2
      echo "  Проверьте, что домен значений ограничен (шаблон маршрута — да, сырой URL — нет), и выполните --update." >&2
      rc=1
    fi
    gone="$(LC_ALL=C comm -13 <(printf '%s\n' "${cur}") <(grep -v '^#' "${BASELINE}" | LC_ALL=C sort -u) || true)"
    [[ -z "${gone}" ]] || echo "Измерения исчезли (можно убрать из baseline через --update): ${gone//$'\n'/; }"
    [[ "${rc}" -eq 0 ]] && echo "Метки: $(printf '%s\n' "${cur}" | wc -l | tr -d ' ') измерений, новых нет, неограниченных вне allowlist нет"
    exit "${rc}"
    ;;
  *) echo "использование: $0 [--list|--update]" >&2; exit 2 ;;
esac
```

</details>

<details>
<summary><code>scripts/lib/common.sh</code></summary>

```bash
# shellcheck shell=bash
# =============================================================================
# scripts/lib/common.sh — общие функции для backup/restore/verify/chaos-test
# и grafana-rbac. Подключается через `source`, выполняется на [VM] в каталоге
# стенда (по умолчанию — корень репозитория, где лежат .env и docker-compose.yml).
# =============================================================================
set -Eeuo pipefail

STACK_DIR="${STACK_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"

if [[ -t 1 ]]; then
  C_RED=$'\033[1;31m'; C_GRN=$'\033[1;32m'; C_YLW=$'\033[1;33m'; C_BLU=$'\033[1;34m'; C_RST=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YLW=""; C_BLU=""; C_RST=""
fi

log()  { printf '%s[%s]%s %s\n' "${C_BLU}" "$(date +%H:%M:%S)" "${C_RST}" "$*"; }
ok()   { printf '  %sPASS%s %s\n' "${C_GRN}" "${C_RST}" "$*"; }
warn() { printf '  %sWARN%s %s\n' "${C_YLW}" "${C_RST}" "$*" >&2; }
fail() { printf '  %sFAIL%s %s\n' "${C_RED}" "${C_RST}" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "${C_RED}" "${C_RST}" "$*" >&2; exit 1; }

require_cmd() {
  local c
  for c in "$@"; do
    command -v "${c}" >/dev/null 2>&1 || die "не найдена команда '${c}' (её ставит vm-bootstrap.sh)"
  done
}

load_env() {
  cd "${STACK_DIR}"
  [[ -f .env ]] || die ".env не найден в ${STACK_DIR}: выполните на хосте make apply (Terraform передаст .env)"
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
  : "${STACK_PREFIX:?}" "${LAB_DOMAIN:?}" "${BACKUP_ROOT:?}"
}

# docker compose в каталоге стенда (COMPOSE_FILE/COMPOSE_PROFILES берутся из .env).
dc() { docker compose --project-directory "${STACK_DIR}" "$@"; }

# Состояние сервиса Compose: JSON всех контейнеров (поддерживает и массив, и NDJSON).
services_json() { dc ps --all --format json "$@" 2>/dev/null | jq -s 'flatten'; }
service_health() { services_json "$1" | jq -r '.[0].Health // ""'; }
service_is_healthy() { [[ "$(service_health "$1")" == "healthy" ]]; }

# curl из одноразового контейнера во внутренних сетях стенда (порты не публикуются).
incurl() { dc run --rm --no-deps -T toolbox -fsS --max-time 20 "$@"; }

# Мгновенный запрос к VictoriaMetrics: vm_query 'expr' -> JSON
vm_query() { incurl -G "http://victoriametrics:8428/api/v1/query" --data-urlencode "query=$1"; }

# Скаляр из VictoriaMetrics (первое значение или пусто).
vm_scalar() { vm_query "$1" | jq -r '.data.result[0].value[1] // empty'; }

# Запись сэмпла в VictoriaMetrics (Prometheus text format через import API).
vm_import() { printf '%s\n' "$1" | incurl -X POST --data-binary @- "http://victoriametrics:8428/api/v1/import/prometheus"; }

# Ожидание условия: wait_until <таймаут_с> <интервал_с> <описание> <команда...>
wait_until() {
  local timeout="$1" interval="$2" what="$3" deadline
  shift 3
  deadline=$(( $(date +%s) + timeout ))
  until "$@"; do
    if (( $(date +%s) >= deadline )); then
      fail "таймаут ${timeout}s: ${what}"
      return 1
    fi
    sleep "${interval}"
  done
  ok "${what}"
}

# Метрики для node_exporter textfile collector (атомарная запись).
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile_collector}"
write_textfile_metrics() {
  local name="$1" content="$2" tmp
  [[ -d "${TEXTFILE_DIR}" && -w "${TEXTFILE_DIR}" ]] || { warn "нет доступа к ${TEXTFILE_DIR}, метрики ${name} не записаны"; return 0; }
  tmp="$(mktemp "${TEXTFILE_DIR}/.${name}.XXXXXX")"
  printf '%s\n' "${content}" >"${tmp}"
  chmod 0644 "${tmp}"
  mv -f "${tmp}" "${TEXTFILE_DIR}/${name}.prom"
}
```

</details>

<details>
<summary><code>scripts/lib/detection.sh</code></summary>

```bash
# shellcheck shell=bash
# =============================================================================
# scripts/lib/detection.sh — замер времени обнаружения для chaos-сценариев
# (README 2.9, ADR-0010). Подключается из scripts/chaos-test.sh после common.sh.
#   det_begin СЦЕНАРИЙ   непосредственно перед инъекцией: t0 и фоновый опрос
#   det_finish           после сценария (сбой ещё активен): отметки, сравнение
#                        с моделью и бюджетом, textfile obs_detection_*, журнал
#   det_report           журнал замеров: прогоны, доля «в бюджете», медиана
# Отметки (секунды от t0 — момента инъекции):
#   t1 сигнал     сбой виден в хранилище: первый сэмпл, где сигнал сценария истинен
#                 (метка времени scrape; для logsql: — время записи лога)
#   t2 pending    алерт впервые активен в API vmalert / vmalert-logs  } опрос раз
#   t3 firing     алерт впервые firing                                } в ~5 с,
#   t4 уведомление  Mailpit: время письма [FIRING]; Telegram: рост      часы VM
#                 alertmanager_notifications_total (опрос Alertmanager)
# Каждый этап сравнивается со своей ручкой из scripts/detection-model.sh.
# =============================================================================

DET_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DET_SCENARIOS="${DET_SCENARIOS:-${DET_ROOT}/tests/e2e/scenarios.txt}"
DET_DIR="${DET_DIR:-${XDG_STATE_HOME:-${HOME}/.local/state}/obs-lab}"
DET_HISTORY="${DET_DIR}/detection-history.tsv"
DET_POLL_INTERVAL="${DET_POLL_INTERVAL:-4}"
DET_SCENARIO="" DET_ALERT="" DET_BUDGET="" DET_SIGNAL="" DET_T0="" DET_URL="" DET_MODE=""
DET_POLL_PID="" DET_POLL_FILE="" DET_DIRTY=0 DET_NOTIFY_BASE=0
declare -A DET_MODEL=()

det_field() {
  # det_field СЦЕНАРИЙ НОМЕР_ПОЛЯ — поле 5 (сигнал) берётся целиком, в нём бывают ";"
  awk -v s="$1" -v n="$2" '
    /^[[:space:]]*(#|$)/ { next }
    { i = index($0, ";"); if (substr($0, 1, i - 1) != s) next
      rest = $0
      for (k = 1; k < n; k++) { i = index(rest, ";"); if (i == 0) { rest = ""; break } rest = substr(rest, i + 1) }
      if (n < 5) { i = index(rest, ";"); if (i) rest = substr(rest, 1, i - 1) }
      print rest; exit }' "${DET_SCENARIOS}"
}

det_model_load() {
  local k v
  DET_MODEL=()
  while IFS='=' read -r k v; do
    [[ -n "${k}" ]] && DET_MODEL["${k}"]="${v}"
  done < <("${DET_ROOT}/scripts/detection-model.sh" --alert "$1" 2>/dev/null || true)
}

det_alert_state() {
  # "firing" | "pending" | "" — по API нужного vmalert
  incurl "${DET_URL}/api/v1/alerts" 2>/dev/null \
    | jq -r --arg a "${DET_ALERT}" '[.data.alerts[]? | select(.name == $a) | .state]
        | if index("firing") != null then "firing" elif length > 0 then .[0] else "" end' 2>/dev/null || true
}

det_notified_at() {
  # unix-время первого уведомления о firing после t0 (пусто — ещё нет)
  local n
  if [[ "${DET_MODE}" == "mailpit" ]]; then
    incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=subject:${DET_ALERT}" 2>/dev/null \
      | jq -r '.messages[]? | select(.Subject | startswith("[FIRING")) | .Created' 2>/dev/null \
      | while read -r c; do date -d "${c}" +%s 2>/dev/null || true; done \
      | awk -v t0="${DET_T0}" '$1 >= t0 && (m == "" || $1 < m) { m = $1 } END { if (m != "") print m }'
  else
    n="$(am_notifications alertmanager_notifications_total telegram 2>/dev/null || echo 0)"
    if (( n > DET_NOTIFY_BASE )); then date +%s; fi
  fi
}

det_poll() {
  # фон: первые моменты pending / firing / уведомления; сам завершается, если
  # родительский скрипт умер (Ctrl+C), и по жёсткому сроку
  local parent="$1" st p="" f="" n deadline
  deadline=$(( DET_T0 + DET_BUDGET * 2 + 300 ))
  while (( $(date +%s) < deadline )) && kill -0 "${parent}" 2>/dev/null; do
    if [[ -z "${f}" ]]; then
      st="$(det_alert_state)"
      if [[ -z "${p}" && ( "${st}" == "pending" || "${st}" == "firing" ) ]]; then
        p="$(date +%s)"; echo "pending ${p}" >>"${DET_POLL_FILE}"
      fi
      if [[ "${st}" == "firing" ]]; then f="$(date +%s)"; echo "firing ${f}" >>"${DET_POLL_FILE}"; fi
    else
      n="$(det_notified_at || true)"
      if [[ -n "${n}" ]]; then echo "notified ${n}" >>"${DET_POLL_FILE}"; break; fi
    fi
    sleep "${DET_POLL_INTERVAL}"
  done
}

det_signal_at() {
  # t1: первый момент >= t0, когда сигнал сценария истинен
  local end
  end="$(date +%s)"
  if [[ "${DET_SIGNAL}" == logsql:* ]]; then
    incurl -G http://victorialogs:9428/select/logsql/query \
      --data-urlencode "query=${DET_SIGNAL#logsql:} | sort by (_time) | limit 1 | fields _time" \
      --data-urlencode "start=${DET_T0}" --data-urlencode "end=${end}" 2>/dev/null \
      | jq -r '._time // empty' 2>/dev/null \
      | while read -r t; do date -d "${t}" +%s 2>/dev/null || true; done
  else
    # шаг 1 с: первая точка ряда = первый сэмпл, где условие истинно (округление вверх)
    incurl -G http://victoriametrics:8428/api/v1/query_range \
      --data-urlencode "query=${DET_SIGNAL}" --data-urlencode "start=${DET_T0}" \
      --data-urlencode "end=${end}" --data-urlencode "step=1s" --data-urlencode "nocache=1" 2>/dev/null \
      | jq -r '[.data.result[]?.values[0][0]] | min // empty' 2>/dev/null \
      | awk '{ printf "%d\n", $1 + 0.999 }'
  fi
}

det_begin() {
  DET_SCENARIO="$1"
  DET_ALERT="$(det_field "$1" 2)"
  DET_BUDGET="$(det_field "$1" 3)"
  DET_SIGNAL="$(det_field "$1" 5)"
  if [[ -z "${DET_ALERT}" || ! "${DET_BUDGET}" =~ ^[0-9]+$ ]]; then
    warn "сценарий $1 не описан в ${DET_SCENARIOS} — замер времени обнаружения пропущен"
    DET_ALERT=""
    return 0
  fi
  det_model_load "${DET_ALERT}"
  DET_URL="http://vmalert:8880"
  [[ "${DET_MODEL[JOB]:-}" == "логи" ]] && DET_URL="http://vmalert-logs:8880"
  DET_MODE="telegram"
  [[ "${ALERTMANAGER_CONFIG:-}" == "alertmanager.offline.yml" ]] && DET_MODE="mailpit"
  DET_DIRTY=0
  if [[ -n "$(det_alert_state)" ]]; then
    warn "${DET_ALERT} уже активен до инъекции — замер будет помечен как недостоверный и не попадёт в метрики"
    DET_DIRTY=1
  fi
  DET_NOTIFY_BASE=0
  if [[ "${DET_MODE}" == "telegram" ]]; then
    DET_NOTIFY_BASE="$(am_notifications alertmanager_notifications_total telegram 2>/dev/null || echo 0)"
  fi
  DET_POLL_FILE="$(mktemp)"
  log "Замер обнаружения: ${DET_ALERT}; бюджет ${DET_BUDGET} с; модель: ≤ ${DET_MODEL[BASE]:-?} с без окна, ≤ ${DET_MODEL[FULL]:-?} с с окном"
  DET_T0="$(date +%s)"
  det_poll "$$" &
  DET_POLL_PID=$!
}

det_row() {
  # det_row ЭТАП ОТ_T0 ДЛИТЕЛЬНОСТЬ МОДЕЛЬ РУЧКА — строка таблицы; "!" — этап дольше модели
  local mark=" "
  if [[ "$3" =~ ^[0-9]+$ && "$4" =~ ^[0-9]+$ ]] && (( $3 > $4 )); then mark="!"; fi
  printf '    %s %-13s %9s %9s %9s   %s\n' "${mark}" "$1" "$2" "$3" "≤ $4" "$5"
}

det_finish() {
  [[ -n "${DET_ALERT}" && -n "${DET_T0}" ]] || return 0
  local t1="" t2="" t3="" t4="" k v deadline detected=0 verdict total="" runs ok_runs lbl
  local S="${DET_MODEL[S]:-0}" R="${DET_MODEL[R]:-0}" D="${DET_MODEL[D]:-0}" G="${DET_MODEL[G]:-0}"
  local W="${DET_MODEL[W]:-0}" F="${DET_MODEL[F]:-0}" N="${DET_MODEL[N]:-0}"
  # алерт уже pending — даём дойти до firing (for + такт); firing — даём дойти уведомлению
  deadline=$(( $(date +%s) + F + G + N + 60 ))
  while kill -0 "${DET_POLL_PID}" 2>/dev/null && (( $(date +%s) < deadline )) \
    && grep -q '^pending ' "${DET_POLL_FILE}" && ! grep -q '^notified ' "${DET_POLL_FILE}"; do
    sleep 5
  done
  kill "${DET_POLL_PID}" 2>/dev/null || true
  wait "${DET_POLL_PID}" 2>/dev/null || true
  while read -r k v; do
    case "${k}" in pending) t2="${v}" ;; firing) t3="${v}" ;; notified) t4="${v}" ;; esac
  done <"${DET_POLL_FILE}"
  rm -f "${DET_POLL_FILE}"
  # VictoriaMetrics не отдаёт последние 30 с (-search.latencyOffset): сигнал ищем после паузы
  sleep 31
  t1="$(det_signal_at || true)"
  [[ -n "${t3}" ]] && detected=1
  [[ -n "${t4}" ]] && total=$(( t4 - DET_T0 ))

  log "Время обнаружения: ${DET_SCENARIO} -> ${DET_ALERT} (t0 = $(date -d "@${DET_T0}" +%H:%M:%S), канал ${DET_MODE})"
  printf '      %-13s %9s %9s %9s   %s\n' "этап" "от t0, с" "этап, с" "модель, с" "ручка конфигурации"
  local prev="${DET_T0}" sig_bound=$(( 2 * S ))
  [[ "${DET_MODEL[JOB]:-}" == "логи" ]] && sig_bound=10
  if [[ -n "${t1}" ]]; then
    det_row "сигнал" "$(( t1 - DET_T0 ))" "$(( t1 - DET_T0 ))" "${sig_bound}" "scrape_interval ${S}s job ${DET_MODEL[JOB]:-?} (rate/irate — 2 сэмпла)"
    prev="${t1}"
  else
    det_row "сигнал" "-" "-" "${sig_bound}" "сигнал не найден в хранилище (условие в tests/e2e/scenarios.txt)"
  fi
  if [[ -n "${t2}" ]]; then
    det_row "pending" "$(( t2 - DET_T0 ))" "$(( t2 - prev ))" "$(( R + D + G + W ))" "записи ${R}s + evalDelay ${D}s + такт ${G}s + окно ${W}s"
    prev="${t2}"
  else
    det_row "pending" "-" "-" "$(( R + D + G + W ))" "алерт так и не стал активным"
  fi
  if [[ -n "${t3}" ]]; then
    det_row "firing" "$(( t3 - DET_T0 ))" "$(( t3 - prev ))" "$(( F + DET_POLL_INTERVAL + 2 ))" "for ${F}s (с округлением до такта) + шаг опроса"
    prev="${t3}"
  else
    det_row "firing" "-" "-" "$(( F + DET_POLL_INTERVAL + 2 ))" "за время сценария алерт не дошёл до firing"
  fi
  if [[ -n "${t4}" ]]; then
    det_row "уведомление" "$(( t4 - DET_T0 ))" "$(( t4 - prev ))" "$(( N + 10 ))" "group_wait ${N}s (${DET_MODEL[ROUTE]:-?}) + отправка"
  else
    det_row "уведомление" "-" "-" "$(( N + 10 ))" "уведомление не замечено (${DET_MODE})"
  fi
  if [[ -n "${total}" ]] && (( total <= DET_BUDGET )); then
    verdict="ok"; ok "итого ${total} с из бюджета ${DET_BUDGET} с"
  elif [[ -n "${total}" ]]; then
    verdict="over"; fail "итого ${total} с — дольше бюджета ${DET_BUDGET} с: смотрите этап с «!» и его ручку"
  elif (( detected )); then
    verdict="no-notify"; fail "алерт firing, но уведомление не замечено — проверьте маршрут и канал (make verify)"
  else
    verdict="missed"; fail "алерт ${DET_ALERT} не сработал за время сценария — этот режим отказа стенд сейчас не видит"
  fi

  if (( DET_DIRTY )); then
    warn "замер недостоверен (алерт был активен до инъекции) — в журнал и метрики не записан"
    DET_ALERT=""
    return 0
  fi
  mkdir -p "${DET_DIR}"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -d "@${DET_T0}" +%Y-%m-%dT%H:%M:%S%z)" "${DET_SCENARIO}" "${DET_ALERT}" \
    "$( [[ -n "${t1}" ]] && echo $(( t1 - DET_T0 )) || echo -)" "$( [[ -n "${t2}" ]] && echo $(( t2 - DET_T0 )) || echo -)" \
    "$( [[ -n "${t3}" ]] && echo $(( t3 - DET_T0 )) || echo -)" "${total:--}" "${DET_BUDGET}" "${verdict}" "${DET_MODE}" >>"${DET_HISTORY}"
  read -r runs ok_runs < <(awk -F'\t' -v s="${DET_SCENARIO}" '$2 == s { r++; if ($9 == "ok") o++ } END { print r + 0, o + 0 }' "${DET_HISTORY}")
  # метка alert, а не alertname: alertname в алерте vmalert всегда = имя правила
  lbl="scenario=\"${DET_SCENARIO}\",alert=\"${DET_ALERT}\""
  write_textfile_metrics "obs_detection_${DET_SCENARIO//-/_}" "$(
    echo '# HELP obs_detection_latency_seconds Seconds from fault injection to the stage (last chaos run).'
    echo '# TYPE obs_detection_latency_seconds gauge'
    if [[ -n "${t1}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"signal\"} $(( t1 - DET_T0 ))"; fi
    if [[ -n "${t2}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"pending\"} $(( t2 - DET_T0 ))"; fi
    if [[ -n "${t3}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"firing\"} $(( t3 - DET_T0 ))"; fi
    if [[ -n "${t4}" ]]; then echo "obs_detection_latency_seconds{${lbl},stage=\"notified\"} ${total}"; fi
    echo '# HELP obs_detection_budget_seconds Notification budget of the scenario (tests/e2e/scenarios.txt).'
    echo '# TYPE obs_detection_budget_seconds gauge'
    echo "obs_detection_budget_seconds{${lbl}} ${DET_BUDGET}"
    echo '# HELP obs_detection_detected 1 if the expected alert reached firing during the last run.'
    echo '# TYPE obs_detection_detected gauge'
    echo "obs_detection_detected{${lbl}} ${detected}"
    echo '# HELP obs_detection_last_run_timestamp_seconds Unix time of the last measured run.'
    echo '# TYPE obs_detection_last_run_timestamp_seconds gauge'
    echo "obs_detection_last_run_timestamp_seconds{${lbl}} ${DET_T0}"
    echo '# HELP obs_detection_runs_total Measured runs of the scenario (history file).'
    echo '# TYPE obs_detection_runs_total counter'
    echo "obs_detection_runs_total{${lbl}} ${runs}"
    echo '# HELP obs_detection_runs_within_budget_total Runs notified within the budget.'
    echo '# TYPE obs_detection_runs_within_budget_total counter'
    echo "obs_detection_runs_within_budget_total{${lbl}} ${ok_runs}"
  )"
  log "Замер записан: ${DET_HISTORY}; метрики obs_detection_* (textfile, видны через ~15 с)"
  DET_ALERT=""
}

det_report() {
  [[ -s "${DET_HISTORY}" ]] || { log "Журнал замеров пуст (${DET_HISTORY}): запустите любой make chaos-<сценарий>"; return 0; }
  log "Последние замеры (${DET_HISTORY}; секунды от инъекции):"
  printf '    %-25s %-12s %-32s %6s %7s %6s %8s %7s %s\n' "время" "сценарий" "алерт" "сигнал" "pending" "firing" "уведомл." "бюджет" "итог"
  tail -n 15 "${DET_HISTORY}" | while IFS=$'\t' read -r ts sc al s p f n b v m; do
    printf '    %-25s %-12s %-32s %6s %7s %6s %8s %7s %s (%s)\n' "${ts}" "${sc}" "${al}" "${s}" "${p}" "${f}" "${n}" "${b}" "${v}" "${m}"
  done
  log "По сценариям: прогонов, в бюджете, медиана и худшее время до уведомления:"
  awk -F'\t' '
    { r[$2]++; if ($9 == "ok") o[$2]++; if ($7 != "-") { n[$2]++; v[$2, n[$2]] = $7 + 0 } b[$2] = $8 }
    END {
      for (s in r) {
        k = n[s]; for (i = 1; i <= k; i++) for (j = i + 1; j <= k; j++) if (v[s, j] < v[s, i]) { t = v[s, i]; v[s, i] = v[s, j]; v[s, j] = t }
        med = (k == 0) ? "-" : (k % 2 ? v[s, (k + 1) / 2] : (v[s, k / 2] + v[s, k / 2 + 1]) / 2)
        worst = (k == 0) ? "-" : v[s, k]
        printf "    %-12s прогонов %3d   в бюджете %3d (%3d%%)   медиана %5s с   худшее %5s с   бюджет %s с\n", s, r[s], o[s] + 0, 100 * (o[s] + 0) / r[s], med, worst, b[s]
      }
    }' "${DET_HISTORY}" | sort
}
```

</details>

<details>
<summary><code>scripts/lint.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/readme-sync.sh</code></summary>

````bash
#!/usr/bin/env bash
# =============================================================================
# scripts/readme-sync.sh — генерируемые части документации:
#   docs/LISTINGS.md   все файлы проекта в <details>, байт-в-байт (файл целиком генерируется);
#   README.md          разделы между маркерами <!-- BEGIN:<ИМЯ> --> ... <!-- END:<ИМЯ> -->,
#                      по одному генератору render_<имя> на раздел (список — SECTIONS):
#                      CHECKLIST (раздел 15), COVERAGE и DETECTION (раздел 2.9);
#   README.md и COUNTER_DOCS (docs/blind-spots.md, docs/first-run.md), числа в прозе:
#                      <!--n:КЛЮЧ-->ЗНАЧЕНИЕ<!--/n--> — значение пересчитывается из файлов
#                      (count_values), поэтому «≈ 65 правил» больше не устаревает. Сводка
#                      реестра слепых зон (bs_*) считается по колонке «Видит?» его же таблиц.
# Листинги вынесены из README, чтобы правка одной строки кода не раздувала дифф README
# (в .gitattributes docs/LISTINGS.md помечен как сгенерированный).
# Где выполняется: [HOST] или [VM], нужны только bash/awk/sed/grep.
#   ./scripts/readme-sync.sh            # обновить README.md, COUNTER_DOCS и docs/LISTINGS.md
#   ./scripts/readme-sync.sh --check    # код 1, если что-то устарело (для CI/pre-commit)
# =============================================================================
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
README="README.md"
LISTINGS="docs/LISTINGS.md"
SECTIONS=(CHECKLIST COVERAGE DETECTION)
COUNTER_DOCS=(docs/blind-spots.md docs/first-run.md)
CHECK=false
[[ "${1:-}" == "--check" ]] && CHECK=true

[[ -f "${README}" ]] || { echo "нет ${README}" >&2; exit 1; }
for sec in "${SECTIONS[@]}"; do
  for m in "BEGIN:${sec}" "END:${sec}"; do
    grep -qx "<!-- ${m} -->" "${README}" || { echo "в ${README} нет маркера <!-- ${m} --> (отдельной строкой)" >&2; exit 1; }
  done
done

# ----------------------------- список файлов ---------------------------------
list_files() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files --cached --others --exclude-standard
  else
    find . -type f \
      ! -path './.git/*' ! -path './.generated/*' ! -path './terraform/.terraform/*' \
      ! -path './.ci-tmp/*' ! -path './.trivycache/*' ! -path './backups/*' ! -name '*.tfstate*' \
      ! -path './configs/grafana/dashboards/Community/*.json' \
      ! -name '.env' ! -name 'make.env' ! -name 'terraform.tfvars' ! -name '*.pyc' \
      | sed 's#^\./##'
  fi | grep -vx -e "${README}" -e "${LISTINGS}" | LC_ALL=C sort
}

lang_for() {
  case "$1" in
    Makefile) echo makefile ;;
    */Dockerfile | Dockerfile) echo dockerfile ;;
    *.tf | *.hcl | *.tftpl | *.tfvars.example | *.alloy) echo hcl ;;
    *.yml | *.yaml | cloud-init/*) echo yaml ;;
    *.sh) echo bash ;;
    *.py) echo python ;;
    *.json) echo json ;;
    *.sql) echo sql ;;
    *.conf | *.template) echo nginx ;;
    *.tmpl) echo gotemplate ;;
    *.service | *.timer) echo ini ;;
    *.md) echo markdown ;;
    *.env | *.env.example) echo dotenv ;;
    *.toml) echo toml ;;
    *.txt | *.lock) echo text ;;
    .gitignore | */.dockerignore | .dockerignore) echo gitignore ;;
    *) echo text ;;
  esac
}

fence_for() {
  local f="$1" fence='```'
  while grep -qF -- "${fence}" "$f"; do fence="${fence}\`"; done
  printf '%s' "${fence}"
}

render_listings() {
  local f lang fence
  echo "# Полные листинги файлов проекта"
  echo
  echo "> Сгенерировано \`scripts/readme-sync.sh\` из реальных файлов репозитория — $(list_files | wc -l | tr -d ' ') файлов, байт-в-байт."
  echo "> Не редактируйте вручную: правьте сами файлы и запускайте \`./scripts/readme-sync.sh\`."
  echo "> В \`.gitattributes\` файл помечен как сгенерированный: в ревью он свёрнут, \`git diff\` показывает только"
  echo "> факт изменения (полный дифф — \`git diff --text -- docs/LISTINGS.md\`). Описание проекта — [README.md](../README.md)."
  echo
  while IFS= read -r f; do
    lang="$(lang_for "$f")"
    fence="$(fence_for "$f")"
    printf '<details>\n<summary><code>%s</code></summary>\n\n' "$f"
    printf '%s%s\n' "${fence}" "${lang}"
    cat "$f"
    [[ -n "$(tail -c1 "$f")" ]] && echo
    printf '%s\n\n</details>\n\n' "${fence}"
  done < <(list_files)
}

# ----------------------------- чеклист ---------------------------------------
compose_services() {
  # file|service|image|profiles
  awk -v file="$1" '
    /^services:/ { in_s = 1; next }
    /^[a-zA-Z]/ { in_s = 0 }
    in_s && /^  [a-zA-Z0-9_-]+:[[:space:]]*$/ {
      if (svc != "") print file "|" svc "|" img "|" prof
      svc = $1; sub(":", "", svc); img = "-"; prof = "default"; next
    }
    in_s && /^    image:/ { img = $2 }
    in_s && /^    profiles:/ { prof = $0; sub(/.*profiles:[[:space:]]*/, "", prof); gsub(/[\[\]"]/, "", prof) }
    in_s && /^    build:/ && img == "-" { img = "(build)" }
    END { if (svc != "") print file "|" svc "|" img "|" prof }
  ' "$1"
}

render_checklist() {
  local f
  echo "<!-- BEGIN:CHECKLIST -->"
  echo
  echo "> Сгенерировано \`scripts/readme-sync.sh\`. ✅ = файл есть в репозитории и его листинг — в [\`docs/LISTINGS.md\`](docs/LISTINGS.md) (\`<details>\`)."
  echo
  echo "#### Файлы проекта"
  echo
  echo "| # | Файл | Листинг в docs/LISTINGS.md |"
  echo "|---|------|----------------------------|"
  local i=0
  while IFS= read -r f; do i=$((i + 1)); echo "| ${i} | \`${f}\` | ✅ |"; done < <(list_files)
  echo
  echo "#### Сервисы Docker Compose"
  echo
  echo "| Файл | Сервис | Образ | Профиль |"
  echo "|------|--------|-------|---------|"
  for f in docker-compose.yml docker-compose.minio.yml; do
    compose_services "$f" | while IFS='|' read -r file svc img prof; do
      echo "| \`${file}\` | \`${svc}\` | \`${img}\` | ${prof} |"
    done
  done
  echo
  echo "#### Scrape jobs (vmagent + встроенный scraper VictoriaMetrics)"
  echo
  echo "| Job | Файл |"
  echo "|-----|------|"
  for f in configs/vmagent/vmagent.yml configs/victoriametrics/scrape.yml; do
    sed -n 's/^[[:space:]]*- job_name:[[:space:]]*//p' "$f" | while read -r j; do echo "| \`${j}\` | \`${f}\` |"; done
  done
  echo
  echo "#### Алерты vmalert / vmalert-logs: runbooks, тесты, модель обнаружения"
  echo
  echo "Unit — vmalert-tool доказывает firing; E2E — chaos-сценарий доводит алерт до уведомления; граница —"
  echo "верхняя оценка времени от сбоя до уведомления без окна выражения (раздел 2.9)."
  echo
  echo "| Алерт | Severity | Файл | Runbook | Unit | E2E | Граница, с |"
  echo "|-------|----------|------|---------|------|-----|------------|"
  local cov model
  cov="$(scripts/alert-coverage.sh --tsv)"
  model="$(scripts/detection-model.sh --tsv)"
  for f in configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml; do
    awk -v file="$f" '
      /- alert:/ { if (name != "") print name "|" sev "|" file; name = $3; sev = "-" }
      /severity:/ && name != "" && sev == "-" { sev = $2 }
      END { if (name != "") print name "|" sev "|" file }
    ' "$f"
  done | while IFS='|' read -r a s file; do
    if [[ -f "docs/runbooks/${a}.md" ]]; then rb="✅ \`docs/runbooks/${a}.md\`"; else rb="⚠️ нет runbook"; fi
    un="$(awk -F'|' -v a="${a}" '$1 == a { print ($3 == 1 ? "✅" : "—"); exit }' <<<"${cov}")"
    sc="$(awk -F'|' -v a="${a}" '$1 == a { print ($5 == "-" ? "—" : "`" $5 "`"); exit }' <<<"${cov}")"
    bd="$(awk -F'|' -v a="${a}" -v s="${s}" '$1 == a && $2 == s { print ($10 < 0 ? "—" : $10); exit }' <<<"${model}")"
    echo "| \`${a}\` | ${s} | \`${file}\` | ${rb} | ${un:-—} | ${sc:-—} | ${bd:-—} |"
  done
  # runbook без алерта (переименован/удалён алерт) — тоже ошибка сверки
  for rbf in docs/runbooks/*.md; do
    a="$(basename "${rbf}" .md)"
    [[ "${a}" == "README" ]] && continue
    if ! grep -qE "^[[:space:]]*- alert:[[:space:]]*${a}[[:space:]]*$" configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml; then
      echo "| ⚠️ \`${a}\` | - | нет правила | \`${rbf}\` без алерта |"
    fi
  done
  echo
  echo "#### Recording rules"
  echo
  echo "| Правило | Файл |"
  echo "|---------|------|"
  for f in configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml; do
    sed -n 's/^[[:space:]]*- record:[[:space:]]*//p' "$f" | sort -u \
      | while read -r r; do echo "| \`${r}\` | \`${f}\` |"; done
  done
  echo
  echo "#### Тесты"
  echo
  echo "| Набор | Файл | Кейсов |"
  echo "|-------|------|--------|"
  for f in tests/vmalert/*.test.yml; do
    echo "| vmalert-tool unittest | \`${f}\` | $(grep -cE '^  - name:' "$f") |"
  done
  echo "| amtool routes test | \`tests/alertmanager/routes.txt\` | $(grep -cvE '^[[:space:]]*(#|$)' tests/alertmanager/routes.txt) |"
  for f in terraform/tests/*.tftest.hcl; do
    echo "| terraform test (plan, mock docker) | \`${f}\` | $(grep -cE '^run \"' "$f") |"
  done
  echo
  echo "#### Цели Makefile"
  echo
  echo "| Цель | Где | Описание |"
  echo "|------|-----|----------|"
  awk '/^[a-zA-Z0-9_-]+:.*## / {
    t = $0; sub(/:.*/, "", t)
    d = $0; sub(/^[^#]*## /, "", d)
    w = "-"
    if (match(d, /^\[[A-Z|]+\] ?/)) { w = substr(d, RSTART, RLENGTH); sub(/ $/, "", w); d = substr(d, RLENGTH + 1) }
    gsub(/\|/, "\\|", w)
    printf "| `make %s` | %s | %s |\n", t, w, d
  }' Makefile
  echo
  echo "#### Переменные .env.example"
  echo
  echo "| Переменная | Значение по умолчанию | Где используется |"
  echo "|------------|----------------------|------------------|"
  grep -E '^[A-Z0-9_]+=' .env.example | while IFS='=' read -r k v; do
    local used
    used="$(grep -rlF -- "${k}" docker-compose.yml docker-compose.minio.yml docker-compose.debug.yml scripts configs terraform/templates 2>/dev/null \
      | grep -v readme-sync.sh | LC_ALL=C sort | awk 'NR <= 4' | sed 's/.*/`&`/' | paste -sd ',' - | sed 's/,/, /g')"
    [[ "${k}" == COMPOSE_FILE || "${k}" == COMPOSE_PROFILES ]] && used="Docker Compose CLI${used:+, ${used}}"
    echo "| \`${k}\` | \`${v:-<пусто>}\` | ${used:-⚠️ не найдено} |"
  done
  echo
  echo "#### Переменные Terraform"
  echo
  echo "| Переменная | Есть в terraform.tfvars.example |"
  echo "|------------|---------------------------------|"
  sed -n 's/^variable "\(.*\)" {/\1/p' terraform/variables.tf | while read -r v; do
    if grep -qE "^${v}[[:space:]]*=" terraform/terraform.tfvars.example; then echo "| \`${v}\` | ✅ |"
    elif grep -qE "^#[[:space:]]*${v}[[:space:]]*=" terraform/terraform.tfvars.example; then echo "| \`${v}\` | ✅ закомментирована (секрет — лучше TF_VAR_${v}) |"
    else echo "| \`${v}\` | ⚠️ нет |"; fi
  done
  echo
  echo "#### Docker secrets"
  echo
  echo "| Secret | Источник |"
  echo "|--------|----------|"
  sed -n 's#^[[:space:]]*file: \./\.generated/secrets/##p' docker-compose.yml \
    | while read -r s; do echo "| \`${s}\` | Terraform \`local_sensitive_file.secret[\"${s}\"]\` |"; done
  echo
  echo "<!-- END:CHECKLIST -->"
}

render_coverage() {
  echo "<!-- BEGIN:COVERAGE -->"
  echo
  echo "> Сгенерировано \`scripts/alert-coverage.sh\` (через \`readme-sync.sh\`)."
  echo
  scripts/alert-coverage.sh --tsv | awk -F'|' '
    { t++; lv[$6]++; if ($3) u++; if ($4) ng++; if ($5 != "-") e++; st[$2]++; if ($3) su[$2]++ }
    END {
      printf "| Уровень | Алертов | Доля |\n|---------|---------|------|\n"
      printf "| e2e — chaos-сценарий доводит до уведомления | %d | %d%% |\n", lv["e2e"], 100 * lv["e2e"] / t
      printf "| unit — только unit-тест | %d | %d%% |\n", lv["unit"], 100 * lv["unit"] / t
      printf "| none — никто не видел, как срабатывает | %d | %d%% |\n", lv["none"], 100 * lv["none"] / t
      printf "| **всего** | **%d** | |\n\n", t
      printf "Unit-тест есть у %d алертов (%d%%), из них с негативным кейсом (молчит / resolved) — %d; e2e-сценарий — у %d.\n", u, 100 * u / t, ng, e
      printf "По старшей severity алерта: critical — %d из %d с unit-тестом (инвариант: все), warning — %d из %d, info — %d из %d, none — %d из %d.\n", \
        su["critical"], st["critical"], su["warning"], st["warning"], su["info"], st["info"], su["none"], st["none"]
    }'
  echo "Порог unit-покрытия (храповик) — $(awk -F= '$1 == "unit" { print $2 "%"; exit }' tests/alert-coverage.min), проверка — \`make lint\` (\`coverage\`). По алертам — таблица в разделе 15."
  echo
  echo "<!-- END:COVERAGE -->"
}

render_detection() {
  echo "<!-- BEGIN:DETECTION -->"
  echo
  echo "> Сгенерировано \`scripts/detection-model.sh\` (через \`readme-sync.sh\`). «Без окна» — граница для"
  echo "> мгновенного сбоя, «с окном» — плюс самое длинное окно выражения (для оконных правил оценка грубая сверху)."
  echo
  scripts/detection-model.sh --markdown
  echo
  echo "<!-- END:DETECTION -->"
}

count_values() {
  # ключ=значение для инлайн-счётчиков README; источники — те же файлы, что у проверок
  local alerts rules records runbooks unit e2e none scen dims jm files checks expd crit bs t y p n
  alerts="$(grep -h '^[[:space:]]*- alert:' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml | awk '{ print $3 }' | LC_ALL=C sort -u | wc -l | tr -d ' ')"
  rules="$(grep -h '^[[:space:]]*- alert:' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml | wc -l | tr -d ' ')"
  records="$(grep -h '^[[:space:]]*- record:' configs/vmalert/rules/*.yml configs/vmalert/rules-logs/*.yml | wc -l | tr -d ' ')"
  runbooks="$(find docs/runbooks -name '*.md' ! -name README.md | wc -l | tr -d ' ')"
  read -r unit e2e none < <(scripts/alert-coverage.sh --tsv | awk -F'|' '{ if ($3 == 1) u++; if ($5 != "-") e++; if ($6 == "none") n++ } END { print u + 0, e + 0, n + 0 }')
  scen="$(awk '!/^[[:space:]]*(#|$)/ { n++ } END { print n + 0 }' tests/e2e/scenarios.txt)"
  dims="$(scripts/label-lint.sh --list | wc -l | tr -d ' ')"
  jm="$(sed 's/#.*//' ci/detection-jobs.txt | awk 'NF >= 2 { n++ } END { print n + 0 }')"
  files="$(list_files | wc -l | tr -d ' ')"
  checks="$(sed -n 's/^ALL_CHECKS="\(.*\)"$/\1/p' scripts/lint.sh | wc -w | tr -d ' ')"
  expd="$(cat tests/vmalert/*.test.yml | awk '/^[[:space:]]*- exp_labels:/ { n++ } END { print n + 0 }')"
  crit="$(scripts/alert-coverage.sh --tsv | awk -F'|' '$2 == "critical" { n++ } END { print n + 0 }')"
  printf '%s\n' "alerts=${alerts}" "alert_rules=${rules}" "record_rules=${records}" "runbooks=${runbooks}" \
    "unit_alerts=${unit}" "unit_pct=$(( 100 * unit / alerts ))" "e2e_alerts=${e2e}" "scenarios=${scen}" \
    "label_dims=${dims}" "jobmap=${jm}" "files=${files}" "lint_checks=${checks}" \
    "expected_alerts=${expd}" "critical_alerts=${crit}" "none_alerts=${none}"
  # Реестр слепых зон: строки таблиц, вторая колонка начинается с ✅ / ⚠️ / ❌.
  bs="$(awk -F'|' 'NF > 3 && $2 !~ /^ *Режим/ && $2 !~ /^-/ { v = $3; sub(/^ +/, "", v)
          if (index(v, "✅") == 1) y++; else if (index(v, "⚠️") == 1) p++; else if (index(v, "❌") == 1) n++ }
        END { print y + p + n, y + 0, p + 0, n + 0 }' docs/blind-spots.md)"
  read -r t y p n <<<"${bs}"
  printf '%s\n' "bs_total=${t}" "bs_yes=${y}" "bs_partial=${p}" "bs_no=${n}"
  # Модель против бюджета по сценариям (docs/first-run.md): строки detection-model.sh --check
  # «сценарий app-down: DemoAppDown — 145 с + накопление 0 с ≤ бюджет 180 с».
  { scripts/detection-model.sh --check 2>/dev/null || true; } | awk '$1 == "сценарий" && NF >= 13 {
      k = $2; sub(/:$/, "", k); gsub(/-/, "_", k)
      print "model_" k "=" $5; print "acc_" k "=" $9; print "budget_" k "=" $13 }'
}

# Инлайн-счётчики: <!--n:ключ-->число<!--/n--> — число заменяется пересчитанным.
apply_counters() {  # apply_counters ВХОД ВЫХОД
  awk -v counts="${COUNTS}" '
    BEGIN { n = split(counts, L, "\n"); for (i = 1; i <= n; i++) { k = L[i]; v = k; sub(/=.*/, "", k); sub(/^[^=]*=/, "", v); C[k] = v } }
    { out = ""; line = $0
      while (match(line, /<!--n:[a-z0-9_]+-->[^<]*<!--\/n-->/)) {
        tok = substr(line, RSTART, RLENGTH); key = tok; sub(/^<!--n:/, "", key); sub(/-->.*/, "", key)
        if (!(key in C)) { print "readme-sync: неизвестный счётчик <!--n:" key "--> в " FILENAME > "/dev/stderr"; bad = 1 }
        out = out substr(line, 1, RSTART - 1) "<!--n:" key "-->" C[key] "<!--/n-->"
        line = substr(line, RSTART + RLENGTH) }
      print out line }
    END { exit bad }
  ' "$1" >"$2"
}

# ----------------------------- сборка ----------------------------------------
tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
COUNTS="$(count_values)"

# Сначала документы со счётчиками: листинги ниже должны показать их уже обновлёнными.
rc=0
for doc in "${COUNTER_DOCS[@]}"; do
  apply_counters "${doc}" "${tmpdir}/${doc##*/}"
  if cmp -s "${tmpdir}/${doc##*/}" "${doc}"; then continue; fi
  if [[ "${CHECK}" == "true" ]]; then
    echo "${doc} устарел (счётчики): ./scripts/readme-sync.sh" >&2; rc=1
  else
    cp "${tmpdir}/${doc##*/}" "${doc}"
  fi
done
render_listings >"${tmpdir}/LISTINGS.md"
for sec in "${SECTIONS[@]}"; do
  "render_$(tr '[:upper:]' '[:lower:]' <<<"${sec}")" >"${tmpdir}/${sec}.md"
done

# Разделы README: строка-маркер BEGIN заменяется выводом генератора (он сам печатает
# оба маркера), всё до END пропускается. Маркеры — только целые строки, поэтому
# упоминания маркеров внутри кода (в docs/LISTINGS.md) не мешают.
awk -v dir="${tmpdir}" '
  /^<!-- BEGIN:[A-Z]+ -->$/ {
    name = $0; sub(/^<!-- BEGIN:/, "", name); sub(/ -->$/, "", name)
    f = dir "/" name ".md"
    if ((getline l < f) <= 0) { print "readme-sync: нет генератора для раздела " name > "/dev/stderr"; exit 2 }
    print l
    while ((getline l < f) > 0) print l
    close(f); skip = 1; next
  }
  /^<!-- END:[A-Z]+ -->$/ { skip = 0; next }
  !skip { print }
' "${README}" >"${tmpdir}/README.sections"

apply_counters "${tmpdir}/README.sections" "${tmpdir}/README.md"

if [[ "${CHECK}" == "true" ]]; then
  cmp -s "${tmpdir}/README.md" "${README}" || { echo "README.md устарел: ./scripts/readme-sync.sh" >&2; rc=1; }
  cmp -s "${tmpdir}/LISTINGS.md" "${LISTINGS}" || { echo "${LISTINGS} устарел: ./scripts/readme-sync.sh" >&2; rc=1; }
  [[ "${rc}" -eq 0 ]] && echo "README.md, ${COUNTER_DOCS[*]} и ${LISTINGS} актуальны"
  exit "${rc}"
fi
cp "${tmpdir}/README.md" "${README}"
mkdir -p "$(dirname "${LISTINGS}")"
cp "${tmpdir}/LISTINGS.md" "${LISTINGS}"
echo "Обновлены README.md и ${LISTINGS}: $(list_files | wc -l | tr -d ' ') файлов в листингах"
````

</details>

<details>
<summary><code>scripts/restore.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>scripts/silence.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/silence.sh — управление silence в Alertmanager через amtool. [VM]
#
#   add <alertname> [длительность=2h] [комментарий]   заглушить один алерт
#   list                                             активные silence
#   expire <id> [<id>...]                            снять silence по ID
#   maintenance-on [длительность=1h] [комментарий]   режим обслуживания: тишина для
#                                                    всех алертов, кроме heartbeat
#   maintenance-off                                  снять все silence обслуживания
#
# amtool выполняется внутри контейнера alertmanager (порт 9093 наружу не открыт).
# Silence режима обслуживания помечается комментарием с префиксом "[maintenance]".
# Через make: make silence ALERT=HostHighCpuUsage DURATION=30m
#             make maintenance-on DURATION=2h; make maintenance-off
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq

AUTHOR="${SILENCE_AUTHOR:-${USER:-ops}}@$(hostname -s)"
MAINT_PREFIX="[maintenance]"

usage() { sed -n '2,16p' "$0"; exit 1; }

amtool() {
  dc exec -T alertmanager amtool --alertmanager.url=http://127.0.0.1:9093 "$@"
}

valid_duration() {
  [[ "$1" =~ ^[0-9]+(m|h|d)$ ]] || die "длительность в формате 30m, 2h или 1d (получено: $1)"
}

cmd_add() {
  local alert="${1:-}" duration="${2:-2h}" comment="${3:-silenced via scripts/silence.sh}" id
  [[ -n "${alert}" ]] || die "укажите имя алерта: silence.sh add <alertname> [длительность] [комментарий]"
  [[ "${alert}" =~ ^[A-Za-z0-9_]+$ ]] || die "имя алерта может содержать только буквы, цифры и _"
  valid_duration "${duration}"
  id="$(amtool silence add "alertname=${alert}" --duration="${duration}" \
    --author="${AUTHOR}" --comment="${comment}")"
  log "Silence ${id}: alertname=${alert} на ${duration} (автор ${AUTHOR})"
}

cmd_list() {
  amtool silence query --expired=false -o extended
}

cmd_expire() {
  [[ $# -ge 1 ]] || die "укажите ID: silence.sh expire <id> [<id>...]"
  amtool silence expire "$@"
  log "Сняты silence: $*"
}

cmd_maintenance_on() {
  local duration="${1:-1h}" comment="${2:-плановые работы}" id
  valid_duration "${duration}"
  # heartbeat-алерты не глушим: по ним внешний dead man's switch видит, что цепочка жива.
  id="$(amtool silence add 'alertname!~"Watchdog|LogsWatchdog"' --duration="${duration}" \
    --author="${AUTHOR}" --comment="${MAINT_PREFIX} ${comment}")"
  log "Режим обслуживания включён на ${duration}: silence ${id} (все алерты, кроме Watchdog/LogsWatchdog)"
  log "Выключить досрочно: make maintenance-off"
}

maintenance_ids() {
  amtool silence query --expired=false -o json \
    | jq -r --arg p "${MAINT_PREFIX}" '.[] | select(.comment | startswith($p)) | .id'
}

cmd_maintenance_off() {
  local ids
  ids="$(maintenance_ids)"
  if [[ -z "${ids}" ]]; then
    log "Активных silence режима обслуживания нет"
    return 0
  fi
  # shellcheck disable=SC2086  # список ID — по одному слову
  amtool silence expire ${ids}
  log "Режим обслуживания выключен, сняты: $(tr '\n' ' ' <<<"${ids}")"
}

[[ $# -ge 1 ]] || usage
action="$1"
shift
case "${action}" in
  add) cmd_add "$@" ;;
  list) cmd_list ;;
  expire) cmd_expire "$@" ;;
  maintenance-on) cmd_maintenance_on "$@" ;;
  maintenance-off) cmd_maintenance_off ;;
  *) usage ;;
esac
```

</details>

<details>
<summary><code>scripts/traffic-gen.sh</code></summary>

```bash
#!/bin/sh
# =============================================================================
# scripts/traffic-gen.sh — фоновый генератор трафика для demo-app (POSIX sh + curl).
#
# В стеке: сервис traffic-gen (curlimages/curl), BASE_URL=http://demo-app:8000.
# Вручную с хоста через nginx/TLS (пример, выполняется на [HOST]):
#   BASE_URL=https://app.lab.local TRAFFIC_RPS=2 DURATION_S=60 \
#   CURL_EXTRA_OPTS="--cacert .generated/ca/ca.crt" ./scripts/traffic-gen.sh
#
# Профиль нагрузки (вероятности): 55% список items, 15% создание item,
# 10% чтение item по id, 8% медленные ответы, 4% CPU, 3% ошибки 5xx (50%),
# 2% несуществующий путь (404), 3% /health.
# Каждый запрос получает X-Request-ID вида tg-<unix_ts>-<n> — по нему удобно
# искать логи в VictoriaLogs (request_id:="tg-<unix_ts>-<n>").
# =============================================================================
set -eu

BASE_URL="${BASE_URL:-http://demo-app:8000}"
TRAFFIC_RPS="${TRAFFIC_RPS:-5}"
DURATION_S="${DURATION_S:-0}"
CURL_EXTRA_OPTS="${CURL_EXTRA_OPTS:-}"

case "${TRAFFIC_RPS}" in
  '' | *[!0-9]*) echo "TRAFFIC_RPS должен быть целым числом" >&2; exit 1 ;;
esac
case "${DURATION_S}" in
  '' | *[!0-9]*) echo "DURATION_S должен быть целым числом" >&2; exit 1 ;;
esac
[ "${TRAFFIC_RPS}" -ge 1 ] || TRAFFIC_RPS=1

interval_ms=$((1000 / TRAFFIC_RPS))
sleep_s=$(awk -v ms="${interval_ms}" 'BEGIN { printf "%.3f", ms / 1000 }')
started=$(date +%s)
n=0

log() {
  printf '{"ts":"%s","level":"info","logger":"traffic-gen","msg":"%s"}\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1"
}

rand100() {
  od -An -N2 -tu2 /dev/urandom | awk '{ print $1 % 100 }'
}

send() {
  # $1 = method, $2 = path, $3 = request id, $4 = json body (опционально)
  if [ "$1" = "POST" ]; then
    # shellcheck disable=SC2086
    curl -sS -o /dev/null -m 10 ${CURL_EXTRA_OPTS} \
      -H "X-Request-ID: $3" -H 'Content-Type: application/json' \
      -X POST -d "$4" "${BASE_URL}$2" || true
  else
    # shellcheck disable=SC2086
    curl -sS -o /dev/null -m 10 ${CURL_EXTRA_OPTS} \
      -H "X-Request-ID: $3" "${BASE_URL}$2" || true
  fi
}

log "start base_url=${BASE_URL} rps=${TRAFFIC_RPS} duration_s=${DURATION_S}"
while :; do
  n=$((n + 1))
  rid="tg-$(date +%s)-${n}"
  r=$(rand100)
  if [ "${r}" -lt 55 ]; then
    send GET "/api/items?limit=20" "${rid}"
  elif [ "${r}" -lt 70 ]; then
    send POST "/api/items" "${rid}" "{\"name\":\"tg-item-${n}\"}"
  elif [ "${r}" -lt 80 ]; then
    send GET "/api/items/$(( (r % 50) + 1 ))" "${rid}"
  elif [ "${r}" -lt 88 ]; then
    send GET "/api/slow?ms=$(( (r % 8) * 100 + 100 ))" "${rid}"
  elif [ "${r}" -lt 92 ]; then
    send GET "/api/cpu?ms=50" "${rid}"
  elif [ "${r}" -lt 95 ]; then
    send GET "/api/error?code=500&probability=0.5" "${rid}"
  elif [ "${r}" -lt 97 ]; then
    send GET "/api/does-not-exist" "${rid}"
  else
    send GET "/health" "${rid}"
  fi

  if [ $((n % 500)) -eq 0 ]; then
    log "sent=${n}"
  fi
  if [ "${DURATION_S}" -gt 0 ] && [ $(( $(date +%s) - started )) -ge "${DURATION_S}" ]; then
    log "done sent=${n}"
    exit 0
  fi
  sleep "${sleep_s}"
done
```

</details>

<details>
<summary><code>scripts/verify.sh</code></summary>

```bash
#!/usr/bin/env bash
# =============================================================================
# scripts/verify.sh — проверка работоспособности стенда. [VM]  (make verify)
#   1. контейнеры: running / healthy;
#   2. внутренние health-эндпоинты всех компонентов (из сети стенда);
#   3. scrape targets: все up == 1, все ожидаемые job присутствуют;
#   4. vmalert и vmalert-logs: правила загружены и без ошибок; heartbeat-алерты
#      Watchdog и LogsWatchdog дошли до Alertmanager;
#   5. VictoriaLogs: логи поступают (в т.ч. demo-app и journald);
#   6. трейсы: VictoriaTraces знает сервис demo-app, в логах есть trace_id;
#   7. edge: HTTPS через nginx с проверкой цепочки до локального CA, runbooks;
#   8. Grafana: health источников данных;
#   9. допущения, которые проверяются только запуском (README 13, docs/first-run.md):
#      нужные алертам метрики существуют под ожидаемыми именами — иначе правило
#      синтаксически верно, но никогда не сработает. Здесь WARN, не FAIL.
# Код возврата 0 — всё PASS, иначе 1.
# =============================================================================
# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
load_env
require_cmd docker jq curl

PASS=0
FAILS=0
pass() { ok "$*"; PASS=$((PASS + 1)); }
bad()  { fail "$*"; FAILS=$((FAILS + 1)); }

EDGE_IP="${EDGE_BIND_IP}"
[[ "${EDGE_IP}" == "0.0.0.0" ]] && EDGE_IP="${VM_IP}"

# ----------------------------------------------------------------------------
log "1/9 Контейнеры"
expected=(victoriametrics vmagent vmalert vmalert-logs alertmanager victorialogs victoriatraces
          docker-socket-proxy alloy grafana node-exporter cadvisor blackbox-exporter postgres-exporter
          postgres demo-app traffic-gen nginx)
[[ ",${COMPOSE_PROFILES:-}," == *",offline,"* ]] && expected+=(mailpit)
[[ ",${COMPOSE_PROFILES:-}," == *",backup-s3,"* ]] && expected+=(minio)
state_json="$(services_json)"
for svc in "${expected[@]}"; do
  st="$(jq -r --arg s "${svc}" '[.[] | select(.Service == $s)][0] | "\(.State // "absent")|\(.Health // "")"' <<<"${state_json}")"
  state="${st%%|*}"
  health="${st#*|}"
  if [[ "${state}" == "running" && ( -z "${health}" || "${health}" == "healthy" ) ]]; then
    pass "${svc}: ${state}${health:+ (${health})}"
  else
    bad "${svc}: state=${state} health=${health:-n/a}"
  fi
done

# ----------------------------------------------------------------------------
log "2/9 Health-эндпоинты (изнутри Docker-сетей, один контейнер toolbox)"
health_urls="http://victoriametrics:8428/health http://vmagent:8429/health http://vmalert:8880/health
http://vmalert-logs:8880/health http://alertmanager:9093/-/healthy http://victorialogs:9428/health
http://victoriatraces:10428/health http://grafana:3000/api/health http://alloy:12345/-/ready
http://blackbox-exporter:9115/-/healthy http://cadvisor:8080/healthz http://demo-app:8000/health
http://postgres-exporter:9187/metrics http://host.docker.internal:9100/metrics"
while read -r result url; do
  [[ -z "${url:-}" ]] && continue
  if [[ "${result}" == "200" ]]; then pass "${url}"; else bad "${url} -> HTTP ${result}"; fi
done < <(dc run --rm --no-deps -T --entrypoint /bin/sh toolbox -c \
  "for u in ${health_urls//$'\n'/ }; do printf '%s %s\n' \"\$(curl -s -o /dev/null -m 5 -w '%{http_code}' \"\$u\")\" \"\$u\"; done")

# ----------------------------------------------------------------------------
log "3/9 Scrape targets"
down="$(vm_query 'up == 0' | jq -r '.data.result[] | "\(.metric.job) \(.metric.instance)"')"
total="$(vm_scalar 'count(up)')"
if [[ -z "${down}" && -n "${total}" ]]; then
  pass "все ${total} целей up == 1"
else
  while read -r line; do [[ -n "${line}" ]] && bad "target down: ${line}"; done <<<"${down}"
  [[ -z "${total}" ]] && bad "нет данных up в VictoriaMetrics"
fi
jobs_present="$(vm_query 'count by (job) (up)' | jq -r '.data.result[].metric.job' | sort)"
for job in vmagent victoriametrics vmalert vmalert-logs alertmanager victorialogs victoriatraces grafana alloy \
           blackbox-exporter node cadvisor postgres demo-app blackbox-http blackbox-http-auth \
           blackbox-http-external blackbox-tcp blackbox-icmp blackbox-dns vmagent-watchdog; do
  if grep -qx "${job}" <<<"${jobs_present}"; then pass "job ${job} собирается"; else bad "job ${job} отсутствует"; fi
done

# ----------------------------------------------------------------------------
log "4/9 vmalert, vmalert-logs и Alertmanager"
check_rules() {
  local name="$1" url="$2" rules_json rules_total rules_err
  rules_json="$(incurl "${url}/api/v1/rules" 2>/dev/null || echo '{"data":{"groups":[]}}')"
  rules_total="$(jq '[.data.groups[].rules[]] | length' <<<"${rules_json}")"
  rules_err="$(jq -r '.data.groups[].rules[] | select((.lastError // "") != "") | "\(.name): \(.lastError)"' <<<"${rules_json}")"
  if [[ "${rules_total}" -gt 0 && -z "${rules_err}" ]]; then
    pass "${name}: загружено правил ${rules_total}, ошибок нет"
  else
    bad "${name}: правил ${rules_total}; ошибки: ${rules_err:-нет}"
  fi
}
check_rules vmalert http://vmalert:8880
check_rules vmalert-logs http://vmalert-logs:8880
for hb in Watchdog LogsWatchdog; do
  n="$(incurl -G http://alertmanager:9093/api/v2/alerts --data-urlencode "filter=alertname=\"${hb}\"" 2>/dev/null | jq 'length' || echo 0)"
  if [[ "${n}" -ge 1 ]]; then
    pass "heartbeat ${hb} активен в Alertmanager"
  else
    bad "${hb} не найден в Alertmanager (цепочка правил -> Alertmanager разорвана)"
  fi
done
# Внешний dead man's switch (ADR-0012) — opt-in: без него смерть всей VM некому заметить.
if [[ -s "${STACK_DIR}/.generated/secrets/deadman_url" ]]; then
  if systemctl is-active --quiet obs-deadman.timer 2>/dev/null; then
    dm_ok="$(awk '$1 == "obs_deadman_ping_ok" { print $2 }' "${TEXTFILE_DIR}/obs_deadman.prom" 2>/dev/null || true)"
    if [[ "${dm_ok}" == 1 ]]; then pass "dead man's switch: таймер активен, внешний сервис принимает пинги"
    else bad "dead man's switch: таймер активен, но пинги не доходят (make deadman-check; runbook DeadManSwitchPingFailing)"; fi
  else
    bad "dead man's switch: deadman_url задан, но таймер не запущен — make deadman-install"
  fi
else
  warn "внешний dead man's switch выключен (deadman_url пуст): смерть VM целиком некому заметить — README 10.2, ADR-0012"
fi
receivers="$(incurl http://alertmanager:9093/api/v2/receivers 2>/dev/null | jq -r '[.[].name] | join(",")' || echo '?')"
pass "Alertmanager receivers: ${receivers} (конфиг ${ALERTMANAGER_CONFIG})"
# Тихие часы считаются в зоне TZ контейнера; без файла зоны Go молча берёт UTC.
if dc exec -T alertmanager sh -c 'test -f "/usr/share/zoneinfo/${TZ:-UTC}"' >/dev/null 2>&1; then
  pass "Alertmanager: зона ${TZ:-UTC} найдена — тихие часы считаются по местному времени"
else
  bad "Alertmanager: нет /usr/share/zoneinfo/${TZ:-UTC} в контейнере — тихие часы уедут в UTC (Troubleshooting 9.20)"
fi

# ----------------------------------------------------------------------------
log "5/9 VictoriaLogs"
logs_count() {
  incurl -G http://victorialogs:9428/select/logsql/query --data-urlencode "query=$1 | stats count() as rows" 2>/dev/null \
    | jq -rs '.[0].rows // "0"' || echo 0
}
all_rows="$(logs_count '_time:5m')"
app_rows="$(logs_count '_time:5m {service="demo-app"}')"
journal_rows="$(logs_count '_time:30m {job="systemd-journal"}')"
if [[ "${all_rows}" -gt 0 ]]; then pass "логов за 5 минут: ${all_rows}"; else bad "VictoriaLogs: нет логов за 5 минут"; fi
if [[ "${app_rows}" -gt 0 ]]; then pass "логи demo-app: ${app_rows}"; else bad "нет логов demo-app за 5 минут"; fi
if [[ "${journal_rows}" -gt 0 ]]; then pass "journald: ${journal_rows} за 30 минут"; else bad "нет логов journald (проверьте /var/log/journal)"; fi

# ----------------------------------------------------------------------------
log "6/9 Трейсы (Alloy OTLP -> VictoriaTraces)"
services="$(incurl http://victoriatraces:10428/select/jaeger/api/services | jq -r '.data[]?' 2>/dev/null || true)"
if grep -qx 'demo-app' <<<"${services}"; then
  pass "VictoriaTraces: сервис demo-app найден"
else
  bad "VictoriaTraces: нет сервиса demo-app (services: ${services:-пусто}) — см. Troubleshooting «Нет трейсов»"
fi
traced_rows="$(logs_count '_time:5m {service="demo-app"} trace_id:*')"
if [[ "${traced_rows}" -gt 0 ]]; then
  pass "логи demo-app с trace_id: ${traced_rows} за 5 минут (корреляция логи <-> трейсы)"
else
  bad "в логах demo-app нет trace_id (OTEL_SDK_DISABLED? образ demo-app пересобран?)"
fi

# ----------------------------------------------------------------------------
log "7/9 Edge (nginx, TLS от локального CA, ${EDGE_IP})"
CA_FILE="${STACK_DIR}/.generated/tls/ca.crt"
check_edge() {
  local host="$1" path="$2" expect="$3" code
  code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' --cacert "${CA_FILE}" \
    --resolve "${host}.${LAB_DOMAIN}:443:${EDGE_IP}" "https://${host}.${LAB_DOMAIN}${path}" 2>/dev/null || echo 000)"
  if [[ "${code}" == "${expect}" ]]; then pass "https://${host}.${LAB_DOMAIN}${path} -> ${code}"
  else bad "https://${host}.${LAB_DOMAIN}${path} -> ${code} (ожидался ${expect}; 000 = TLS/сеть)"; fi
}
check_edge grafana /api/health 200
check_edge grafana /runbooks/README.md 200
check_edge app /health 200
check_edge app /admin/chaos 403
check_edge alerts / 401
check_edge vm /vmui/ 401
check_edge logs /select/vmui/ 401
http_code="$(curl -sS -o /dev/null -m 5 -w '%{http_code}' -H "Host: grafana.${LAB_DOMAIN}" "http://${EDGE_IP}/" 2>/dev/null || echo 000)"
if [[ "${http_code}" == "301" ]]; then pass "HTTP -> HTTPS redirect"; else bad "HTTP redirect: ${http_code}"; fi
days_left="$(vm_scalar 'min(instance:probe_ssl_cert_expiry:days{scope!="external"})')"
[[ -n "${days_left}" ]] && pass "TLS: до истечения сертификата $(printf '%.0f' "${days_left}") дн."

# ----------------------------------------------------------------------------
log "8/9 Grafana datasources"
ADMIN_PASS="$(cat "${STACK_DIR}/.generated/secrets/grafana_admin_password")"
for ds in victoriametrics victorialogs victoriatraces alertmanager; do
  res="$(curl -sS -m 15 --cacert "${CA_FILE}" --resolve "grafana.${LAB_DOMAIN}:443:${EDGE_IP}" \
    --netrc-file <(printf 'machine grafana.%s login %s password %s\n' "${LAB_DOMAIN}" "${GRAFANA_ADMIN_USER:-admin}" "${ADMIN_PASS}") \
    "https://grafana.${LAB_DOMAIN}/api/datasources/uid/${ds}/health" 2>/dev/null || true)"
  [[ -z "${res}" ]] && res='{}'
  st="$(jq -r '.status // .message // "no response"' <<<"${res}" 2>/dev/null || echo "invalid response")"
  if [[ "${st}" == "OK" ]]; then pass "datasource ${ds}: OK"; else warn "datasource ${ds}: ${st}"; fi
done

# ----------------------------------------------------------------------------
log "9/9 Допущения: метрики, от которых зависят правила (WARN — правило молча мертво)"
WARNS=0
assume() {
  # assume 'выражение' 'описание' 'от чего зависит' — выражение должно вернуть хоть один ряд
  local n
  n="$(vm_query "count($1)" 2>/dev/null | jq -r '.data.result[0].value[1] // "0"' 2>/dev/null || echo 0)"
  if [[ "${n}" != "0" && -n "${n}" ]]; then
    pass "$2: рядов ${n}"
  else
    warn "$2: рядов нет — $3"; WARNS=$((WARNS + 1))
  fi
}
assume 'pg_stat_activity_max_tx_duration{job="postgres"}' 'postgres_exporter отдаёт pg_stat_activity_max_tx_duration' \
  'PostgresLongRunningTransaction никогда не сработает (набор метрик экспортера)'
assume 'scrape_series_limit{job="demo-app"}' 'vmagent отдаёт метрики лимитера scrape_series_*' \
  'ScrapeTargetSeriesLimitExceeded/NearLimit не сработают (README 2.8)'
assume 'vmagent_hourly_series_limit_max_series' 'vmagent отдаёт метрики часового лимита рядов' \
  'VMAgentSeriesLimitDropping/NearlyReached не сработают'
assume '{__name__=~"otelcol_exporter_sent_spans_total|otelcol_exporter_send_failed_spans_total", job="alloy"}' \
  'Alloy отдаёт otelcol_exporter_*_spans_total' 'AlloyTracesExportFailing не сработает (имена метрик otelcol)'
assume 'node_filesystem_readonly{job="node"}' 'node_exporter отдаёт node_filesystem_readonly' \
  'HostDiskSpaceLow, HostInodesLow (условие and ... readonly == 0) и HostRootFilesystemReadOnly не сработают'
assume 'node_filesystem_files{job="node"}' 'node_exporter отдаёт node_filesystem_files(_free)' \
  'HostInodesLow не сработает'
assume 'obs_backup_offsite_newest_backup_timestamp_seconds{job="node"}' 'есть отметка проверенной копии бэкапа вне VM' \
  'BackupOffsiteTooOld молчит, RPO при потере VM не контролируется: на хосте make backup-offsite и make backup-offsite-schedule'
assume 'node_timex_sync_status{job="node"}' 'node_exporter отдаёт node_timex_sync_status' \
  'HostClockNotSynchronising не сработает'
if [[ "${ALERTMANAGER_CONFIG}" == "alertmanager.offline.yml" ]]; then
  if incurl -G http://mailpit:8025/mailpit/api/v1/search --data-urlencode "query=subject:Watchdog" 2>/dev/null \
      | jq -e 'has("messages")' >/dev/null 2>&1; then
    pass "Mailpit: API поиска отвечает в ожидаемом формате (messages[])"
  else
    warn "Mailpit: API поиска ответил не так, как ждут chaos-test.sh alert-e2e и замер времени обнаружения"; WARNS=$((WARNS + 1))
  fi
fi
[[ "${WARNS}" -eq 0 ]] || warn "Допущений не подтвердилось: ${WARNS} — запишите в журнал первого запуска (docs/first-run.md)"

echo
if [[ "${FAILS}" -eq 0 ]]; then
  printf '%sИТОГ: %d PASS, 0 FAIL — стенд работоспособен%s\n' "${C_GRN}" "${PASS}" "${C_RST}"
else
  printf '%sИТОГ: %d PASS, %d FAIL — см. README, раздел Troubleshooting%s\n' "${C_RED}" "${PASS}" "${FAILS}" "${C_RST}"
  exit 1
fi
```

</details>

<details>
<summary><code>scripts/vm-bootstrap.sh</code></summary>

```bash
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
```

</details>

<details>
<summary><code>systemd/obs-backup.service</code></summary>

```ini
# =============================================================================
# systemd/obs-backup.service — разовый запуск scripts/backup.sh и сразу после
# него — проверка свежего бэкапа восстановлением (scripts/backup-verify.sh).
# Устанавливается `make backup-timer-install` (пути/пользователь подставляются
# из REMOTE_DIR/VM_USER). Логи: journalctl -u obs-backup.service
# (и в VictoriaLogs: {job="systemd-journal", syslog_identifier="obs-backup"}).
# =============================================================================
[Unit]
Description=Observability Lab backup (VictoriaMetrics, PostgreSQL, Grafana, Alertmanager, configs)
Wants=network-online.target
After=network-online.target docker.service
Requires=docker.service

[Service]
Type=oneshot
User=ops
Group=ops
SupplementaryGroups=docker
WorkingDirectory=/opt/observability
Environment=STACK_DIR=/opt/observability
ExecStart=/opt/observability/scripts/backup.sh
ExecStartPost=/opt/observability/scripts/backup-verify.sh latest
SyslogIdentifier=obs-backup
Nice=10
IOSchedulingClass=best-effort
IOSchedulingPriority=7
TimeoutStartSec=2h
```

</details>

<details>
<summary><code>systemd/obs-backup.timer</code></summary>

```ini
# =============================================================================
# systemd/obs-backup.timer — ежедневный бэкап в 03:30 (+ случайная задержка до 15 мин).
# Persistent=true: если VM была выключена/на паузе в 03:30, бэкап выполнится
# при следующем старте. Проверка: systemctl list-timers obs-backup.timer
# Альтернатива на cron:  30 3 * * * cd /opt/observability && ./scripts/backup.sh
# =============================================================================
[Unit]
Description=Daily Observability Lab backup

[Timer]
OnCalendar=*-*-* 03:30:00
RandomizedDelaySec=15m
Persistent=true

[Install]
WantedBy=timers.target
```

</details>

<details>
<summary><code>systemd/obs-deadman.service</code></summary>

```ini
# =============================================================================
# systemd/obs-deadman.service — один такт внешнего dead man's switch
# (scripts/deadman-ping.sh, ADR-0012). Запускается таймером obs-deadman.timer.
# Устанавливается `make deadman-install` (пути/пользователь подставляются
# из REMOTE_DIR/VM_USER). Логи: journalctl -u obs-deadman.service — только смены
# состояния и ошибки (и в VictoriaLogs: {job="systemd-journal", syslog_identifier="obs-deadman"}).
# Нет Requires=docker.service намеренно: если Docker мёртв, скрипт должен успеть
# послать /fail с причиной, а не тихо не стартовать.
# =============================================================================
[Unit]
Description=Observability Lab external dead man's switch ping (ADR-0012)
Wants=network-online.target
After=network-online.target docker.service

[Service]
Type=oneshot
User=ops
Group=ops
SupplementaryGroups=docker
WorkingDirectory=/opt/observability
Environment=STACK_DIR=/opt/observability
ExecStart=/opt/observability/scripts/deadman-ping.sh
SyslogIdentifier=obs-deadman
# Такт — минута: зависший запуск не должен задерживать следующий.
TimeoutStartSec=55s
```

</details>

<details>
<summary><code>systemd/obs-deadman.timer</code></summary>

```ini
# =============================================================================
# systemd/obs-deadman.timer — такт внешнего dead man's switch: раз в минуту.
# Внешний сервис настройте на period 1 min и grace 5 min (README 10.2, ADR-0012).
# Проверка: systemctl list-timers obs-deadman.timer; make deadman-check
# =============================================================================
[Unit]
Description=Observability Lab dead man's switch: ping every minute

[Timer]
OnBootSec=1min
OnUnitActiveSec=1min
AccuracySec=5s

[Install]
WantedBy=timers.target
```

</details>

<details>
<summary><code>terraform/.terraform.lock.hcl</code></summary>

```hcl
# This file is maintained automatically by "terraform init".
# Manual edits may be lost in future updates.

provider "registry.terraform.io/hashicorp/local" {
  version     = "2.9.1"
  constraints = "~> 2.5"
  hashes = [
    "h1:qGLHCuYSus+uHNnoEL4SuJqOs5yrNOcB7gnuHoVqizo=",
    "zh:25606c7a5e308144fb627f6e31611bb52ff72bb9ae2d27af39673ab1a6b3c1bf",
    "zh:2568c4ef4dab31821f6f7040af0d1a2aa2b9455b8d9cc546598b791b8ada34cd",
    "zh:25ac210f136042047975896e5e11fe6012425301c826d6b7ce22a49f96a1e0e8",
    "zh:55d3a7bf01eced8e1f259b548020ef1221c5687e0fe6b5b30f81ad0b4121ff12",
    "zh:6168d6934777b853c57815baa18a54101c604a6f1124ca47cd23d016c6f2f1e5",
    "zh:63c0aa17c8373f761123376226debffd1f2259901ff259d4547c520def9a6787",
    "zh:6d1f1572db6c85bd6d6b1b1deef247084e189816875f67e6bcc5d4736794e0a9",
    "zh:78d5eefdd9e494defcb3c68d282b8f96630502cac21d1ea161f53cfe9bb483b3",
    "zh:a8ea1c155bd5e0d695a28d3c0e2f542de8844e1791ea021f015a3f08e1c059e1",
    "zh:ccd790f97269509ade0574ef63c955d3943cb1d812c59177bd85ce4c1d17ca0f",
    "zh:dcfc17bb666e659a9daa9ff52fd8f6ec9ea519868726015e645955c372296332",
    "zh:eb83abbfa7f52cba609b48cbb9a6a5cab07780a672b2020fc2ba190e699a2516",
    "zh:eedffca70074ae153790fb23c4ace8d1637a60ceba4e3c42c8eaeda7c1f9d10f",
  ]
}

provider "registry.terraform.io/hashicorp/random" {
  version     = "3.9.1"
  constraints = "~> 3.7"
  hashes = [
    "h1:g40qr7yDmIpaur4SsK5BcOda3HSo1RJ6zHVMqN4EJ+0=",
    "zh:05f4734c1f0be840b711b3eff259ebc5fca436784c728955b1678078466f48d7",
    "zh:0b91bf19371d012434eba1deeb6aab77158def9b39601dcbd94450b3974a2a26",
    "zh:0ee6eacd47ec00183d55d726a4b6c4ce951a199f944bf22f1aa58392ebdfa7a2",
    "zh:19388a4074b76a89a43a6c8328d7ae8ee2e7de3d346af51e80d3e6d3d12925f1",
    "zh:23e74d48c5e2ac2e823fd527f49fee9db37d32a1990c9e3bf126ead697b843eb",
    "zh:3cabf7fbd096c520064aae3aba61aba670af83ab91291a71fa1b1332929c2b7f",
    "zh:5c0a3b8af0be60be4eca12ddee385cfa8babc1ec8e98cdf9de2f2274c73eabfa",
    "zh:60b4f8a8ef18f52bf8e19215229dae408bee732825964092db7c989fd2de4097",
    "zh:7359015acfedcbd6366f2329c854cf8d3c8ca5cd0faa89d2d37db358d6eba6c5",
    "zh:78d5eefdd9e494defcb3c68d282b8f96630502cac21d1ea161f53cfe9bb483b3",
    "zh:7b38758402f0e13a1071162da28994023cd2ac676e54af350c9ffd8dfa73fa7b",
    "zh:7c7fbb8895eb75bb4de1f933e98553bd99c8d048c89a925ddba490aa5a67f7dc",
    "zh:8c2b8c6a7ccdec16b73e2fb9f3700ea097f58c592571e4c5de60c93d2301732c",
  ]
}

provider "registry.terraform.io/hashicorp/tls" {
  version     = "4.4.2"
  constraints = "~> 4.1"
  hashes = [
    "h1:cMw+jmw1zbZ2Tgl2zwm1pU3S5jySk9i2W3ZRzu7YaVI=",
    "zh:034fdb3f45f0fe3e6fc905bfe451eab8f7055c253f27c787470f550621993c4b",
    "zh:16a5d4055a8e2f6d35e139d6c4c23fb8c53d9f6105b8d509030bb9720b301e02",
    "zh:2d4009339fcbb2c9c2fe0eeb1cd9154d8bc06794c1c34265a32f97a5a56001f7",
    "zh:3ee85048c51bbc06c7327c5aadf621e360d87fa39fbf7910eabb2a4e9edd98d4",
    "zh:4d5ba1e4e9c5054ff123286a53d8d3e082818f20162f5cbdd3b0c634fab0b3f6",
    "zh:4e55f5c32d9e2e87eec31a874535a4916ba5add06c1123dd4ae5d5c0909f785d",
    "zh:8cd5cd017c2e8c93f9beb7f54776480210f22b2498a8fdf90dc01dfdf0930ba2",
    "zh:a3996a6ffa641d1670cebde54421441f858104702a3c512c85b832eab3eaf564",
    "zh:ab88ea84cef01a0cbdc8f65fb67fc6e840ad1475844a0f4995a7559816bc592e",
    "zh:aef59a5322085ec071013fa79621ec75716846ce25f98fb181233df657e60d03",
    "zh:dfb0f5cfe5b139cdddb941baae0d40f793c7080546f7a46988c5df2644c010bb",
    "zh:e5b9b260e468fed152a31a7a815eaf4cb048e579857d7da883cdf6fa012415f9",
    "zh:f569b65999264a9416862bca5cd2a6177d94ccb0424f3a4ef424428912b9cb3c",
  ]
}

provider "registry.terraform.io/kreuzwerker/docker" {
  version     = "4.7.0"
  constraints = "~> 4.5"
  hashes = [
    "h1:HzzytbpOhZJuIsTJsxq0iN/mtrTkktS+goYm0+fBV9o=",
    "zh:218c89bc881f743d3badd045020015d4ea3fde20837638c6fb8e4425a1330baa",
    "zh:3f3ee5c3fe666c987e34ea0e5603bd1b799d21d0a604dc9e8df3bda59f68cc6c",
    "zh:58f6556d86ddedfbd277f0420666a2745ba85767fd5b97ced6564ff4a485d01e",
    "zh:5d8a2a3dafccdb91d24c30d6afa88c769de997b0c21f7b85de71d190336679ea",
    "zh:60a0450abe71db342cac8f9330cf8ca094ba4cce4a64ff5f41b2fc42615441e0",
    "zh:8169b9fed00c32db386a9cc0def03bfb654376f11bf6028ab1ac9516408ff6ef",
    "zh:90c3ec18bdfcbaac5a30749ac9b4fed199a64ad0cb75294ade47dc4d3d4e6e53",
    "zh:94128877ef7c7b04f9692c6d6d08a9cfd95a94ec067138ba225bec30575130b4",
    "zh:a24dbfa5501d2cbe722c95c26a6ff30689e1b7b7dbb4f58d79923f668b1358bb",
    "zh:a3f6e72b9b28f09cae8006456d280898c55a13df9392cc5612ee62b1025c4338",
    "zh:bc38def867b9438cce32208090acd6a50d18666e9ec4aa5d01071f02c46e0d38",
    "zh:bd3f7d851e13b7bc77ed4f6ee9ea10b2af715aa87ab954757341db184382b53f",
  ]
}
```

</details>

<details>
<summary><code>terraform/.tflint.hcl</code></summary>

```hcl
# tflint: правила плагина terraform (встроен в tflint), пресет recommended.
config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
```

</details>

<details>
<summary><code>terraform/backend.tf</code></summary>

```hcl
# =============================================================================
# backend.tf — хранение state.
#
# По умолчанию: локальный backend (terraform/terraform.tfstate на хост-машине).
# ВНИМАНИЕ: state содержит приватные ключи CA/сервера и пароли — файл в
# .gitignore, храните его как секрет (см. `make backup-host-secrets`).
# =============================================================================
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}

# -----------------------------------------------------------------------------
# Пример remote state в ЛОКАЛЬНОМ S3-совместимом хранилище (MinIO из профиля
# backup-s3, docker-compose.minio.yml). Полностью офлайн, без облаков.
#
# Порядок перехода (все команды — на [HOST]):
#   1. terraform.tfvars: enable_minio = true  ->  make apply && make sync && make up
#      (minio-init создаст бакет "tfstate").
#   2. Пробросьте S3 API MinIO на хост:  make tunnel-minio   (127.0.0.1:9000)
#   3. export AWS_ACCESS_KEY_ID=obs-minio
#      export AWS_SECRET_ACCESS_KEY="$(ssh ops@192.168.56.10 cat /opt/observability/.generated/secrets/minio_root_password)"
#   4. Закомментируйте выше блок terraform с backend "local",
#      раскомментируйте блок ниже и выполните:
#         terraform init -migrate-state
#
# Оговорка: MinIO работает на той же VM, которой управляет этот Terraform —
# для тренировки это допустимо, но при потере VM потеряется и state.
# Для "честного" remote state поднимите тот же образ MinIO на хост-машине.
#
# terraform {
#   backend "s3" {
#     bucket                      = "tfstate"
#     key                         = "obs-lab/terraform.tfstate"
#     region                      = "us-east-1"
#     endpoints                   = { s3 = "http://127.0.0.1:9000" }
#     use_path_style              = true
#     skip_credentials_validation = true
#     skip_requesting_account_id  = true
#     skip_metadata_api_check     = true
#     skip_region_validation      = true
#     skip_s3_checksum            = true
#     use_lockfile                = true # Terraform >= 1.10: блокировка через объект .tflock
#   }
# }
# -----------------------------------------------------------------------------
```

</details>

<details>
<summary><code>terraform/docker_foundation.tf</code></summary>

```hcl
# =============================================================================
# docker_foundation.tf — базовый слой Docker на VM: внешние сети и тома.
# Compose подключается к ним как external: true (имена: <stack_prefix>_<ключ>),
# поэтому `docker compose down -v` НЕ удаляет данные — тома живут, пока их
# не удалит `terraform destroy`. Контейнеры Terraform не создаёт.
# =============================================================================
resource "docker_network" "this" {
  for_each = var.docker_networks

  name     = "${var.stack_prefix}_${each.key}"
  driver   = "bridge"
  internal = each.value.internal

  ipam_config {
    subnet  = each.value.subnet
    gateway = each.value.gateway
  }

  labels {
    label = "com.obs-lab.managed-by"
    value = "terraform"
  }

  labels {
    label = "com.obs-lab.network"
    value = each.key
  }

  depends_on = [terraform_data.host_ready]
}

resource "docker_volume" "this" {
  for_each = toset(var.docker_volumes)

  name   = "${var.stack_prefix}_${each.key}"
  driver = "local"

  labels {
    label = "com.obs-lab.managed-by"
    value = "terraform"
  }

  labels {
    label = "com.obs-lab.volume"
    value = each.key
  }

  depends_on = [terraform_data.host_ready]
}
```

</details>

<details>
<summary><code>terraform/main.tf</code></summary>

```hcl
# =============================================================================
# main.tf — общие locals, проверка готовности VM и передача сгенерированных
# артефактов (.env, TLS, секреты, htpasswd, allowlist) на VM по SSH.
# Контейнеры стека здесь НЕ создаются — их запускает Docker Compose.
# =============================================================================
locals {
  repo_root     = abspath("${path.module}/..")
  out_dir       = "${local.repo_root}/.generated"
  ca_dir        = "${local.out_dir}/ca"
  vm_bundle_dir = "${local.out_dir}/vm"

  remote_generated_dir = "${var.remote_dir}/.generated"

  # Имена сервисов фиксированы: они же используются в configs/nginx/templates.
  service_hosts = ["grafana", "app", "alerts", "vm", "logs"]
  service_fqdns = [for h in local.service_hosts : "${h}.${var.lab_domain}"]
  tls_dns_names = distinct(concat(local.service_fqdns, var.extra_san_dns_names))

  edge_bind_ip    = var.edge_bind_ip != "" ? var.edge_bind_ip : var.vm_host
  tls_ip_sans     = distinct(compact([var.vm_host, local.edge_bind_ip == "0.0.0.0" ? "" : local.edge_bind_ip]))
  docker_subnets  = [for name in sort(keys(var.docker_networks)) : var.docker_networks[name].subnet]
  compose_files   = concat(["docker-compose.yml"], var.enable_minio ? ["docker-compose.minio.yml"] : [], var.enable_debug_ports ? ["docker-compose.debug.yml"] : [])
  compose_profile = compact([var.alerting_mode == "offline" ? "offline" : "", var.enable_minio ? "backup-s3" : ""])

  ssh_private_key = var.ssh_private_key_path != "" ? file(pathexpand(var.ssh_private_key_path)) : null
  docker_ssh_opts = concat(
    ["-o", "StrictHostKeyChecking=accept-new", "-o", "ConnectTimeout=10", "-o", "ServerAliveInterval=30"],
    var.ssh_private_key_path != "" ? ["-i", pathexpand(var.ssh_private_key_path)] : []
  )

  generated_files_fingerprint = sha256(join(",", concat(
    [
      local_sensitive_file.stack_env.id,
      local_file.allowlist.id,
      local_sensitive_file.htpasswd.id,
      local_file.vm_ca_crt.id,
      local_file.server_crt.id,
      local_sensitive_file.server_key.id,
    ],
    [for name in sort(tolist(local.secret_names)) : local_sensitive_file.secret[name].id]
  )))
}

# -----------------------------------------------------------------------------
# 1. Проверка готовности VM: Docker, Compose, права, ресурсы, время.
#    Повторный прогон: terraform apply -replace=terraform_data.host_ready
# -----------------------------------------------------------------------------
resource "terraform_data" "host_ready" {
  triggers_replace = [var.vm_host, var.vm_ssh_port, var.vm_user, var.remote_dir]

  connection {
    type        = "ssh"
    host        = var.vm_host
    port        = var.vm_ssh_port
    user        = var.vm_user
    private_key = local.ssh_private_key
    agent       = var.ssh_use_agent
    timeout     = "2m"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "echo '== obs-lab: проверка готовности VM =='",
      "command -v docker >/dev/null 2>&1 || { echo 'FAIL: docker не установлен - выполните make bootstrap'; exit 1; }",
      "docker info >/dev/null 2>&1 || { echo 'FAIL: ${var.vm_user} не имеет доступа к Docker (группа docker, перелогиньтесь)'; exit 1; }",
      "docker compose version",
      "test -d '${var.remote_dir}' && test -w '${var.remote_dir}' || { echo 'FAIL: нет каталога ${var.remote_dir} с правом записи'; exit 1; }",
      "cpus=$(nproc); test \"$cpus\" -ge ${var.host_min_cpus} || { echo \"FAIL: vCPU=$cpus < ${var.host_min_cpus}\"; exit 1; }",
      "mem=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo); test \"$mem\" -ge ${var.host_min_memory_mb} || { echo \"FAIL: RAM=$${mem}MiB < ${var.host_min_memory_mb}MiB\"; exit 1; }",
      "disk=$(df -BG --output=avail /var/lib | tail -n1 | tr -dc '0-9'); test \"$disk\" -ge ${var.host_min_free_disk_gb} || { echo \"FAIL: свободно $${disk}G < ${var.host_min_free_disk_gb}G\"; exit 1; }",
      "echo \"NTP synchronized: $(timedatectl show -p NTPSynchronized --value 2>/dev/null || echo unknown)\"",
      "echo \"OK: vCPU=$cpus RAM=$${mem}MiB free=$${disk}G\"",
    ]
  }
}

# -----------------------------------------------------------------------------
# 2. Передача сгенерированных файлов на VM.
#    Пересоздаётся автоматически при любом изменении содержимого.
#    На VM: каталог .generated = 0700 (владелец ops), файлы внутри 0444 —
#    так они читаются из контейнеров с любым UID, но недоступны другим
#    пользователям VM. Приватный ключ CA на VM НЕ передаётся.
# -----------------------------------------------------------------------------
resource "terraform_data" "push_generated" {
  triggers_replace = [local.generated_files_fingerprint, var.remote_dir]

  depends_on = [terraform_data.host_ready]

  connection {
    type        = "ssh"
    host        = var.vm_host
    port        = var.vm_ssh_port
    user        = var.vm_user
    private_key = local.ssh_private_key
    agent       = var.ssh_use_agent
    timeout     = "2m"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "install -d -m 0700 '${local.remote_generated_dir}'",
      "rm -rf '${local.remote_generated_dir}/tls' '${local.remote_generated_dir}/secrets' '${local.remote_generated_dir}/nginx'",
    ]
  }

  provisioner "file" {
    source      = "${local.vm_bundle_dir}/"
    destination = local.remote_generated_dir
  }

  provisioner "file" {
    source      = local_sensitive_file.stack_env.filename
    destination = "${var.remote_dir}/.env"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eu",
      "chmod 0700 '${local.remote_generated_dir}'",
      "chmod 0755 '${local.remote_generated_dir}/tls' '${local.remote_generated_dir}/secrets' '${local.remote_generated_dir}/nginx'",
      "chmod 0444 '${local.remote_generated_dir}'/tls/* '${local.remote_generated_dir}'/secrets/* '${local.remote_generated_dir}'/nginx/*",
      "chmod 0600 '${var.remote_dir}/.env'",
      "echo \"OK: артефакты переданы в ${var.remote_dir}\"",
    ]
  }
}
```

</details>

<details>
<summary><code>terraform/outputs.tf</code></summary>

```hcl
# =============================================================================
# outputs.tf — то, что нужно человеку после `terraform apply`.
# Пароли: terraform output -raw grafana_admin_password / basic_auth_password
# =============================================================================
output "urls" {
  description = "Адреса UI стенда."
  value       = { for h in local.service_hosts : h => "https://${h}.${var.lab_domain}/" }
}

output "etc_hosts_line" {
  description = "Строка для /etc/hosts хост-машины."
  value       = "${var.vm_host} ${join(" ", local.service_fqdns)}"
}

output "ca_certificate_path" {
  description = "Root CA для импорта в доверенные хоста."
  value       = local_file.ca_crt.filename
}

output "server_certificate_not_after" {
  description = "Дата окончания действия серверного сертификата."
  value       = tls_locally_signed_cert.server.validity_end_time
}

output "grafana_admin_user" {
  value = var.grafana_admin_user
}

output "grafana_admin_password" {
  value     = random_password.grafana_admin.result
  sensitive = true
}

output "basic_auth_user" {
  value = var.basic_auth_user
}

output "basic_auth_password" {
  value     = random_password.basic_auth.result
  sensitive = true
}

output "docker_networks" {
  description = "Созданные Docker-сети."
  value       = { for k, n in docker_network.this : k => n.name }
}

output "docker_volumes" {
  description = "Созданные Docker-тома."
  value       = { for k, v in docker_volume.this : k => v.name }
}

output "compose_files" {
  value = join(":", local.compose_files)
}

output "compose_profiles" {
  value = join(",", local.compose_profile)
}

output "next_steps" {
  value = <<-EOT
    1) [HOST] sudo sh -c 'echo "${var.vm_host} ${join(" ", local.service_fqdns)}" >> /etc/hosts'
    2) [HOST] доверьте CA: ${local_file.ca_crt.filename} (см. README, раздел "Доверие к локальному CA")
    3) [HOST] make sync && make up && make verify
    4) Откройте https://grafana.${var.lab_domain}/ (логин ${var.grafana_admin_user}, пароль: make passwords)
  EOT
}
```

</details>

<details>
<summary><code>terraform/providers.tf</code></summary>

```hcl
# =============================================================================
# providers.tf — Docker-провайдер подключается к Docker Engine на VM по SSH
# (docker system dial-stdio). Требования: OpenSSH-клиент на хосте, доступ по
# ключу без пароля, пользователь VM состоит в группе docker.
# tls / random / local работают локально на хост-машине и настройки не требуют.
# =============================================================================
provider "docker" {
  host     = "ssh://${var.vm_user}@${var.vm_host}:${var.vm_ssh_port}"
  ssh_opts = local.docker_ssh_opts
}
```

</details>

<details>
<summary><code>terraform/secrets.tf</code></summary>

```hcl
# =============================================================================
# secrets.tf — генерация паролей и рендер конфигурации окружения.
# Все секреты — отдельные файлы (Docker secrets в Compose), в .env их НЕТ.
# random_password хранится в state и стабилен между apply.
# =============================================================================
resource "random_password" "grafana_admin" {
  length  = 24
  special = false
}

resource "random_password" "grafana_secret_key" {
  length  = 40
  special = false
}

resource "random_password" "postgres_superuser" {
  length  = 32
  special = false
}

resource "random_password" "app_db" {
  length  = 32
  special = false
}

resource "random_password" "pg_exporter" {
  length  = 32
  special = false
}

resource "random_password" "minio_root" {
  length  = 32
  special = false
}

resource "random_password" "basic_auth" {
  length  = 24
  special = false
}

locals {
  # Статический набор имён (for_each не может итерироваться по чувствительной map).
  secret_names = toset([
    "grafana_admin_password",
    "grafana_secret_key",
    "postgres_superuser_password",
    "app_db_password",
    "pg_exporter_password",
    "minio_root_password",
    "telegram_bot_token",
    "telegram_chat_id",
    "deadman_url",
  ])

  secret_values = {
    grafana_admin_password      = random_password.grafana_admin.result
    grafana_secret_key          = random_password.grafana_secret_key.result
    postgres_superuser_password = random_password.postgres_superuser.result
    app_db_password             = random_password.app_db.result
    pg_exporter_password        = random_password.pg_exporter.result
    minio_root_password         = random_password.minio_root.result
    telegram_bot_token          = var.telegram_bot_token
    telegram_chat_id            = var.telegram_chat_id
    deadman_url                 = var.deadman_url
  }
}

# .generated/vm/secrets/<имя> -> VM: /opt/observability/.generated/secrets/<имя>
resource "local_sensitive_file" "secret" {
  for_each             = local.secret_names
  content              = local.secret_values[each.key]
  filename             = "${local.vm_bundle_dir}/secrets/${each.key}"
  file_permission      = "0600"
  directory_permission = "0700"
}

# htpasswd для Basic Auth nginx (bcrypt-хеш стабилен: хранится в state random_password).
resource "local_sensitive_file" "htpasswd" {
  content              = "${var.basic_auth_user}:${random_password.basic_auth.bcrypt_hash}\n"
  filename             = "${local.vm_bundle_dir}/nginx/htpasswd"
  file_permission      = "0600"
  directory_permission = "0700"
}

# IP allowlist (geo-блок nginx): allowed_cidrs + подсети Docker-сетей стенда.
resource "local_file" "allowlist" {
  content = templatefile("${path.module}/templates/allowlist.conf.tftpl", {
    allowed_cidrs  = var.allowed_cidrs
    docker_subnets = local.docker_subnets
  })
  filename             = "${local.vm_bundle_dir}/nginx/allowlist.conf"
  file_permission      = "0644"
  directory_permission = "0700"
}

# .env для Docker Compose (набор ключей = .env.example).
resource "local_sensitive_file" "stack_env" {
  content = templatefile("${path.module}/templates/stack.env.tftpl", {
    stack_prefix                    = var.stack_prefix
    compose_file                    = join(":", local.compose_files)
    compose_profiles                = join(",", local.compose_profile)
    timezone                        = var.timezone
    lab_domain                      = var.lab_domain
    vm_ip                           = var.vm_host
    edge_bind_ip                    = local.edge_bind_ip
    docker_host_gateway_ip          = var.docker_host_gateway_ip
    vm_retention                    = var.vm_retention
    vl_retention                    = var.vl_retention
    vl_max_disk_usage               = var.vl_max_disk_usage
    vmagent_max_disk_usage          = var.vmagent_max_disk_usage
    vt_retention                    = var.vt_retention
    vt_max_disk_usage               = var.vt_max_disk_usage
    vmagent_max_hourly_series       = var.vmagent_max_hourly_series
    vmagent_max_daily_series        = var.vmagent_max_daily_series
    vmagent_series_limit_per_target = var.vmagent_series_limit_per_target
    otel_traces_sample_ratio        = var.otel_traces_sample_ratio
    alertmanager_config             = var.alerting_mode == "offline" ? "alertmanager.offline.yml" : "alertmanager.yml"
    alert_env                       = var.alert_env
    grafana_admin_user              = var.grafana_admin_user
    nginx_rate_limit_rps            = var.nginx_rate_limit_rps
    traffic_rps                     = var.traffic_rps
    demo_app_version                = var.demo_app_version
    backup_root                     = var.backup_root
    backup_retention_days           = var.backup_retention_days
    minio_root_user                 = var.minio_root_user
    minio_bucket                    = var.minio_bucket
  })
  filename             = "${local.out_dir}/stack.env"
  file_permission      = "0600"
  directory_permission = "0700"
}
```

</details>

<details>
<summary><code>terraform/templates/allowlist.conf.tftpl</code></summary>

```hcl
# СГЕНЕРИРОВАН Terraform (terraform/templates/allowlist.conf.tftpl).
# IP allowlist для служебных UI (grafana/alerts/vm/logs): 1 = доступ разрешён.
# Подсети Docker-сетей стенда нужны для blackbox-проб и hairpin-трафика.
geo $lab_allowed {
    default 0;
    127.0.0.1/32 1;
%{ for cidr in docker_subnets ~}
    ${cidr} 1;
%{ endfor ~}
%{ for cidr in allowed_cidrs ~}
    ${cidr} 1;
%{ endfor ~}
}
```

</details>

<details>
<summary><code>terraform/templates/stack.env.tftpl</code></summary>

```hcl
# =============================================================================
# .env — СГЕНЕРИРОВАН Terraform (terraform/templates/stack.env.tftpl).
# Не редактируйте на VM вручную: меняйте terraform.tfvars и выполняйте make apply.
# Набор ключей обязан совпадать с .env.example (проверяется `make lint`).
# Секретов здесь нет — они в .generated/secrets/* (Docker secrets).
# =============================================================================
STACK_PREFIX=${stack_prefix}
COMPOSE_FILE=${compose_file}
COMPOSE_PROFILES=${compose_profiles}
TZ=${timezone}
LAB_DOMAIN=${lab_domain}
VM_IP=${vm_ip}
EDGE_BIND_IP=${edge_bind_ip}
DOCKER_HOST_GATEWAY_IP=${docker_host_gateway_ip}
VM_RETENTION=${vm_retention}
VL_RETENTION=${vl_retention}
VL_MAX_DISK_USAGE=${vl_max_disk_usage}
VMAGENT_MAX_DISK_USAGE=${vmagent_max_disk_usage}
VT_RETENTION=${vt_retention}
VT_MAX_DISK_USAGE=${vt_max_disk_usage}
VMAGENT_MAX_HOURLY_SERIES=${vmagent_max_hourly_series}
VMAGENT_MAX_DAILY_SERIES=${vmagent_max_daily_series}
VMAGENT_SERIES_LIMIT_PER_TARGET=${vmagent_series_limit_per_target}
OTEL_TRACES_SAMPLE_RATIO=${otel_traces_sample_ratio}
ALERTMANAGER_CONFIG=${alertmanager_config}
ALERT_ENV=${alert_env}
GRAFANA_ADMIN_USER=${grafana_admin_user}
NGINX_RATE_LIMIT_RPS=${nginx_rate_limit_rps}
TRAFFIC_RPS=${traffic_rps}
DEMO_APP_VERSION=${demo_app_version}
BACKUP_ROOT=${backup_root}
BACKUP_RETENTION_DAYS=${backup_retention_days}
MINIO_ROOT_USER=${minio_root_user}
MINIO_BUCKET=${minio_bucket}
```

</details>

<details>
<summary><code>terraform/terraform.tfvars.example</code></summary>

```hcl
# =============================================================================
# terraform.tfvars.example -> скопируйте в terraform.tfvars и поправьте.
#   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# terraform.tfvars в .gitignore (содержит токен Telegram).
# Значения ниже согласованы с cloud-init/, make.env.example и .env.example.
# =============================================================================

# --- Доступ к VM (IP менять здесь + cloud-init/network-config + make.env) ---
vm_host              = "192.168.56.10"
vm_ssh_port          = 22
vm_user              = "ops"
ssh_private_key_path = "~/.ssh/obs-lab_ed25519"
ssh_use_agent        = false
remote_dir           = "/opt/observability"

# --- Минимальные ресурсы VM для проверки готовности ---
host_min_cpus         = 2
host_min_memory_mb    = 5500
host_min_free_disk_gb = 20

# --- Стенд и сеть ---
stack_prefix           = "obs"
lab_domain             = "lab.local"
extra_san_dns_names    = []
edge_bind_ip           = ""
allowed_cidrs          = ["192.168.56.0/24"]
docker_host_gateway_ip = "172.17.0.1"
timezone               = "UTC"

docker_networks = {
  edge       = { subnet = "172.30.10.0/24", gateway = "172.30.10.1", internal = false }
  monitoring = { subnet = "172.30.20.0/24", gateway = "172.30.20.1", internal = false }
  app        = { subnet = "172.30.30.0/24", gateway = "172.30.30.1", internal = true }
  dockerapi  = { subnet = "172.30.40.0/24", gateway = "172.30.40.1", internal = true }
}

docker_volumes = [
  "vm_data",
  "vl_data",
  "vmagent_data",
  "pg_data",
  "grafana_data",
  "alertmanager_data",
  "alloy_data",
  "minio_data",
  "vt_data",
]

# --- Хранение ---
vm_retention           = "30d"
vl_retention           = "14d"
vl_max_disk_usage      = "8GiB"
vmagent_max_disk_usage = "1GB"
vt_retention           = "7d"
vt_max_disk_usage      = "4GiB"

# --- Защита от взрыва кардинальности (vmagent): лимиты уникальных рядов ---
vmagent_max_hourly_series       = 200000
vmagent_max_daily_series        = 500000
vmagent_series_limit_per_target = 20000

# --- Трейсинг: доля сохраняемых трейсов demo-app (0..1) ---
otel_traces_sample_ratio = 1

# --- Алертинг: "telegram" или "offline" (Mailpit, без интернета) ---
alerting_mode      = "telegram"
alert_env          = "lab"
telegram_bot_token = "CHANGE_ME_TELEGRAM_BOT_TOKEN"
telegram_chat_id   = "-1001234567890"

# --- Внешний dead man's switch (ADR-0012, README 10.2): по умолчанию выключен ---
# URL — секрет: удобнее export TF_VAR_deadman_url=https://hc-ping.com/<uuid>. Строку ниже
# раскомментируйте, только если пишете URL сюда: значение из tfvars ПЕРЕКРЫВАЕТ TF_VAR_*.
# deadman_url = "https://hc-ping.com/00000000-0000-0000-0000-000000000000"

# --- Сервисы ---
grafana_admin_user   = "admin"
basic_auth_user      = "obs-admin"
nginx_rate_limit_rps = 20
traffic_rps          = 5
demo_app_version     = "1.0.0"
enable_minio         = false
minio_root_user      = "obs-minio"
minio_bucket         = "obs-backups"
enable_debug_ports   = false

# --- Бэкапы ---
backup_root           = "/var/backups/obs-lab"
backup_retention_days = 7

# --- PKI ---
ca_validity_days          = 3650
server_cert_validity_days = 365
cert_early_renewal_days   = 30
```

</details>

<details>
<summary><code>terraform/tests/plan.tftest.hcl</code></summary>

```hcl
# =============================================================================
# terraform/tests/plan.tftest.hcl — модульные тесты конфигурации (terraform test).
# Только command = plan: ничего не создаётся, к VM никто не подключается —
# провайдер docker подменён mock_provider (Terraform >= 1.7). tls/random/local —
# настоящие провайдеры: работают локально и в plan файлов не пишут.
# Запуск: make test (scripts/lint.sh terraform-test) или вручную:
#   terraform -chdir=terraform init -backend=false && terraform -chdir=terraform test
# =============================================================================
mock_provider "docker" {}

# Общие значения для всех run: без файла ключа (file() не вызывается).
variables {
  ssh_private_key_path = ""
  ssh_use_agent        = true
}

run "defaults" {
  command = plan

  assert {
    condition     = length(docker_network.this) == 4
    error_message = "Ожидались 4 Docker-сети: edge, monitoring, app, dockerapi."
  }

  assert {
    condition     = docker_network.this["app"].internal && docker_network.this["dockerapi"].internal
    error_message = "Сети app и dockerapi должны быть internal (без выхода наружу)."
  }

  assert {
    condition     = !docker_network.this["edge"].internal && !docker_network.this["monitoring"].internal
    error_message = "Сети edge и monitoring не должны быть internal."
  }

  assert {
    condition     = docker_network.this["monitoring"].name == "obs_monitoring"
    error_message = "Имя сети: <stack_prefix>_<ключ> — на него ссылается docker-compose.yml."
  }

  assert {
    condition     = length(docker_volume.this) == 9 && contains(keys(docker_volume.this), "vt_data")
    error_message = "Ожидались 9 томов, включая vt_data (VictoriaTraces)."
  }

  assert {
    condition     = output.compose_files == "docker-compose.yml"
    error_message = "По умолчанию в COMPOSE_FILE только docker-compose.yml."
  }

  assert {
    condition     = output.compose_profiles == ""
    error_message = "По умолчанию профили Compose не включены (режим telegram, без MinIO)."
  }

  assert {
    condition     = length(tls_cert_request.server.ip_addresses) == 1 && contains(tls_cert_request.server.ip_addresses, "192.168.56.10")
    error_message = "IP SAN сертификата — адрес VM."
  }

  assert {
    condition     = length(tls_cert_request.server.dns_names) == 5 && contains(tls_cert_request.server.dns_names, "logs.lab.local")
    error_message = "DNS SAN — пять имён сервисов *.lab.local."
  }

  assert {
    condition     = strcontains(local_file.allowlist.content, "172.30.30.0/24 1;") && strcontains(local_file.allowlist.content, "192.168.56.0/24 1;")
    error_message = "allowlist nginx должен содержать подсети Docker и allowed_cidrs."
  }

  assert {
    condition     = local_sensitive_file.stack_env.file_permission == "0600" && local_sensitive_file.htpasswd.file_permission == "0600"
    error_message = ".env и htpasswd должны создаваться с правами 0600."
  }

  assert {
    condition     = length(local_sensitive_file.secret) == 9
    error_message = "Ожидались 9 файлов секретов: 8 Docker secrets и deadman_url (его читает таймер obs-deadman)."
  }

  assert {
    condition     = local_sensitive_file.secret["deadman_url"].content == ""
    error_message = "По умолчанию внешний dead man's switch выключен (deadman_url пуст)."
  }
}

run "offline_minio_debug" {
  command = plan

  variables {
    alerting_mode      = "offline"
    enable_minio       = true
    enable_debug_ports = true
    edge_bind_ip       = "0.0.0.0"
  }

  assert {
    condition     = output.compose_files == "docker-compose.yml:docker-compose.minio.yml:docker-compose.debug.yml"
    error_message = "MinIO и debug-порты добавляют свои compose-файлы в COMPOSE_FILE."
  }

  assert {
    condition     = output.compose_profiles == "offline,backup-s3"
    error_message = "Офлайн-режим и MinIO включают профили offline и backup-s3."
  }

  assert {
    condition     = length(tls_cert_request.server.ip_addresses) == 1 && contains(tls_cert_request.server.ip_addresses, "192.168.56.10")
    error_message = "0.0.0.0 (публикация для NAT) не должен попадать в SAN сертификата."
  }
}

run "custom_prefix_and_domain" {
  command = plan

  variables {
    stack_prefix        = "lab2"
    lab_domain          = "obs.test"
    extra_san_dns_names = ["grafana.obs.test", "extra.obs.test"]
  }

  assert {
    condition     = docker_network.this["edge"].name == "lab2_edge" && docker_volume.this["vm_data"].name == "lab2_vm_data"
    error_message = "Префикс стенда применяется к сетям и томам."
  }

  assert {
    condition     = length(tls_cert_request.server.dns_names) == 6 && contains(tls_cert_request.server.dns_names, "extra.obs.test")
    error_message = "SAN = 5 имён сервисов + extra_san_dns_names без дублей."
  }

  assert {
    condition     = output.etc_hosts_line == "192.168.56.10 grafana.obs.test app.obs.test alerts.obs.test vm.obs.test logs.obs.test"
    error_message = "Строка /etc/hosts строится из vm_host и lab_domain."
  }
}

# --- валидация входных переменных: ошибочные значения отклоняются ---------------
run "rejects_unknown_alerting_mode" {
  command = plan

  variables {
    alerting_mode = "pager"
  }

  expect_failures = [var.alerting_mode]
}

run "rejects_bad_stack_prefix" {
  command = plan

  variables {
    stack_prefix = "Obs-Lab"
  }

  expect_failures = [var.stack_prefix]
}

run "rejects_bad_telegram_chat_id" {
  command = plan

  variables {
    telegram_chat_id = "@my_channel"
  }

  expect_failures = [var.telegram_chat_id]
}

run "rejects_missing_volume" {
  command = plan

  variables {
    docker_volumes = ["vm_data", "vl_data"]
  }

  expect_failures = [var.docker_volumes]
}

run "rejects_sample_ratio_out_of_range" {
  command = plan

  variables {
    otel_traces_sample_ratio = 1.5
  }

  expect_failures = [var.otel_traces_sample_ratio]
}

run "rejects_tiny_series_limit" {
  command = plan

  variables {
    vmagent_series_limit_per_target = 100
  }

  expect_failures = [var.vmagent_series_limit_per_target]
}

run "rejects_plain_http_deadman_url" {
  command = plan

  variables {
    deadman_url = "http://hc-ping.com/00000000-0000-0000-0000-000000000000"
  }

  expect_failures = [var.deadman_url]
}

run "rejects_network_set_without_dockerapi" {
  command = plan

  variables {
    docker_networks = {
      edge       = { subnet = "172.30.10.0/24", gateway = "172.30.10.1", internal = false }
      monitoring = { subnet = "172.30.20.0/24", gateway = "172.30.20.1", internal = false }
      app        = { subnet = "172.30.30.0/24", gateway = "172.30.30.1", internal = true }
    }
  }

  expect_failures = [var.docker_networks]
}
```

</details>

<details>
<summary><code>terraform/tls.tf</code></summary>

```hcl
# =============================================================================
# tls.tf — локальный Root CA и SAN-сертификат для edge (nginx).
#   CA:     ECDSA P-384, по умолчанию 10 лет. Ключ остаётся ТОЛЬКО на хосте.
#   Server: ECDSA P-256, SAN = grafana/app/alerts/vm/logs.<lab_domain> + IP VM.
#   early_renewal_hours: если до истечения осталось меньше cert_early_renewal_days,
#   следующий `terraform apply` перевыпустит сертификат и передаст его на VM.
# =============================================================================
resource "tls_private_key" "ca" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P384"
}

resource "tls_self_signed_cert" "ca" {
  private_key_pem       = tls_private_key.ca.private_key_pem
  is_ca_certificate     = true
  validity_period_hours = var.ca_validity_days * 24
  allowed_uses          = ["cert_signing", "crl_signing", "digital_signature"]

  subject {
    common_name         = "Observability Lab Root CA (${var.stack_prefix})"
    organization        = "Observability Lab"
    organizational_unit = "Local Root CA - lab use only"
  }
}

resource "tls_private_key" "server" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "tls_cert_request" "server" {
  private_key_pem = tls_private_key.server.private_key_pem
  dns_names       = local.tls_dns_names
  ip_addresses    = local.tls_ip_sans

  subject {
    common_name  = local.service_fqdns[0]
    organization = "Observability Lab"
  }
}

resource "tls_locally_signed_cert" "server" {
  cert_request_pem      = tls_cert_request.server.cert_request_pem
  ca_private_key_pem    = tls_private_key.ca.private_key_pem
  ca_cert_pem           = tls_self_signed_cert.ca.cert_pem
  validity_period_hours = var.server_cert_validity_days * 24
  early_renewal_hours   = var.cert_early_renewal_days * 24
  allowed_uses          = ["digital_signature", "server_auth"]
}

# ----------------------------- файлы на хосте --------------------------------
# .generated/ca/       — CA для импорта в доверенные хоста (ca.key не покидает хост)
# .generated/vm/tls/   — то, что уезжает на VM (ca.crt, lab.crt, lab.key)
resource "local_file" "ca_crt" {
  content              = tls_self_signed_cert.ca.cert_pem
  filename             = "${local.ca_dir}/ca.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_sensitive_file" "ca_key" {
  content              = tls_private_key.ca.private_key_pem
  filename             = "${local.ca_dir}/ca.key"
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_file" "vm_ca_crt" {
  content              = tls_self_signed_cert.ca.cert_pem
  filename             = "${local.vm_bundle_dir}/tls/ca.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_file" "server_crt" {
  content              = tls_locally_signed_cert.server.cert_pem
  filename             = "${local.vm_bundle_dir}/tls/lab.crt"
  file_permission      = "0644"
  directory_permission = "0700"
}

resource "local_sensitive_file" "server_key" {
  content              = tls_private_key.server.private_key_pem
  filename             = "${local.vm_bundle_dir}/tls/lab.key"
  file_permission      = "0600"
  directory_permission = "0700"
}
```

</details>

<details>
<summary><code>terraform/variables.tf</code></summary>

```hcl
# =============================================================================
# variables.tf — все входные параметры. Значения задаются в terraform.tfvars
# (шаблон: terraform.tfvars.example). Секреты Telegram можно передать через
# переменные окружения TF_VAR_telegram_bot_token / TF_VAR_telegram_chat_id.
# =============================================================================

# ----------------------------- доступ к VM -----------------------------------
variable "vm_host" {
  description = "Статический IP VM (Host-Only/Bridged). Должен совпадать с cloud-init/network-config и make.env (VM_IP)."
  type        = string
  default     = "192.168.56.10"
  validation {
    condition     = can(cidrhost("${var.vm_host}/32", 0))
    error_message = "vm_host должен быть IPv4-адресом, например 192.168.56.10."
  }
}

variable "vm_ssh_port" {
  description = "SSH-порт VM."
  type        = number
  default     = 22
}

variable "vm_user" {
  description = "Пользователь на VM (создан vm-bootstrap.sh, состоит в группе docker)."
  type        = string
  default     = "ops"
}

variable "ssh_private_key_path" {
  description = "Путь к приватному SSH-ключу на хосте. Пустая строка = использовать ssh-agent."
  type        = string
  default     = "~/.ssh/obs-lab_ed25519"
}

variable "ssh_use_agent" {
  description = "Использовать ssh-agent для provisioner-подключений."
  type        = bool
  default     = false
}

variable "remote_dir" {
  description = "Каталог стенда на VM (создан vm-bootstrap.sh)."
  type        = string
  default     = "/opt/observability"
}

variable "host_min_cpus" {
  description = "Минимум vCPU на VM для проверки готовности."
  type        = number
  default     = 2
}

variable "host_min_memory_mb" {
  description = "Минимум RAM (МиБ) на VM для проверки готовности."
  type        = number
  default     = 5500
}

variable "host_min_free_disk_gb" {
  description = "Минимум свободного места в /var/lib (ГиБ) для проверки готовности."
  type        = number
  default     = 20
}

# ----------------------------- стенд / сеть ----------------------------------
variable "stack_prefix" {
  description = "Префикс Docker-объектов (сети/тома/проект Compose)."
  type        = string
  default     = "obs"
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,10}$", var.stack_prefix))
    error_message = "stack_prefix: 2-11 символов [a-z0-9], начинается с буквы."
  }
}

variable "lab_domain" {
  description = "Локальный домен стенда (записи в /etc/hosts хоста)."
  type        = string
  default     = "lab.local"
}

variable "extra_san_dns_names" {
  description = "Дополнительные DNS-имена для SAN серверного сертификата."
  type        = list(string)
  default     = []
}

variable "edge_bind_ip" {
  description = "IP, на котором nginx публикует 80/443. Пусто = vm_host. 0.0.0.0 — для NAT port-forwarding."
  type        = string
  default     = ""
}

variable "allowed_cidrs" {
  description = "Подсети, которым разрешён доступ к служебным UI (allowlist nginx)."
  type        = list(string)
  default     = ["192.168.56.0/24"]
}

variable "docker_host_gateway_ip" {
  description = "IP docker0 (bip из daemon.json). На нём слушает node_exporter."
  type        = string
  default     = "172.17.0.1"
}

variable "docker_networks" {
  description = "Внешние Docker-сети стенда (создаёт Terraform, использует Compose)."
  type = map(object({
    subnet   = string
    gateway  = string
    internal = bool
  }))
  default = {
    edge       = { subnet = "172.30.10.0/24", gateway = "172.30.10.1", internal = false }
    monitoring = { subnet = "172.30.20.0/24", gateway = "172.30.20.1", internal = false }
    app        = { subnet = "172.30.30.0/24", gateway = "172.30.30.1", internal = true }
    dockerapi  = { subnet = "172.30.40.0/24", gateway = "172.30.40.1", internal = true }
  }
  validation {
    condition     = alltrue([for k in ["edge", "monitoring", "app", "dockerapi"] : contains(keys(var.docker_networks), k)])
    error_message = "docker_networks должен содержать ключи edge, monitoring, app, dockerapi."
  }
}

variable "docker_volumes" {
  description = "Постоянные Docker-тома (логические имена; физические: <stack_prefix>_<имя>)."
  type        = list(string)
  default = [
    "vm_data",
    "vl_data",
    "vmagent_data",
    "pg_data",
    "grafana_data",
    "alertmanager_data",
    "alloy_data",
    "minio_data",
    "vt_data",
  ]
  validation {
    condition     = alltrue([for v in ["vm_data", "vl_data", "vmagent_data", "pg_data", "grafana_data", "alertmanager_data", "alloy_data", "minio_data", "vt_data"] : contains(var.docker_volumes, v)])
    error_message = "docker_volumes должен содержать все тома из docker-compose.yml (в т.ч. vt_data — добавлен в v1.1)."
  }
}

variable "timezone" {
  description = "Часовой пояс контейнеров (TZ)."
  type        = string
  default     = "UTC"
}

# ----------------------------- хранение --------------------------------------
variable "vm_retention" {
  description = "Retention VictoriaMetrics (-retentionPeriod), например 30d."
  type        = string
  default     = "30d"
}

variable "vl_retention" {
  description = "Retention VictoriaLogs (-retentionPeriod), например 14d."
  type        = string
  default     = "14d"
}

variable "vl_max_disk_usage" {
  description = "Потолок диска VictoriaLogs (-retention.maxDiskSpaceUsageBytes)."
  type        = string
  default     = "8GiB"
}

variable "vmagent_max_disk_usage" {
  description = "Дисковый буфер vmagent при недоступности VictoriaMetrics."
  type        = string
  default     = "1GB"
}

variable "vt_retention" {
  description = "Retention VictoriaTraces (-retentionPeriod), например 7d."
  type        = string
  default     = "7d"
}

variable "vt_max_disk_usage" {
  description = "Потолок диска VictoriaTraces (-retention.maxDiskSpaceUsageBytes)."
  type        = string
  default     = "4GiB"
}

# ----------------------------- кардинальность (vmagent) ---------------------
variable "vmagent_max_hourly_series" {
  description = "Лимит уникальных рядов, отправляемых vmagent за час (-remoteWrite.maxHourlySeries)."
  type        = number
  default     = 200000
  validation {
    condition     = var.vmagent_max_hourly_series >= 10000 && floor(var.vmagent_max_hourly_series) == var.vmagent_max_hourly_series
    error_message = "vmagent_max_hourly_series: целое число не меньше 10000 (стенд сам отдаёт ~50 тыс. рядов)."
  }
}

variable "vmagent_max_daily_series" {
  description = "Лимит уникальных рядов, отправляемых vmagent за сутки (-remoteWrite.maxDailySeries)."
  type        = number
  default     = 500000
  validation {
    condition     = var.vmagent_max_daily_series >= 10000 && floor(var.vmagent_max_daily_series) == var.vmagent_max_daily_series
    error_message = "vmagent_max_daily_series: целое число не меньше 10000."
  }
}

variable "vmagent_series_limit_per_target" {
  description = "Лимит уникальных рядов одного scrape target по умолчанию (-promscrape.seriesLimitPerTarget)."
  type        = number
  default     = 20000
  validation {
    condition     = var.vmagent_series_limit_per_target >= 1000 && floor(var.vmagent_series_limit_per_target) == var.vmagent_series_limit_per_target
    error_message = "vmagent_series_limit_per_target: целое число не меньше 1000 (node_exporter и cAdvisor отдают тысячи рядов)."
  }
}

variable "otel_traces_sample_ratio" {
  description = "Доля трейсов demo-app, которые сохраняются (OTEL_TRACES_SAMPLER_ARG, 0..1)."
  type        = number
  default     = 1
  validation {
    condition     = var.otel_traces_sample_ratio >= 0 && var.otel_traces_sample_ratio <= 1
    error_message = "otel_traces_sample_ratio должен быть в диапазоне 0..1."
  }
}

# ----------------------------- алертинг --------------------------------------
variable "alerting_mode" {
  description = "telegram — уведомления в Telegram; offline — локальный Mailpit (без интернета)."
  type        = string
  default     = "telegram"
  validation {
    condition     = contains(["telegram", "offline"], var.alerting_mode)
    error_message = "alerting_mode: telegram или offline."
  }
}

variable "alert_env" {
  description = "Значение внешней метки env для метрик и алертов."
  type        = string
  default     = "lab"
}

variable "telegram_bot_token" {
  description = "Токен бота от @BotFather."
  type        = string
  sensitive   = true
  default     = "CHANGE_ME_TELEGRAM_BOT_TOKEN"
}

variable "telegram_chat_id" {
  description = "ID чата/группы (для групп отрицательный, например -1001234567890)."
  type        = string
  default     = "-1001234567890"
  validation {
    condition     = can(regex("^-?[0-9]+$", var.telegram_chat_id))
    error_message = "telegram_chat_id должен быть целым числом."
  }
}

# Внешний dead man's switch (ADR-0012): ping-URL healthchecks.io, Better Stack
# Heartbeats и аналогов. Пусто — выключен (make verify / make doctor предупредят).
# URL сам по себе секрет: кто его знает, может «пинговать» за стенд —
# лучше TF_VAR_deadman_url, чем файл tfvars.
variable "deadman_url" {
  description = "Ping-URL внешнего heartbeat-сервиса (https://...); пусто — dead man's switch выключен."
  type        = string
  sensitive   = true
  default     = ""
  validation {
    condition     = var.deadman_url == "" || can(regex("^https://\\S+$", var.deadman_url))
    error_message = "deadman_url: пустая строка (выключено) или https://-URL без пробелов."
  }
}

# ----------------------------- сервисы ---------------------------------------
variable "grafana_admin_user" {
  description = "Логин администратора Grafana."
  type        = string
  default     = "admin"
}

variable "basic_auth_user" {
  description = "Пользователь Basic Auth nginx для alerts/vm/logs."
  type        = string
  default     = "obs-admin"
}

variable "nginx_rate_limit_rps" {
  description = "Лимит запросов nginx на IP (r/s)."
  type        = number
  default     = 20
}

variable "traffic_rps" {
  description = "Интенсивность фонового трафика traffic-gen (запросов/с)."
  type        = number
  default     = 5
}

variable "demo_app_version" {
  description = "Тег образа демо-приложения."
  type        = string
  default     = "1.0.0"
}

variable "enable_minio" {
  description = "Включить профиль backup-s3 (локальный MinIO + rclone)."
  type        = bool
  default     = false
}

variable "minio_root_user" {
  description = "Root-пользователь MinIO (пароль генерируется)."
  type        = string
  default     = "obs-minio"
}

variable "minio_bucket" {
  description = "Бакет для бэкапов в MinIO."
  type        = string
  default     = "obs-backups"
}

variable "enable_debug_ports" {
  description = "Подключить docker-compose.debug.yml (порты только на 127.0.0.1 VM, доступ через SSH-туннель)."
  type        = bool
  default     = false
}

# ----------------------------- бэкапы ----------------------------------------
variable "backup_root" {
  description = "Каталог бэкапов на VM."
  type        = string
  default     = "/var/backups/obs-lab"
}

variable "backup_retention_days" {
  description = "Сколько дней хранить локальные бэкапы."
  type        = number
  default     = 7
}

# ----------------------------- PKI -------------------------------------------
variable "ca_validity_days" {
  description = "Срок действия локального Root CA (дни)."
  type        = number
  default     = 3650
}

variable "server_cert_validity_days" {
  description = "Срок действия серверного сертификата (дни)."
  type        = number
  default     = 365
}

variable "cert_early_renewal_days" {
  description = "За сколько дней до истечения `terraform apply` перевыпустит сертификат."
  type        = number
  default     = 30
}
```

</details>

<details>
<summary><code>terraform/versions.tf</code></summary>

```hcl
# =============================================================================
# versions.tf — версии Terraform и провайдеров.
# Ограничения "~>" фиксируют мажор/минор; точные версии (с хешами) фиксирует
# файл .terraform.lock.hcl, который создаётся при `terraform init` и должен
# быть закоммичен. Обновление: `terraform init -upgrade` + ревью diff lock-файла.
# =============================================================================
terraform {
  # >= 1.7: terraform test с mock_provider (terraform/tests/*.tftest.hcl).
  required_version = ">= 1.7.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.5"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
```

</details>

<details>
<summary><code>tests/alert-coverage.min</code></summary>

```text
# Порог покрытия правил unit-тестами, % от числа алертов (scripts/alert-coverage.sh --check,
# make lint / CI). Храповик: подняли покрытие — поднимите порог, чтобы оно не откатилось незаметно.
unit=82
```

</details>

<details>
<summary><code>tests/alertmanager/routes.txt</code></summary>

```text
# =============================================================================
# tests/alertmanager/routes.txt — тесты маршрутизации Alertmanager
# (amtool config routes test --verify.receivers). Запуск: make test.
# Формат строки: <конфиг>;<ожидаемые получатели через запятую>;<метки алерта через пробел>
# Пустые строки и строки с # игнорируются.
# =============================================================================

# --- режим telegram (configs/alertmanager/alertmanager.yml) ---
alertmanager.yml;blackhole;alertname=Watchdog severity=none
alertmanager.yml;blackhole;alertname=LogsWatchdog severity=none
alertmanager.yml;telegram-warning;alertname=ChaosE2ETest severity=warning test_id=e2e-1700000000
alertmanager.yml;telegram-critical;alertname=DemoAppDown severity=critical service=demo-app
alertmanager.yml;telegram-critical;alertname=SLOErrorBudgetBurnPage severity=critical service=demo-app slo=demo-app-availability
alertmanager.yml;telegram-warning;alertname=SLOErrorBudgetBurnTicket severity=warning service=demo-app slo=demo-app-latency
alertmanager.yml;telegram-warning;alertname=HostHighCpuUsage severity=warning instance=obs-vm
alertmanager.yml;telegram-warning;alertname=SSHBruteForceDetected severity=warning service=ssh ip=10.0.0.5
alertmanager.yml;telegram-info;alertname=HostRebooted severity=info
alertmanager.yml;telegram-warning;alertname=UnknownSeverity severity=page

# --- офлайн-режим (configs/alertmanager/alertmanager.offline.yml) ---
alertmanager.offline.yml;blackhole;alertname=Watchdog severity=none
alertmanager.offline.yml;blackhole;alertname=LogsWatchdog severity=none
alertmanager.offline.yml;mail-warning;alertname=ChaosE2ETest severity=warning test_id=e2e-1700000000
alertmanager.offline.yml;mail-critical;alertname=PostgresDown severity=critical
alertmanager.offline.yml;mail-warning;alertname=EdgeHttp5xxLogBurst severity=warning service=nginx
alertmanager.offline.yml;mail-info;alertname=ProbeSlow severity=info
```

</details>

<details>
<summary><code>tests/e2e/scenarios.txt</code></summary>

```text
# =============================================================================
# tests/e2e/scenarios.txt — сквозные сценарии scripts/chaos-test.sh как данные:
#   * алерт, который сценарий обязан поднять до уведомления (уровень e2e
#     в scripts/alert-coverage.sh);
#   * бюджет: уведомление не позже чем через N секунд после инъекции —
#     опровержимое обещание, которое проверяет замер (scripts/lib/detection.sh);
#   * накопление: сколько окну выражения нужно, чтобы при силе сбоя ЭТОГО сценария
#     дойти до порога (окно × порог / сила сбоя; 0 — правило без окна). Число
#     явное и проверяемое: make lint (model) требует накопление ≤ окна модели W и
#     бюджет ≥ граница «без окна» + накопление — для всех severity, и critical тоже;
#   * сигнал: выражение, которое становится непустым, когда сам сбой уже виден
#     в хранилище (отметка t1). MetricsQL или logsql:<LogsQL> для VictoriaLogs.
# Поменяли ручку (scrape_interval, interval группы, for, group_wait, evalDelay) —
# модель пересчитается сама, lint покажет устаревший бюджет. Длительность сценария
# по умолчанию не меньше бюджета, иначе алерт не успеет.
# Формат: сценарий;алерт;бюджет_с;накопление_с;сигнал  (сценарий = действие chaos-test.sh)
# =============================================================================
# 145 с без окна (S15 + D30 + G30 + for 1m + group_wait 10s)
app-down;DemoAppDown;180;0;(sum(up{job="demo-app"}) or vector(0)) == 0
# 285 с без окна (+ слой записи 60) + накопление 5m-окна до 5% при 50% ошибок ≈ 30 с
errors;DemoAppHigh5xxRate;360;30;sum(rate(http_requests_total{job="demo-app", status=~"5.."}[1m])) > 0
# 465 с без окна (for 5m) + накопление p95 по 5m-окну при +800 мс ≈ 15 с
latency;DemoAppHighLatencyP95;540;15;histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{job="demo-app"}[1m]))) > 0.5
# 465 с без окна + накопление rate[5m] до 85% при 100% CPU ≈ 255 с
cpu;HostHighCpuUsage;780;255;max(1 - avg by (instance) (irate(node_cpu_seconds_total{job="node", mode="idle"}[1m]))) > 0.5
# 465 с без окна; окна нет — порог пересекается сразу после fallocate
disk;HostDiskSpaceLow;510;0;min(node_filesystem_avail_bytes{job="node", fstype!~"tmpfs|overlay|squashfs"} / node_filesystem_size_bytes{job="node", fstype!~"tmpfs|overlay|squashfs"}) < 0.15
# 295 с без окна + 1h-окно доходит до 14.4 × 0.5% при 50% ошибок ≈ 518 с
slo;SLOErrorBudgetBurnPage;900;518;sum(rate(http_requests_total{job="demo-app", route=~"/api/items.*", status=~"5.."}[1m])) > 0
# 165 с без окна (такт vmalert-logs 2m) + окно группы 120 с
ssh;SSHBruteForceDetected;300;120;logsql:{job="systemd-journal", unit="ssh.service"} "Invalid user"
# 165 с без окна: 30 запросов уходят за секунду — порог 20 набирается сразу
basic-auth;EdgeBasicAuthBruteForce;240;0;logsql:{service="nginx"} status:=401 -http_user_agent:"Blackbox-Exporter"*
# 165 с без окна
cardinality;ScrapeTargetSeriesLimitExceeded;240;0;max(scrape_series_limit_samples_dropped{job="demo-app"}) > 0
# 65 с без окна: чистая задержка конвейера алертинга (триггер пишется прямо в TSDB)
alert-e2e;ChaosE2ETest;120;0;max(obs_chaos_e2e_trigger) > 0
```

</details>

<details>
<summary><code>tests/vmalert/app.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/app.test.yml — unit-тесты правил demo-app (vmalert-tool unittest).
# Запуск: make test  (scripts/lint.sh rules-test; vmalert-tool в контейнере).
#
# * Пути rule_files — относительно каталога этого файла.
# * vmalert-tool поднимает временную VictoriaMetrics, записывает input_series
#   с шагом interval и вычисляет ВСЕ группы раз в evaluation_interval.
# * Аннотации сравниваются ТОЧНО: правка текста алерта = правка ожиданий здесь.
#   $externalURL = https://grafana.lab.test (флаг -external.url в lint.sh),
#   метка alertgroup отключена (-disableAlertgroupLabel).
# * Нотация values: "1x5" = 6 точек со значением 1; "0+6x30" = 0, 6, 12 ... (31 точка).
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/recording.yml
  - ../../configs/vmalert/rules/alerts-app.yml

evaluation_interval: 1m

tests:
  # Реплика отвечала 6 минут, затем up=0: DemoAppDown (for: 1m) горит к 12-й минуте.
  - name: demo-app down -> DemoAppDown critical
    interval: 1m
    input_series:
      - series: 'up{job="demo-app", instance="172.30.30.5:8000", service="demo-app"}'
        values: "1x5 0x15"
    alert_rule_test:
      - eval_time: 4m
        groupname: obs-demo-app
        alertname: DemoAppDown
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-demo-app
        alertname: DemoAppDown
        exp_alerts:
          - exp_labels:
              severity: critical
              service: demo-app
            exp_annotations:
              summary: 'demo-app недоступно (нет ни одной живой реплики)'
              description: 'Ни одна цель job=demo-app не отвечает на /metrics больше минуты.'
              runbook: 'docker compose ps demo-app; docker compose logs --tail=100 demo-app; make up'
              runbook_url: 'https://grafana.lab.test/runbooks/DemoAppDown.md'
              dashboard_uid: 'obs-demo-red'

  # 54 успешных + 6 ошибок 5xx в минуту = ровно 10% 5xx:
  # горит warning (> 5%), но не critical (> 20%).
  - name: 10% ответов 5xx -> DemoAppHigh5xxRate warning
    interval: 1m
    input_series:
      - series: 'up{job="demo-app", instance="172.30.30.5:8000", service="demo-app"}'
        values: "1x30"
      - series: 'http_requests_total{job="demo-app", route="/api/items", method="GET", status="200"}'
        values: "0+54x30"
      - series: 'http_requests_total{job="demo-app", route="/api/items", method="GET", status="500"}'
        values: "0+6x30"
    metricsql_expr_test:
      - expr: job:http_requests_5xx:ratio_rate5m
        eval_time: 15m
        exp_samples:
          - labels: 'job:http_requests_5xx:ratio_rate5m{job="demo-app"}'
            value: 0.1
      - expr: job:http_requests:rate5m
        eval_time: 15m
        exp_samples:
          - labels: 'job:http_requests:rate5m{job="demo-app"}'
            value: 1
    alert_rule_test:
      - eval_time: 15m
        groupname: obs-demo-app
        alertname: DemoAppHigh5xxRate
        exp_alerts:
          - exp_labels:
              job: demo-app
              severity: warning
              service: demo-app
            exp_annotations:
              summary: 'demo-app: доля 5xx 10%'
              description: 'Больше 5% ответов — ошибки сервера (5m окно).'
              runbook: 'Логи ошибок: Grafana -> Logs Explorer, запрос {service="demo-app"} level:=error; make chaos-status'
              runbook_url: 'https://grafana.lab.test/runbooks/DemoAppHigh5xxRate.md'
              dashboard_uid: 'obs-demo-red'
      - eval_time: 15m
        groupname: obs-demo-app
        alertname: DemoAppDown
        exp_alerts: []

  # app_db_up=0 дольше for: 1m; max() снимает метки ряда — у алерта только метки правила.
  - name: БД недоступна приложению -> DemoAppDbUnhealthy critical
    interval: 1m
    input_series:
      - series: 'app_db_up{job="demo-app", instance="172.30.30.5:8000"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-demo-app
        alertname: DemoAppDbUnhealthy
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-demo-app
        alertname: DemoAppDbUnhealthy
        exp_alerts:
          - exp_labels:
              severity: critical
              service: demo-app
            exp_annotations:
              summary: 'demo-app не может подключиться к PostgreSQL'
              description: 'Фоновая проверка SELECT 1 не проходит больше минуты.'
              runbook: 'docker compose ps postgres; логи: {service="demo-app"} "database error"'
              runbook_url: 'https://grafana.lab.test/runbooks/DemoAppDbUnhealthy.md'
              dashboard_uid: 'obs-demo-red'

  # p95 = 0.8 с: выше 0.5 (warning, for 5m), ниже 1.5 (critical). В 3m — ещё pending.
  - name: p95 800 мс -> DemoAppHighLatencyP95 warning, critical молчит
    interval: 1m
    input_series:
      - series: 'job:http_request_duration_seconds:p95_5m{job="demo-app"}'
        values: "0.8x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-demo-app
        alertname: DemoAppHighLatencyP95
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-demo-app
        alertname: DemoAppHighLatencyP95
        exp_alerts:
          - exp_labels:
              job: demo-app
              severity: warning
              service: demo-app
            exp_annotations:
              summary: 'demo-app: p95 latency 800ms'
              description: '95-й перцентиль задержки выше 500 мс.'
              runbook: 'Дашборд Demo App RED: latency by route; проверьте /api/slow и CPU'
              runbook_url: 'https://grafana.lab.test/runbooks/DemoAppHighLatencyP95.md'
              dashboard_uid: 'obs-demo-red'

  # Генератор трафика остановлен: rate5m = 0 дольше for: 10m.
  - name: нет трафика 10 минут -> DemoAppNoTraffic info
    interval: 1m
    input_series:
      - series: 'job:http_requests:rate5m{job="demo-app"}'
        values: "0x15"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-demo-app
        alertname: DemoAppNoTraffic
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-demo-app
        alertname: DemoAppNoTraffic
        exp_alerts:
          - exp_labels:
              job: demo-app
              severity: info
              service: demo-app
            exp_annotations:
              summary: 'demo-app не получает трафик 10 минут'
              description: 'Вероятно, остановлен traffic-gen.'
              runbook: 'docker compose ps traffic-gen; docker compose up -d traffic-gen'
              runbook_url: 'https://grafana.lab.test/runbooks/DemoAppNoTraffic.md'
              dashboard_uid: 'obs-demo-red'
```

</details>

<details>
<summary><code>tests/vmalert/blackbox.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/blackbox.test.yml — unit-тесты правил (vmalert-tool unittest, make test).
# Ряды recording rules подаются напрямую: recording.yml здесь не подключён.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/alerts-blackbox.yml

evaluation_interval: 1m

tests:

  # probe_success=0 дольше for: 2m.
  - name: эндпоинт за nginx недоступен -> EndpointDown critical
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-http", instance="https://grafana.lab.local/login", service="grafana"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-blackbox
        alertname: EndpointDown
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-blackbox
        alertname: EndpointDown
        exp_alerts:
          - exp_labels:
              job: blackbox-http
              instance: https://grafana.lab.local/login
              service: grafana
              severity: critical
            exp_annotations:
              summary: 'Эндпоинт недоступен: https://grafana.lab.local/login'
              description: 'HTTPS-проба через nginx не проходит 2 минуты (статус, TLS или таймаут).'
              runbook: 'make verify; docker compose logs --tail=100 nginx grafana'
              runbook_url: 'https://grafana.lab.test/runbooks/EndpointDown.md'
              dashboard_uid: 'obs-lab-overview'

  # Метки instance и service — в summary.
  - name: TCP-порт закрыт -> TcpPortUnreachable warning
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-tcp", instance="postgres:5432", service="postgres"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 1m
        groupname: obs-blackbox
        alertname: TcpPortUnreachable
        exp_alerts: []
      - eval_time: 4m
        groupname: obs-blackbox
        alertname: TcpPortUnreachable
        exp_alerts:
          - exp_labels:
              job: blackbox-tcp
              instance: postgres:5432
              service: postgres
              severity: warning
            exp_annotations:
              summary: 'TCP-порт недоступен: postgres:5432 (postgres)'
              description: 'Не удаётся установить TCP-соединение.'
              runbook: 'sudo ufw status; docker compose ps postgres'
              runbook_url: 'https://grafana.lab.test/runbooks/TcpPortUnreachable.md'
              dashboard_uid: 'obs-lab-overview'

  # 20 дней: меньше 30 (warning), больше 7 (critical); for: 10m.
  - name: сертификат истекает через 20 дней -> TlsCertExpiringSoon warning, critical молчит
    interval: 1m
    input_series:
      - series: 'instance:probe_ssl_cert_expiry:days{instance="https://grafana.lab.local", scope="internal"}'
        values: "20x15"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-blackbox
        alertname: TlsCertExpiringSoon
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-blackbox
        alertname: TlsCertExpiringSoon
        exp_alerts:
          - exp_labels:
              instance: https://grafana.lab.local
              scope: internal
              severity: warning
            exp_annotations:
              summary: 'Сертификат https://grafana.lab.local истекает через 20 дн.'
              description: 'Перевыпуск: make apply (Terraform перевыпустит сертификат за cert_early_renewal_days).'
              runbook: 'make apply && make up; openssl s_client -connect grafana.<домен>:443 </dev/null | openssl x509 -noout -dates'
              runbook_url: 'https://grafana.lab.test/runbooks/TlsCertExpiringSoon.md'
              dashboard_uid: 'obs-lab-overview'

  # scope="internal"; внешние цели — отдельный info-алерт InternetEgressDown.
  - name: нет ICMP-ответа от внутренней цели -> IcmpUnreachable warning
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-icmp", instance="172.17.0.1", scope="internal", service="docker-gateway"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 1m
        groupname: obs-blackbox
        alertname: IcmpUnreachable
        exp_alerts: []
      - eval_time: 4m
        groupname: obs-blackbox
        alertname: IcmpUnreachable
        exp_alerts:
          - exp_labels:
              job: blackbox-icmp
              instance: '172.17.0.1'
              scope: internal
              service: docker-gateway
              severity: warning
            exp_annotations:
              summary: 'ICMP: нет ответа от 172.17.0.1'
              description: 'Внутренняя ICMP-проба не проходит.'
              runbook: 'ping -c3 172.17.0.1 (на VM); sudo ufw status'
              runbook_url: 'https://grafana.lab.test/runbooks/IcmpUnreachable.md'
              dashboard_uid: 'obs-lab-overview'

  # for: 5m.
  - name: встроенный DNS Docker не отвечает -> DnsProbeFailed warning
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-dns", instance="127.0.0.11:53", scope="internal", service="docker-dns"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-blackbox
        alertname: DnsProbeFailed
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-blackbox
        alertname: DnsProbeFailed
        exp_alerts:
          - exp_labels:
              job: blackbox-dns
              instance: '127.0.0.11:53'
              scope: internal
              service: docker-dns
              severity: warning
            exp_annotations:
              summary: 'Встроенный DNS Docker не отвечает (127.0.0.11:53)'
              description: 'Сервисы не смогут находить друг друга по именам.'
              runbook: 'docker compose exec blackbox-exporter nslookup victoriametrics 127.0.0.11; sudo systemctl restart docker'
              runbook_url: 'https://grafana.lab.test/runbooks/DnsProbeFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # for: 10m: внешняя сеть моргает — не повод будить.
  - name: Telegram Bot API недоступен -> ExternalEndpointUnreachable warning
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-http-external", instance="https://api.telegram.org", scope="external", service="telegram-api"}'
        values: "0x15"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-blackbox
        alertname: ExternalEndpointUnreachable
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-blackbox
        alertname: ExternalEndpointUnreachable
        exp_alerts:
          - exp_labels:
              job: blackbox-http-external
              instance: https://api.telegram.org
              scope: external
              service: telegram-api
              severity: warning
            exp_annotations:
              summary: 'Telegram Bot API недоступен из VM (https://api.telegram.org)'
              description: 'Нет исходящего доступа через NAT/DNS — уведомления в Telegram не доставляются.'
              runbook: 'docker compose exec alertmanager wget -qO- https://api.telegram.org; см. README Troubleshooting #9; офлайн-режим: alerting_mode=offline'
              runbook_url: 'https://grafana.lab.test/runbooks/ExternalEndpointUnreachable.md'
              dashboard_uid: 'obs-lab-overview'

  # scope="external": выход в интернет; for: 10m — моргание сети не повод.
  - name: нет ICMP до внешней цели -> InternetEgressDown info
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-icmp", instance="1.1.1.1", scope="external", service="internet"}'
        values: "0x15"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-blackbox
        alertname: InternetEgressDown
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-blackbox
        alertname: InternetEgressDown
        exp_alerts:
          - exp_labels:
              job: blackbox-icmp
              instance: '1.1.1.1'
              scope: external
              service: internet
              severity: info
            exp_annotations:
              summary: 'Нет выхода в интернет из VM (ICMP до 1.1.1.1)'
              description: 'Ожидаемо в полностью офлайн-режиме.'
              runbook: 'ip route; проверьте NAT-адаптер VM'
              runbook_url: 'https://grafana.lab.test/runbooks/InternetEgressDown.md'
              dashboard_uid: 'obs-lab-overview'

  # for: 10m.
  - name: внешний DNS не резолвит -> ExternalDnsProbeFailed info
    interval: 1m
    input_series:
      - series: 'probe_success{job="blackbox-dns", instance="1.1.1.1:53", scope="external", service="external-dns"}'
        values: "0x15"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-blackbox
        alertname: ExternalDnsProbeFailed
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-blackbox
        alertname: ExternalDnsProbeFailed
        exp_alerts:
          - exp_labels:
              job: blackbox-dns
              instance: '1.1.1.1:53'
              scope: external
              service: external-dns
              severity: info
            exp_annotations:
              summary: 'Внешний DNS (1.1.1.1:53) не резолвит api.telegram.org'
              description: 'Без DNS не работает доставка в Telegram.'
              runbook: 'resolvectl status; cat /etc/resolv.conf'
              runbook_url: 'https://grafana.lab.test/runbooks/ExternalDnsProbeFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # avg_over_time за 5m = 2.5 > 1; for: 10m.
  - name: проба отвечает 2.5 с -> ProbeSlow info
    interval: 1m
    input_series:
      - series: 'probe_duration_seconds{job="blackbox-http", instance="https://grafana.lab.local/api/health", service="grafana"}'
        values: "2.5x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-blackbox
        alertname: ProbeSlow
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-blackbox
        alertname: ProbeSlow
        exp_alerts:
          - exp_labels:
              job: blackbox-http
              instance: https://grafana.lab.local/api/health
              service: grafana
              severity: info
            exp_annotations:
              summary: 'Медленная проба https://grafana.lab.local/api/health: 2.5s'
              description: 'Средняя длительность HTTPS-пробы выше 1 секунды.'
              runbook: 'Проверьте задержки nginx/upstream в логах: {service="nginx"}'
              runbook_url: 'https://grafana.lab.test/runbooks/ProbeSlow.md'
              dashboard_uid: 'obs-lab-overview'
```

</details>

<details>
<summary><code>tests/vmalert/containers.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/containers.test.yml — unit-тесты правил (vmalert-tool unittest, make test).
# Ряды recording rules подаются напрямую: recording.yml здесь не подключён.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/alerts-containers.yml

evaluation_interval: 1m

tests:

  # 95 % от mem_limit дольше for: 5m; метка service — в summary.
  - name: контейнер у лимита памяти -> ContainerMemoryNearLimit warning
    interval: 1m
    input_series:
      - series: 'service:container_memory_limit:ratio{service="grafana"}'
        values: "0.95x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-containers
        alertname: ContainerMemoryNearLimit
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-containers
        alertname: ContainerMemoryNearLimit
        exp_alerts:
          - exp_labels:
              service: grafana
              severity: warning
            exp_annotations:
              summary: 'grafana: память 95% от mem_limit'
              description: 'Контейнер близок к OOM-kill по лимиту cgroup.'
              runbook: 'docker stats --no-stream; увеличьте mem_limit сервиса grafana в docker-compose.yml'
              runbook_url: 'https://grafana.lab.test/runbooks/ContainerMemoryNearLimit.md'
              dashboard_uid: 'obs-lab-overview'

  # container_oom_events_total вырос на 1; метки service и name — в аннотациях.
  - name: OOM в контейнере -> ContainerOomKilled warning
    interval: 1m
    input_series:
      - series: 'container_oom_events_total{job="cadvisor", instance="cadvisor:8080", service="postgres", name="obs-postgres-1"}'
        values: "0x3 1x6"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-containers
        alertname: ContainerOomKilled
        exp_alerts: []
      - eval_time: 5m
        groupname: obs-containers
        alertname: ContainerOomKilled
        exp_alerts:
          - exp_labels:
              job: cadvisor
              instance: cadvisor:8080
              service: postgres
              name: obs-postgres-1
              severity: warning
            exp_annotations:
              summary: 'postgres: OOM-события в контейнере'
              description: 'Процесс внутри контейнера obs-postgres-1 убит по лимиту памяти.'
              runbook: 'docker inspect obs-postgres-1 --format ''{{.State.OOMKilled}}''; поднимите mem_limit'
              runbook_url: 'https://grafana.lab.test/runbooks/ContainerOomKilled.md'
              dashboard_uid: 'obs-lab-overview'

  # Ряд начинается задолго до окна [15m]: changes() считает от сэмпла перед окном,
  # без неоднозначности первого значения. В 20m изменений нет, в 24m — три.
  - name: три перезапуска за 15 минут -> ContainerRestartLoop warning
    interval: 1m
    input_series:
      - series: 'container_start_time_seconds{job="cadvisor", instance="cadvisor:8080", service="demo-app", name="obs-demo-app-1"}'
        values: "100x20 200 300 400 400 400"
    alert_rule_test:
      - eval_time: 20m
        groupname: obs-containers
        alertname: ContainerRestartLoop
        exp_alerts: []
      - eval_time: 24m
        groupname: obs-containers
        alertname: ContainerRestartLoop
        exp_alerts:
          - exp_labels:
              job: cadvisor
              instance: cadvisor:8080
              service: demo-app
              name: obs-demo-app-1
              severity: warning
            exp_annotations:
              summary: 'demo-app: контейнер перезапускался 3 раз за 15 минут'
              description: 'Похоже на crash loop.'
              runbook: 'docker compose logs --tail=200 demo-app; docker compose ps'
              runbook_url: 'https://grafana.lab.test/runbooks/ContainerRestartLoop.md'
              dashboard_uid: 'obs-lab-overview'

  # throttled +60/мин, periods +100/мин: доля 0.6 > 0.5; for: 15m.
  - name: 60% CFS-периодов с троттлингом -> ContainerCpuThrottlingHigh warning
    interval: 1m
    input_series:
      - series: 'container_cpu_cfs_throttled_periods_total{job="cadvisor", service="demo-app", name="obs-demo-app-1"}'
        values: "0+60x30"
      - series: 'container_cpu_cfs_periods_total{job="cadvisor", service="demo-app", name="obs-demo-app-1"}'
        values: "0+100x30"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-containers
        alertname: ContainerCpuThrottlingHigh
        exp_alerts: []
      - eval_time: 20m
        groupname: obs-containers
        alertname: ContainerCpuThrottlingHigh
        exp_alerts:
          - exp_labels:
              service: demo-app
              severity: warning
            exp_annotations:
              summary: 'demo-app: CPU-троттлинг 60% периодов'
              description: 'Лимит cpus слишком мал для текущей нагрузки.'
              runbook: 'Увеличьте cpus сервиса demo-app или снизьте нагрузку (TRAFFIC_RPS)'
              runbook_url: 'https://grafana.lab.test/runbooks/ContainerCpuThrottlingHigh.md'
              dashboard_uid: 'obs-lab-overview'
```

</details>

<details>
<summary><code>tests/vmalert/host.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/host.test.yml — unit-тесты правил хоста и бэкапов.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/recording.yml
  - ../../configs/vmalert/rules/alerts-host.yml

evaluation_interval: 1m

tests:
  # Свободно 10 из 100 байт = 10%: warning (< 15%) горит, critical (< 5%) — нет.
  # Только записываемая ФС: node_filesystem_readonly == 0.
  - name: свободно 10% на / -> HostDiskSpaceLow warning
    interval: 1m
    input_series:
      - series: 'node_filesystem_avail_bytes{job="node", instance="obs-vm", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "10x20"
      - series: 'node_filesystem_size_bytes{job="node", instance="obs-vm", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "100x20"
      - series: 'node_filesystem_readonly{job="node", instance="obs-vm", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "0x20"
    metricsql_expr_test:
      - expr: instance:node_filesystem_avail:ratio
        eval_time: 15m
        exp_samples:
          - labels: 'instance:node_filesystem_avail:ratio{job="node", instance="obs-vm", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
            value: 0.1
    alert_rule_test:
      - eval_time: 15m
        groupname: obs-host
        alertname: HostDiskSpaceLow
        exp_alerts:
          - exp_labels:
              job: node
              instance: obs-vm
              device: /dev/sda1
              fstype: ext4
              mountpoint: /
              severity: warning
            exp_annotations:
              summary: 'Мало места на /: свободно 10%'
              description: 'Свободно меньше 15% на /dev/sda1 (/).'
              runbook: 'df -h; sudo du -xh --max-depth=1 /var/lib/docker | sort -h; docker system df'
              runbook_url: 'https://grafana.lab.test/runbooks/HostDiskSpaceLow.md'
              dashboard_uid: 'obs-lab-overview'

  # Тот же раздел, но смонтирован только для чтения: алерт не нужен.
  - name: read-only ФС не алертит
    interval: 1m
    input_series:
      - series: 'node_filesystem_avail_bytes{job="node", instance="obs-vm", device="/dev/sr0", fstype="iso9660", mountpoint="/media/cdrom"}'
        values: "0x20"
      - series: 'node_filesystem_size_bytes{job="node", instance="obs-vm", device="/dev/sr0", fstype="iso9660", mountpoint="/media/cdrom"}'
        values: "100x20"
      - series: 'node_filesystem_readonly{job="node", instance="obs-vm", device="/dev/sr0", fstype="iso9660", mountpoint="/media/cdrom"}'
        values: "1x20"
    alert_rule_test:
      - eval_time: 15m
        groupname: obs-host
        alertname: HostDiskSpaceLow
        exp_alerts: []

  # scripts/backup-verify.sh записал статус 0 -> BackupVerifyFailed (for: 1m).
  - name: проверка бэкапа не прошла -> BackupVerifyFailed
    interval: 1m
    input_series:
      - series: 'obs_backup_verify_last_status{job="node", instance="obs-vm"}'
        values: "1x2 0x10"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-backup
        alertname: BackupVerifyFailed
        exp_alerts: []
      - eval_time: 8m
        groupname: obs-backup
        alertname: BackupVerifyFailed
        exp_alerts:
          - exp_labels:
              job: node
              instance: obs-vm
              severity: warning
            exp_annotations:
              summary: 'Проверка бэкапа восстановлением не прошла'
              description: 'scripts/backup-verify.sh записал obs_backup_verify_last_status=0: бэкап есть, но восстановить его не получится.'
              runbook: 'make backup-verify; journalctl -u obs-backup.service -n 200'
              runbook_url: 'https://grafana.lab.test/runbooks/BackupVerifyFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # up=0 с 2-й минуты, for: 2m: pending в 3m, firing с 4m.
  - name: node_exporter не отвечает -> HostExporterDown critical
    interval: 1m
    input_series:
      - series: 'up{job="node", instance="host.docker.internal:9100"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-host
        alertname: HostExporterDown
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-host
        alertname: HostExporterDown
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: critical
            exp_annotations:
              summary: 'node_exporter недоступен (host.docker.internal:9100)'
              description: 'vmagent не может собрать метрики хоста 2 минуты. Метрики VM не обновляются.'
              runbook: 'docker compose ps node-exporter; sudo ufw status | grep 9100; curl -s http://172.17.0.1:9100/metrics | head'
              runbook_url: 'https://grafana.lab.test/runbooks/HostExporterDown.md'
              dashboard_uid: 'obs-lab-overview'

  # Ряд recording rule подаётся напрямую (сырых node_cpu_seconds_total в тесте нет).
  - name: CPU 95 % -> HostHighCpuUsage warning
    interval: 1m
    input_series:
      - series: 'instance:node_cpu_utilisation:ratio{instance="host.docker.internal:9100"}'
        values: "0.95x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-host
        alertname: HostHighCpuUsage
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-host
        alertname: HostHighCpuUsage
        exp_alerts:
          - exp_labels:
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Высокая загрузка CPU: 95%'
              description: 'Загрузка CPU host.docker.internal:9100 выше 85% более 5 минут.'
              runbook: 'top -o %CPU; docker stats --no-stream; проверьте chaos-test cpu'
              runbook_url: 'https://grafana.lab.test/runbooks/HostHighCpuUsage.md'
              dashboard_uid: 'obs-lab-overview'

  # Два правила с одним именем: сработать должно только warning.
  - name: память 95 % -> HostMemoryHigh warning, critical (97 %) молчит
    interval: 1m
    input_series:
      - series: 'instance:node_memory_utilisation:ratio{instance="host.docker.internal:9100"}'
        values: "0.95x10"
    alert_rule_test:
      - eval_time: 7m
        groupname: obs-host
        alertname: HostMemoryHigh
        exp_alerts:
          - exp_labels:
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Память VM занята на 95%'
              description: 'Доступной памяти меньше 10% более 5 минут.'
              runbook: 'free -h; docker stats --no-stream'
              runbook_url: 'https://grafana.lab.test/runbooks/HostMemoryHigh.md'
              dashboard_uid: 'obs-lab-overview'

  # Счётчик node_vmstat_oom_kill вырос на 1: increase за 10m > 0, for: 0m.
  - name: OOM kill в ядре -> HostOomKillDetected warning
    interval: 1m
    input_series:
      - series: 'node_vmstat_oom_kill{job="node", instance="host.docker.internal:9100"}'
        values: "0x3 1x6"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-host
        alertname: HostOomKillDetected
        exp_alerts: []
      - eval_time: 5m
        groupname: obs-host
        alertname: HostOomKillDetected
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Обнаружен OOM kill на host.docker.internal:9100'
              description: 'Ядро завершило процесс(ы) из-за нехватки памяти за последние 10 минут.'
              runbook: 'dmesg -T | grep -i ''killed process''; docker ps -a --filter status=exited'
              runbook_url: 'https://grafana.lab.test/runbooks/HostOomKillDetected.md'
              dashboard_uid: 'obs-lab-overview'

  # Метка name из node_exporter попадает в summary.
  - name: systemd unit failed -> HostSystemdUnitFailed warning
    interval: 1m
    input_series:
      - series: 'node_systemd_unit_state{job="node", instance="host.docker.internal:9100", name="obs-backup.service", state="failed"}'
        values: "1x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-host
        alertname: HostSystemdUnitFailed
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-host
        alertname: HostSystemdUnitFailed
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              name: obs-backup.service
              state: failed
              severity: warning
            exp_annotations:
              summary: 'systemd unit obs-backup.service в состоянии failed'
              description: 'Юнит obs-backup.service завершился с ошибкой.'
              runbook: 'systemctl status obs-backup.service; journalctl -u obs-backup.service -n 100'
              runbook_url: 'https://grafana.lab.test/runbooks/HostSystemdUnitFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # backup.sh записал obs_backup_last_status=0 (textfile).
  - name: бэкап завершился с ошибкой -> BackupFailed warning
    interval: 1m
    input_series:
      - series: 'obs_backup_last_status{job="node", instance="host.docker.internal:9100"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-backup
        alertname: BackupFailed
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-backup
        alertname: BackupFailed
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Последний бэкап стенда завершился с ошибкой'
              description: 'scripts/backup.sh записал obs_backup_last_status=0.'
              runbook: 'journalctl -u obs-backup.service -n 200; make backup'
              runbook_url: 'https://grafana.lab.test/runbooks/BackupFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # Свободно 5 % inodes при свободном месте; ФС не read-only (иначе and отсечёт).
  - name: кончаются inodes на / -> HostInodesLow warning
    interval: 1m
    input_series:
      - series: 'node_filesystem_files_free{job="node", instance="host.docker.internal:9100", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "50000x10"
      - series: 'node_filesystem_files{job="node", instance="host.docker.internal:9100", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "1000000x10"
      - series: 'node_filesystem_readonly{job="node", instance="host.docker.internal:9100", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-host
        alertname: HostInodesLow
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-host
        alertname: HostInodesLow
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              device: /dev/sda1
              fstype: ext4
              mountpoint: /
              severity: warning
            exp_annotations:
              summary: 'Кончаются inodes на /: свободно 5%'
              description: 'Место на диске есть, но новые файлы скоро перестанут создаваться: inodes заняты мелкими файлами.'
              runbook: 'df -i; каталог с множеством мелких файлов — в runbook'
              runbook_url: 'https://grafana.lab.test/runbooks/HostInodesLow.md'
              dashboard_uid: 'obs-lab-overview'

  # node_filesystem_readonly{mountpoint="/"} = 1 дольше for: 1m.
  - name: корневая ФС стала read-only -> HostRootFilesystemReadOnly critical
    interval: 1m
    input_series:
      - series: 'node_filesystem_readonly{job="node", instance="host.docker.internal:9100", device="/dev/sda1", fstype="ext4", mountpoint="/"}'
        values: "0x2 1x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-host
        alertname: HostRootFilesystemReadOnly
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-host
        alertname: HostRootFilesystemReadOnly
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              device: /dev/sda1
              fstype: ext4
              mountpoint: /
              severity: critical
            exp_annotations:
              summary: 'Корневая ФС host.docker.internal:9100 стала read-only'
              description: 'Ядро перемонтировало / только для чтения (обычно после ошибок ввода-вывода): контейнеры и PostgreSQL не могут писать.'
              runbook: 'dmesg | grep -iE ''remount|I/O error|EXT4-fs error''; journalctl -k -p err -b'
              runbook_url: 'https://grafana.lab.test/runbooks/HostRootFilesystemReadOnly.md'
              dashboard_uid: 'obs-lab-overview'

  # node_load5 / число vCPU (по idle-рядам) = 5 > 2; for: 10m.
  - name: load5 = 10 на 2 vCPU -> HostHighLoad warning
    interval: 1m
    input_series:
      - series: 'node_load5{job="node", instance="host.docker.internal:9100"}'
        values: "10x20"
      - series: 'node_cpu_seconds_total{job="node", instance="host.docker.internal:9100", cpu="0", mode="idle"}'
        values: "0+30x20"
      - series: 'node_cpu_seconds_total{job="node", instance="host.docker.internal:9100", cpu="1", mode="idle"}'
        values: "0+30x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-host
        alertname: HostHighLoad
        exp_alerts: []
      - eval_time: 12m
        groupname: obs-host
        alertname: HostHighLoad
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Load average 5m в 5.0 раза выше числа vCPU'
              description: 'Длительная очередь на CPU/IO на host.docker.internal:9100.'
              runbook: 'uptime; vmstat 1 5; iostat -x 1 3'
              runbook_url: 'https://grafana.lab.test/runbooks/HostHighLoad.md'
              dashboard_uid: 'obs-lab-overview'

  # io_time +57 с за минуту: rate = 0.95 > 0.9; for: 15m.
  - name: диск занят IO 95% времени -> HostDiskIOSaturation warning
    interval: 1m
    input_series:
      - series: 'node_disk_io_time_seconds_total{job="node", instance="host.docker.internal:9100", device="sda"}'
        values: "0+57x30"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-host
        alertname: HostDiskIOSaturation
        exp_alerts: []
      - eval_time: 20m
        groupname: obs-host
        alertname: HostDiskIOSaturation
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              device: sda
              severity: warning
            exp_annotations:
              summary: 'Диск sda занят IO 95% времени'
              description: 'Длительное насыщение дискового ввода-вывода.'
              runbook: 'iostat -x 1 5; iotop -o'
              runbook_url: 'https://grafana.lab.test/runbooks/HostDiskIOSaturation.md'
              dashboard_uid: 'obs-lab-overview'

  # offset 0.1 > 0.05 и deriv = 0 (не сходится); for: 10m.
  - name: часы ушли на 100 мс и не возвращаются -> HostClockSkew warning
    interval: 1m
    input_series:
      - series: 'node_timex_offset_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "0.1x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-host
        alertname: HostClockSkew
        exp_alerts: []
      - eval_time: 14m
        groupname: obs-host
        alertname: HostClockSkew
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Рассинхрон времени VM: 100ms'
              description: 'Типично после паузы/снапшота VM. Метрики и TLS чувствительны к времени.'
              runbook: 'chronyc tracking; sudo chronyc makestep; проверьте синхронизацию времени гипервизора'
              runbook_url: 'https://grafana.lab.test/runbooks/HostClockSkew.md'
              dashboard_uid: 'obs-lab-overview'

  # sync_status = 0 всё окно 5m и maxerror = 16 с; for: 10m.
  - name: NTP не синхронизирует -> HostClockNotSynchronising warning
    interval: 1m
    input_series:
      - series: 'node_timex_sync_status{job="node", instance="host.docker.internal:9100"}'
        values: "0x20"
      - series: 'node_timex_maxerror_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "16x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-host
        alertname: HostClockNotSynchronising
        exp_alerts: []
      - eval_time: 14m
        groupname: obs-host
        alertname: HostClockNotSynchronising
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Часы VM не синхронизируются с NTP'
              description: 'chrony не может синхронизировать время (нет сети/NTP-серверов).'
              runbook: 'chronyc sources -v; systemctl status chrony; в офлайне задайте локальный NTP (NTP_SERVERS)'
              runbook_url: 'https://grafana.lab.test/runbooks/HostClockNotSynchronising.md'
              dashboard_uid: 'obs-lab-overview'

  # SwapFree 1 GiB из 4 GiB; for: 15m.
  - name: swap занят на 75% -> HostSwapHigh warning
    interval: 1m
    input_series:
      - series: 'node_memory_SwapFree_bytes{job="node", instance="host.docker.internal:9100"}'
        values: "1073741824x25"
      - series: 'node_memory_SwapTotal_bytes{job="node", instance="host.docker.internal:9100"}'
        values: "4294967296x25"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-host
        alertname: HostSwapHigh
        exp_alerts: []
      - eval_time: 20m
        groupname: obs-host
        alertname: HostSwapHigh
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Swap использован на 75%'
              description: 'Активный свопинг замедляет VictoriaMetrics/VictoriaLogs.'
              runbook: 'vmstat 1 5 (si/so); увеличьте RAM VM или снизьте mem_limit сервисов'
              runbook_url: 'https://grafana.lab.test/runbooks/HostSwapHigh.md'
              dashboard_uid: 'obs-lab-overview'

  # Бэкапы идут, а проверка восстановлением за ними не запускается: отметка её
  # последнего запуска отстаёт на 30 часов. Значения абсолютные, но сравниваются
  # между собой, а не с time(), — правило от эпохи теста не зависит.
  - name: проверка бэкапа не запускается -> BackupVerifyNotRunning warning
    interval: 1m
    input_series:
      - series: 'obs_backup_last_success_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1800000x20"
      - series: 'obs_backup_verify_last_run_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1692000x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-backup
        alertname: BackupVerifyNotRunning
        exp_alerts: []
      - eval_time: 15m
        groupname: obs-backup
        alertname: BackupVerifyNotRunning
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Проверка бэкапа не запускалась больше суток, хотя бэкапы идут'
              description: 'Отметка последнего запуска проверки отстаёт от последнего успешного бэкапа больше чем на 26 часов: ExecStartPost у obs-backup.service не отрабатывает, и свежие бэкапы никто не восстанавливал.'
              runbook: 'systemctl cat obs-backup.service | grep ExecStartPost; make backup-verify'
              runbook_url: 'https://grafana.lab.test/runbooks/BackupVerifyNotRunning.md'
              dashboard_uid: 'obs-lab-overview'

  # Негативный кейс: проверка отработала сразу после бэкапа (отставание 40 с) — молчит.
  - name: проверка бэкапа идёт следом за бэкапом -> BackupVerifyNotRunning молчит
    interval: 1m
    input_series:
      - series: 'obs_backup_last_success_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1800000x20"
      - series: 'obs_backup_verify_last_run_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1799960x20"
    alert_rule_test:
      - eval_time: 15m
        groupname: obs-backup
        alertname: BackupVerifyNotRunning
        exp_alerts: []
```

</details>

<details>
<summary><code>tests/vmalert/measurement.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/measurement.test.yml — наблюдаемость, которая измеряет себя:
# алерты по textfile-метрикам замеров времени обнаружения (scripts/lib/detection.sh)
# и покрытия правил тестами (scripts/alert-coverage.sh). README 2.9, ADR-0010.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/alerts-selfmon.yml

evaluation_interval: 1m

tests:
  # errors уложился в бюджет (250 из 360 с), latency — нет (610 из 540 с):
  # алерт только по latency; метка алерта в метриках — alert (alertname занята правилом).
  - name: уведомление дольше бюджета -> DetectionLatencyBudgetExceeded только для latency
    interval: 1m
    input_series:
      - series: 'obs_detection_latency_seconds{job="node", instance="host", scenario="errors", alert="DemoAppHigh5xxRate", stage="notified"}'
        values: "250x5"
      - series: 'obs_detection_budget_seconds{job="node", instance="host", scenario="errors", alert="DemoAppHigh5xxRate"}'
        values: "360x5"
      - series: 'obs_detection_latency_seconds{job="node", instance="host", scenario="latency", alert="DemoAppHighLatencyP95", stage="notified"}'
        values: "610x5"
      - series: 'obs_detection_budget_seconds{job="node", instance="host", scenario="latency", alert="DemoAppHighLatencyP95"}'
        values: "540x5"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-measurement
        alertname: DetectionLatencyBudgetExceeded
        exp_alerts:
          - exp_labels:
              scenario: latency
              alert: DemoAppHighLatencyP95
              severity: warning
              service: observability
            exp_annotations:
              summary: 'Сценарий latency: уведомление DemoAppHighLatencyP95 пришло через 10m 10s — дольше бюджета'
              description: 'Последний замер времени обнаружения вышел за бюджет tests/e2e/scenarios.txt. Этап с превышением и его ручка конфигурации — в выводе сценария и в make detection-report.'
              runbook: 'make detection-report; ./scripts/detection-model.sh --alert DemoAppHighLatencyP95'
              runbook_url: 'https://grafana.lab.test/runbooks/DetectionLatencyBudgetExceeded.md'
              dashboard_uid: 'obs-lab-overview'

  # cpu: алерт так и не сработал (detected=0) -> DetectionScenarioMissed; app-down сработал.
  # Перемерили cpu успешно (detected=1 с 6-й минуты) -> алерт гаснет.
  - name: сценарий не поднял алерт -> DetectionScenarioMissed, после успешного прогона гаснет
    interval: 1m
    input_series:
      - series: 'obs_detection_detected{job="node", instance="host", scenario="cpu", alert="HostHighCpuUsage"}'
        values: "0x5 1x5"
      - series: 'obs_detection_detected{job="node", instance="host", scenario="app-down", alert="DemoAppDown"}'
        values: "1x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-measurement
        alertname: DetectionScenarioMissed
        exp_alerts:
          - exp_labels:
              scenario: cpu
              alert: HostHighCpuUsage
              severity: warning
              service: observability
            exp_annotations:
              summary: 'Сценарий cpu: алерт HostHighCpuUsage не сработал'
              description: 'Chaos-сценарий внёс сбой, но ожидаемый алерт не дошёл до firing за время прогона: этот режим отказа стенд сейчас не видит.'
              runbook: 'make detection-report; повторите ./scripts/chaos-test.sh cpu; проверьте правило и цель scrape'
              runbook_url: 'https://grafana.lab.test/runbooks/DetectionScenarioMissed.md'
              dashboard_uid: 'obs-lab-overview'
      - eval_time: 8m
        groupname: obs-selfmon-measurement
        alertname: DetectionScenarioMissed
        exp_alerts: []

  # На стенд выкатили правила с покрытием 30 % при пороге 40 % -> info; при 45 % — тихо.
  - name: покрытие правил ниже порога -> AlertCoverageBelowThreshold info
    interval: 1m
    input_series:
      - series: 'obs_alert_coverage_ratio{job="node", instance="host", level="unit"}'
        values: "0.3x5 0.45x5"
      - series: 'obs_alert_coverage_min_ratio{job="node", instance="host", level="unit"}'
        values: "0.4x10"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-measurement
        alertname: AlertCoverageBelowThreshold
        exp_alerts:
          - exp_labels:
              severity: info
              service: observability
            exp_annotations:
              summary: 'Покрытие правил unit-тестами 30% — ниже порога'
              description: 'На стенд выкатили правила, покрытие которых тестами ниже порога tests/alert-coverage.min: такой MR не прошёл бы make lint.'
              runbook: './scripts/alert-coverage.sh; допишите tests/vmalert/*.test.yml'
              runbook_url: 'https://grafana.lab.test/runbooks/AlertCoverageBelowThreshold.md'
              dashboard_uid: 'obs-lab-overview'
      - eval_time: 8m
        groupname: obs-selfmon-measurement
        alertname: AlertCoverageBelowThreshold
        exp_alerts: []
```

</details>

<details>
<summary><code>tests/vmalert/postgres.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/postgres.test.yml — unit-тесты правил (vmalert-tool unittest, make test).
# Ряды recording rules подаются напрямую: recording.yml здесь не подключён.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/alerts-postgres.yml

evaluation_interval: 1m

tests:

  # pg_up=0 дольше for: 1m.
  - name: PostgreSQL недоступен экспортеру -> PostgresDown critical
    interval: 1m
    input_series:
      - series: 'pg_up{job="postgres", instance="postgres-exporter:9187"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-postgres
        alertname: PostgresDown
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-postgres
        alertname: PostgresDown
        exp_alerts:
          - exp_labels:
              job: postgres
              instance: postgres-exporter:9187
              severity: critical
            exp_annotations:
              summary: 'PostgreSQL недоступен для экспортера'
              description: 'pg_up=0: экспортер не может подключиться к БД demo.'
              runbook: 'docker compose ps postgres; docker compose logs --tail=100 postgres'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresDown.md'
              dashboard_uid: 'obs-demo-red'

  # up{job="postgres"}=0 дольше for: 2m; сам PostgreSQL может работать.
  - name: экспортер не отвечает -> PostgresExporterDown warning
    interval: 1m
    input_series:
      - series: 'up{job="postgres", instance="postgres-exporter:9187"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-postgres
        alertname: PostgresExporterDown
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-postgres
        alertname: PostgresExporterDown
        exp_alerts:
          - exp_labels:
              job: postgres
              instance: postgres-exporter:9187
              severity: warning
            exp_annotations:
              summary: 'postgres_exporter недоступен'
              description: 'Нет метрик PostgreSQL 2 минуты (сам PostgreSQL может работать).'
              runbook: 'docker compose logs --tail=100 postgres-exporter'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresExporterDown.md'
              dashboard_uid: 'obs-demo-red'

  # Доля от max_connections выше 0.8 дольше for: 5m.
  - name: 85 % подключений -> PostgresTooManyConnections warning
    interval: 1m
    input_series:
      - series: 'instance:pg_connections_used:ratio{job="postgres", instance="postgres-exporter:9187"}'
        values: "0.85x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-postgres
        alertname: PostgresTooManyConnections
        exp_alerts: []
      - eval_time: 7m
        groupname: obs-postgres
        alertname: PostgresTooManyConnections
        exp_alerts:
          - exp_labels:
              job: postgres
              instance: postgres-exporter:9187
              severity: warning
            exp_annotations:
              summary: 'Подключений к PostgreSQL 85% от max_connections'
              description: 'Риск отказа в новых подключениях.'
              runbook: 'make psql -> SELECT state, count(*) FROM pg_stat_activity GROUP BY 1;'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresTooManyConnections.md'
              dashboard_uid: 'obs-demo-red'

  # Счётчик deadlock-ов вырос на 2: increase за 10m = 2, for: 0m.
  - name: deadlock в БД demo -> PostgresDeadlocksDetected warning
    interval: 1m
    input_series:
      - series: 'pg_stat_database_deadlocks{job="postgres", instance="postgres-exporter:9187", datname="demo"}'
        values: "0x5 2x10"
    alert_rule_test:
      - eval_time: 4m
        groupname: obs-postgres
        alertname: PostgresDeadlocksDetected
        exp_alerts: []
      - eval_time: 8m
        groupname: obs-postgres
        alertname: PostgresDeadlocksDetected
        exp_alerts:
          - exp_labels:
              job: postgres
              instance: postgres-exporter:9187
              datname: demo
              severity: warning
            exp_annotations:
              summary: 'Взаимоблокировки в БД demo: 2 за 10 минут'
              description: 'PostgreSQL обнаружил deadlock-и.'
              runbook: 'docker compose logs postgres | grep -i deadlock'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresDeadlocksDetected.md'
              dashboard_uid: 'obs-demo-red'

  # Ряд recording rule подаётся напрямую (0.8 < 0.9); блоков 3000+600 в минуту = 60/с > 50; for: 15m.
  - name: cache hit 80% под нагрузкой -> PostgresLowCacheHitRatio warning
    interval: 1m
    input_series:
      - series: 'datname:pg_cache_hit:ratio_rate5m{datname="demo"}'
        values: "0.8x30"
      - series: 'pg_stat_database_blks_hit{job="postgres", instance="postgres-exporter:9187", datname="demo"}'
        values: "0+3000x30"
      - series: 'pg_stat_database_blks_read{job="postgres", instance="postgres-exporter:9187", datname="demo"}'
        values: "0+600x30"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-postgres
        alertname: PostgresLowCacheHitRatio
        exp_alerts: []
      - eval_time: 20m
        groupname: obs-postgres
        alertname: PostgresLowCacheHitRatio
        exp_alerts:
          - exp_labels:
              datname: demo
              severity: warning
            exp_annotations:
              summary: 'Cache hit ratio БД demo 80%'
              description: 'Много чтений с диска — мал shared_buffers или неэффективные запросы.'
              runbook: 'Проверьте shared_buffers и тяжёлые запросы (log_min_duration_statement=500ms)'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresLowCacheHitRatio.md'
              dashboard_uid: 'obs-demo-red'

  # pg_stat_activity_max_tx_duration = 600 > 300; for: 2m.
  - name: транзакция висит 10 минут -> PostgresLongRunningTransaction warning
    interval: 1m
    input_series:
      - series: 'pg_stat_activity_max_tx_duration{job="postgres", instance="postgres-exporter:9187", datname="demo", state="idle in transaction"}'
        values: "600x10"
    alert_rule_test:
      - eval_time: 1m
        groupname: obs-postgres
        alertname: PostgresLongRunningTransaction
        exp_alerts: []
      - eval_time: 4m
        groupname: obs-postgres
        alertname: PostgresLongRunningTransaction
        exp_alerts:
          - exp_labels:
              job: postgres
              instance: postgres-exporter:9187
              datname: demo
              state: 'idle in transaction'
              severity: warning
            exp_annotations:
              summary: 'Транзакция в БД demo длится 10m 0s'
              description: 'Долгие транзакции держат блокировки и мешают autovacuum.'
              runbook: 'make psql -> SELECT pid, now()-xact_start, query FROM pg_stat_activity ORDER BY 2 DESC NULLS LAST LIMIT 5;'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresLongRunningTransaction.md'
              dashboard_uid: 'obs-demo-red'

  # rollback +20/мин, commit +80/мин: доля 0.2 > 0.1; for: 10m.
  - name: 20% транзакций откатываются -> PostgresHighRollbackRatio warning
    interval: 1m
    input_series:
      - series: 'pg_stat_database_xact_rollback{job="postgres", instance="postgres-exporter:9187", datname="demo"}'
        values: "0+20x25"
      - series: 'pg_stat_database_xact_commit{job="postgres", instance="postgres-exporter:9187", datname="demo"}'
        values: "0+80x25"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-postgres
        alertname: PostgresHighRollbackRatio
        exp_alerts: []
      - eval_time: 15m
        groupname: obs-postgres
        alertname: PostgresHighRollbackRatio
        exp_alerts:
          - exp_labels:
              datname: demo
              severity: warning
            exp_annotations:
              summary: 'Доля откатов транзакций в БД demo 20%'
              description: 'Приложение часто откатывает транзакции (ошибки, конфликты).'
              runbook: 'Ищите ошибки БД в логах demo-app: {service="demo-app"} level:=error'
              runbook_url: 'https://grafana.lab.test/runbooks/PostgresHighRollbackRatio.md'
              dashboard_uid: 'obs-logs-explorer'
```

</details>

<details>
<summary><code>tests/vmalert/selfmon.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/selfmon.test.yml — self-monitoring и сквозной тест доставки.
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/alerts-selfmon.yml
  - ../../configs/vmalert/rules/alerts-chaos.yml

evaluation_interval: 1m

tests:
  # Независимый scraper VictoriaMetrics перестал видеть vmagent: VMAgentDown (for: 2m).
  - name: vmagent недоступен -> VMAgentDown critical
    interval: 1m
    input_series:
      - series: 'up{job="vmagent-watchdog", instance="vmagent:8429", service="vmagent"}'
        values: "1x3 0x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-targets
        alertname: VMAgentDown
        exp_alerts: []
      - eval_time: 10m
        groupname: obs-selfmon-targets
        alertname: VMAgentDown
        exp_alerts:
          - exp_labels:
              job: vmagent-watchdog
              instance: vmagent:8429
              service: vmagent
              severity: critical
            exp_annotations:
              summary: 'vmagent недоступен — сбор метрик остановлен'
              description: 'Независимый scraper VictoriaMetrics не может достучаться до vmagent:8429.'
              runbook: 'docker compose ps vmagent; docker compose logs --tail=100 vmagent'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAgentDown.md'
              dashboard_uid: 'obs-lab-overview'

  # Heartbeat горит всегда, без данных и без for.
  - name: Watchdog всегда firing
    interval: 1m
    input_series:
      - series: 'up{job="vmagent-watchdog", instance="vmagent:8429", service="vmagent"}'
        values: "1x5"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-watchdog
        alertname: Watchdog
        exp_alerts:
          - exp_labels:
              severity: none
            exp_annotations:
              summary: 'Heartbeat цепочки алертинга (должен гореть всегда)'
              description: 'Если этот алерт пропал из Alertmanager — vmalert или VictoriaMetrics не работают.'
              runbook_url: 'https://grafana.lab.test/runbooks/Watchdog.md'

  # Триггер chaos-test.sh alert-e2e: 1 -> алерт; 0 -> resolved (last_over_time за 1m).
  - name: ChaosE2ETest firing и resolved
    interval: 1m
    input_series:
      - series: 'obs_chaos_e2e_trigger{test_id="e2e-1700000000"}'
        values: "1x4 0x6"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-chaos-e2e
        alertname: ChaosE2ETest
        exp_alerts:
          - exp_labels:
              test_id: e2e-1700000000
              severity: warning
              chaos: "true"
            exp_annotations:
              summary: 'Сквозной тест доставки алертов (test_id=e2e-1700000000)'
              description: 'Сгенерирован scripts/chaos-test.sh alert-e2e. Ожидается FIRING, затем RESOLVED.'
              runbook: 'Ничего делать не нужно — это тест.'
              runbook_url: 'https://grafana.lab.test/runbooks/ChaosE2ETest.md'
              dashboard_uid: 'obs-lab-overview'
      - eval_time: 9m
        groupname: obs-chaos-e2e
        alertname: ChaosE2ETest
        exp_alerts: []

  # Взрыв кардинальности у demo-app (make chaos-cardinality): vmagent отбрасывает
  # 3400 сэмплов за scrape -> ScrapeTargetSeriesLimitExceeded (for: 1m).
  # Близость к лимиту (100% > 80% дольше 15 минут) при этом НЕ дублируется:
  # ScrapeTargetSeriesNearLimit подавлен через unless.
  - name: превышен series_limit -> ScrapeTargetSeriesLimitExceeded warning
    interval: 1m
    input_series:
      - series: 'scrape_series_limit_samples_dropped{job="demo-app", instance="172.30.30.5:8000", service="demo-app"}'
        values: "0x3 3400x25"
      - series: 'scrape_series_current{job="demo-app", instance="172.30.30.5:8000", service="demo-app"}'
        values: "400x3 2000x25"
      - series: 'scrape_series_limit{job="demo-app", instance="172.30.30.5:8000", service="demo-app"}'
        values: "2000x28"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-cardinality
        alertname: ScrapeTargetSeriesLimitExceeded
        exp_alerts: []
      - eval_time: 8m
        groupname: obs-selfmon-cardinality
        alertname: ScrapeTargetSeriesLimitExceeded
        exp_alerts:
          - exp_labels:
              job: demo-app
              instance: 172.30.30.5:8000
              service: demo-app
              severity: warning
            exp_annotations:
              summary: 'demo-app: target превысил лимит рядов, новые ряды отбрасываются'
              description: '172.30.30.5:8000 отдаёт больше уникальных рядов, чем разрешает series_limit; за scrape отброшено до 3400 сэмплов.'
              runbook: 'VMUI -> Cardinality explorer (https://vm.<домен>/vmui/#/cardinality) с фильтром по job; топ метрик target — в runbook'
              runbook_url: 'https://grafana.lab.test/runbooks/ScrapeTargetSeriesLimitExceeded.md'
              dashboard_uid: 'obs-lab-overview'
      - eval_time: 25m
        groupname: obs-selfmon-cardinality
        alertname: ScrapeTargetSeriesNearLimit
        exp_alerts: []

  # Часовой лимит vmagent: 85% занято 20 минут -> VMAgentSeriesLimitNearlyReached
  # (info, for: 15m); с 26-й минуты лимит исчерпан и растёт счётчик отброшенных
  # строк -> VMAgentSeriesLimitDropping (warning). Суточного счётчика нет — or vector(0).
  - name: лимит рядов vmagent -> NearlyReached info, затем Dropping warning
    interval: 1m
    input_series:
      - series: 'vmagent_hourly_series_limit_max_series{job="vmagent", instance="vmagent:8429", service="vmagent"}'
        values: "200000x41"
      - series: 'vmagent_hourly_series_limit_current_series{job="vmagent", instance="vmagent:8429", service="vmagent"}'
        values: "170000x20 200000x20"
      - series: 'vmagent_hourly_series_limit_rows_dropped_total{job="vmagent", instance="vmagent:8429", service="vmagent"}'
        values: "0x25 500+500x15"
    alert_rule_test:
      - eval_time: 18m
        groupname: obs-selfmon-cardinality
        alertname: VMAgentSeriesLimitNearlyReached
        exp_alerts:
          - exp_labels:
              window: 1h
              severity: info
              service: vmagent
            exp_annotations:
              summary: 'vmagent: занято 85% лимита уникальных рядов (окно 1h)'
              description: 'После 100% vmagent начнёт отбрасывать новые ряды всех целей.'
              runbook: 'Найдите источник роста (VMUI -> Cardinality explorer) или поднимите лимит в terraform.tfvars'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAgentSeriesLimitNearlyReached.md'
              dashboard_uid: 'obs-lab-overview'
      - eval_time: 20m
        groupname: obs-selfmon-cardinality
        alertname: VMAgentSeriesLimitDropping
        exp_alerts: []
      - eval_time: 30m
        groupname: obs-selfmon-cardinality
        alertname: VMAgentSeriesLimitDropping
        exp_alerts:
          - exp_labels:
              severity: warning
              service: vmagent
            exp_annotations:
              summary: 'vmagent отбрасывает новые ряды: исчерпан часовой или суточный лимит'
              description: 'Достигнут -remoteWrite.maxHourlySeries или -remoteWrite.maxDailySeries: новые ряды любых целей не попадают в VictoriaMetrics.'
              runbook: 'VMUI -> Cardinality explorer; VMAGENT_MAX_HOURLY_SERIES / VMAGENT_MAX_DAILY_SERIES'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAgentSeriesLimitDropping.md'
              dashboard_uid: 'obs-lab-overview'

  # VictoriaLogs не отвечает на scrape 2 минуты.
  - name: компонент мониторинга недоступен -> MonitoringComponentDown critical
    interval: 1m
    input_series:
      - series: 'up{job="victorialogs", instance="victorialogs:9428", service="victorialogs"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 1m
        groupname: obs-selfmon-targets
        alertname: MonitoringComponentDown
        exp_alerts: []
      - eval_time: 4m
        groupname: obs-selfmon-targets
        alertname: MonitoringComponentDown
        exp_alerts:
          - exp_labels:
              job: victorialogs
              instance: victorialogs:9428
              service: victorialogs
              severity: critical
            exp_annotations:
              summary: 'Компонент мониторинга victorialogs недоступен'
              description: 'victorialogs:9428 не отвечает на scrape 2 минуты.'
              runbook: 'docker compose ps victorialogs; docker compose logs --tail=100 victorialogs'
              runbook_url: 'https://grafana.lab.test/runbooks/MonitoringComponentDown.md'
              dashboard_uid: 'obs-lab-overview'

  # cAdvisor не отвечает дольше for: 3m.
  - name: экспортер недоступен -> ExporterDown warning
    interval: 1m
    input_series:
      - series: 'up{job="cadvisor", instance="cadvisor:8080", service="cadvisor"}'
        values: "0x10"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-targets
        alertname: ExporterDown
        exp_alerts: []
      - eval_time: 5m
        groupname: obs-selfmon-targets
        alertname: ExporterDown
        exp_alerts:
          - exp_labels:
              job: cadvisor
              instance: cadvisor:8080
              service: cadvisor
              severity: warning
            exp_annotations:
              summary: 'Экспортер cadvisor недоступен'
              description: 'Часть метрик (контейнеры или синтетика) не собирается.'
              runbook: 'docker compose ps; docker compose logs --tail=100 cadvisor'
              runbook_url: 'https://grafana.lab.test/runbooks/ExporterDown.md'
              dashboard_uid: 'obs-lab-overview'

  # Счётчик отброшенных байт растёт с 4-й минуты; sum() снимает метки ряда.
  - name: переполнен дисковый буфер vmagent -> VMAgentPersistentQueueDropping critical
    interval: 1m
    input_series:
      - series: 'vm_persistentqueue_bytes_dropped_total{job="vmagent", instance="vmagent:8429", service="vmagent"}'
        values: "0x3 1024+1024x6"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-victoriametrics
        alertname: VMAgentPersistentQueueDropping
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-selfmon-victoriametrics
        alertname: VMAgentPersistentQueueDropping
        exp_alerts:
          - exp_labels:
              severity: critical
              service: vmagent
            exp_annotations:
              summary: 'vmagent теряет данные: дисковый буфер переполнен'
              description: 'Превышен VMAGENT_MAX_DISK_USAGE — старые данные отбрасываются.'
              runbook: 'Восстановите VictoriaMetrics; при необходимости увеличьте VMAGENT_MAX_DISK_USAGE'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAgentPersistentQueueDropping.md'
              dashboard_uid: 'obs-lab-overview'

  # Счётчик растёт непрерывно (иначе increase за 5m снова станет 0); метка reason — в summary.
  - name: VictoriaMetrics отбрасывает строки -> VictoriaMetricsRowsIgnored warning
    interval: 1m
    input_series:
      - series: 'vm_rows_ignored_total{job="victoriametrics", instance="victoriametrics:8428", service="victoriametrics", reason="too_long_item"}'
        values: "0x3 5+5x10"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-victoriametrics
        alertname: VictoriaMetricsRowsIgnored
        exp_alerts: []
      - eval_time: 11m
        groupname: obs-selfmon-victoriametrics
        alertname: VictoriaMetricsRowsIgnored
        exp_alerts:
          - exp_labels:
              reason: too_long_item
              severity: warning
              service: victoriametrics
            exp_annotations:
              summary: 'VictoriaMetrics отбрасывает строки: причина too_long_item'
              description: 'Часть входящих данных не сохраняется.'
              runbook: 'docker compose logs victoriametrics | grep -i ignor'
              runbook_url: 'https://grafana.lab.test/runbooks/VictoriaMetricsRowsIgnored.md'
              dashboard_uid: 'obs-lab-overview'

  # Позитивный кейс: рядов 17000 из 20000, отброшенных нет — unless не срабатывает.
  - name: target занял 85 % лимита рядов -> ScrapeTargetSeriesNearLimit info
    interval: 1m
    input_series:
      - series: 'scrape_series_current{job="node", instance="host.docker.internal:9100", service="node"}'
        values: "17000x20"
      - series: 'scrape_series_limit{job="node", instance="host.docker.internal:9100", service="node"}'
        values: "20000x20"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-selfmon-cardinality
        alertname: ScrapeTargetSeriesNearLimit
        exp_alerts: []
      - eval_time: 17m
        groupname: obs-selfmon-cardinality
        alertname: ScrapeTargetSeriesNearLimit
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              service: node
              severity: info
            exp_annotations:
              summary: 'node: использовано 85% лимита рядов target'
              description: 'host.docker.internal:9100 близок к series_limit: после превышения новые ряды этого target перестанут сохраняться.'
              runbook: 'Найдите растущую метрику (VMUI -> Cardinality explorer) или поднимите series_limit осознанно'
              runbook_url: 'https://grafana.lab.test/runbooks/ScrapeTargetSeriesNearLimit.md'
              dashboard_uid: 'obs-lab-overview'

  # Ошибки отправки растут с 4-й минуты; for: 5m. Последний critical без теста (ревью 1.3).
  - name: vmalert не доставляет алерты в Alertmanager -> VMAlertNotifierErrors critical
    interval: 1m
    input_series:
      - series: 'vmalert_alerts_send_errors_total{job="vmalert", instance="vmalert:8880", service="vmalert", addr="http://alertmanager:9093/api/v2/alerts"}'
        values: "0x3 1+1x15"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-alerting
        alertname: VMAlertNotifierErrors
        exp_alerts: []
      - eval_time: 11m
        groupname: obs-selfmon-alerting
        alertname: VMAlertNotifierErrors
        exp_alerts:
          - exp_labels:
              job: vmalert
              addr: http://alertmanager:9093/api/v2/alerts
              severity: critical
              service: vmalert
            exp_annotations:
              summary: 'vmalert не может отправить алерты в Alertmanager (http://alertmanager:9093/api/v2/alerts)'
              description: 'Цепочка доставки разорвана на участке vmalert -> Alertmanager.'
              runbook: 'docker compose ps alertmanager; docker compose logs --tail=100 vmalert'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAlertNotifierErrors.md'
              dashboard_uid: 'obs-lab-overview'

  # Метка service правила (vmalert) перекрывает метку цели (vmalert-logs), а исходное
  # значение vmalert сохраняет как exported_service (при конфликте имён с РАЗНЫМИ
  # значениями; см. labels в документации vmalert). Одинаковые значения — без exported_.
  - name: vmalert-logs не перечитал правила -> VMAlertConfigReloadFailed warning
    interval: 1m
    input_series:
      - series: 'vmalert_config_last_reload_successful{job="vmalert-logs", instance="vmalert-logs:8880", service="vmalert-logs"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-alerting
        alertname: VMAlertConfigReloadFailed
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-selfmon-alerting
        alertname: VMAlertConfigReloadFailed
        exp_alerts:
          - exp_labels:
              job: vmalert-logs
              instance: vmalert-logs:8880
              severity: warning
              service: vmalert
              exported_service: vmalert-logs
            exp_annotations:
              summary: 'vmalert-logs: последняя перезагрузка правил неуспешна'
              description: 'Работают старые правила.'
              runbook: 'make lint; docker compose logs --tail=50 vmalert'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAlertConfigReloadFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # alertmanager_config_last_reload_successful = 0 дольше for: 1m.
  - name: Alertmanager не перечитал конфиг -> AlertmanagerConfigReloadFailed warning
    interval: 1m
    input_series:
      - series: 'alertmanager_config_last_reload_successful{job="alertmanager", instance="alertmanager:9093"}'
        values: "1x2 0x8"
    alert_rule_test:
      - eval_time: 2m
        groupname: obs-selfmon-alerting
        alertname: AlertmanagerConfigReloadFailed
        exp_alerts: []
      - eval_time: 6m
        groupname: obs-selfmon-alerting
        alertname: AlertmanagerConfigReloadFailed
        exp_alerts:
          - exp_labels:
              job: alertmanager
              instance: alertmanager:9093
              severity: warning
              service: alertmanager
            exp_annotations:
              summary: 'Alertmanager: последняя перезагрузка конфигурации неуспешна'
              description: 'Работает старая конфигурация маршрутизации.'
              runbook: 'make lint (amtool check-config); docker compose logs --tail=50 alertmanager'
              runbook_url: 'https://grafana.lab.test/runbooks/AlertmanagerConfigReloadFailed.md'
              dashboard_uid: 'obs-lab-overview'

  # Счётчик ошибок растёт на 1 в минуту: rate за 5m = 5/300.
  - name: уведомления в Telegram не уходят -> AlertmanagerNotificationsFailing warning
    interval: 1m
    input_series:
      - series: 'alertmanager_notifications_failed_total{job="alertmanager", instance="alertmanager:9093", integration="telegram", reason="other"}'
        values: "0x3 1+1x15"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-alerting
        alertname: AlertmanagerNotificationsFailing
        exp_alerts: []
      - eval_time: 11m
        groupname: obs-selfmon-alerting
        alertname: AlertmanagerNotificationsFailing
        exp_alerts:
          - exp_labels:
              integration: telegram
              severity: warning
              service: alertmanager
            exp_annotations:
              summary: 'Alertmanager: ошибки доставки через telegram'
              description: 'Уведомления не доставляются (токен/chat_id, сеть, DNS).'
              runbook: 'docker compose logs --tail=100 alertmanager | grep -i notify; README Troubleshooting #9'
              runbook_url: 'https://grafana.lab.test/runbooks/AlertmanagerNotificationsFailing.md'
              dashboard_uid: 'obs-lab-overview'

  # loki_write_dropped_entries_total растёт с 4-й минуты; sum() снимает метки.
  - name: Alloy теряет записи логов -> AlloyLogsDropped warning
    interval: 1m
    input_series:
      - series: 'loki_write_dropped_entries_total{job="alloy", instance="alloy:12345", service="alloy"}'
        values: "0x3 10+10x15"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-logs
        alertname: AlloyLogsDropped
        exp_alerts: []
      - eval_time: 11m
        groupname: obs-selfmon-logs
        alertname: AlloyLogsDropped
        exp_alerts:
          - exp_labels:
              severity: warning
              service: alloy
            exp_annotations:
              summary: 'Alloy отбрасывает записи логов'
              description: 'loki.write не может доставить записи в VictoriaLogs.'
              runbook: 'docker compose logs --tail=100 alloy | grep -i error'
              runbook_url: 'https://grafana.lab.test/runbooks/AlloyLogsDropped.md'
              dashboard_uid: 'obs-logs-explorer'

  # Счётчик принятых строк стоит на месте 10 минут подряд (rate = 0, for: 10m).
  - name: VictoriaLogs не принимает строки -> VictoriaLogsIngestionStalled warning
    interval: 1m
    input_series:
      - series: 'vl_rows_ingested_total{job="victorialogs", instance="victorialogs:9428", service="victorialogs", type="jsonline"}'
        values: "100x25"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-selfmon-logs
        alertname: VictoriaLogsIngestionStalled
        exp_alerts: []
      - eval_time: 15m
        groupname: obs-selfmon-logs
        alertname: VictoriaLogsIngestionStalled
        exp_alerts:
          - exp_labels:
              severity: warning
              service: victorialogs
            exp_annotations:
              summary: 'VictoriaLogs не принимает логи 10+ минут'
              description: 'Alloy не отправляет данные или VictoriaLogs отклоняет их.'
              runbook: 'docker compose logs --tail=100 alloy; docker compose ps docker-socket-proxy'
              runbook_url: 'https://grafana.lab.test/runbooks/VictoriaLogsIngestionStalled.md'
              dashboard_uid: 'obs-logs-explorer'

  # increase за 10m в 16m = 10 (сэмпл перед окном есть); for: 10m.
  - name: ошибки scrape у vmagent -> VMAgentScrapeErrors info
    interval: 1m
    input_series:
      - series: 'vm_promscrape_scrapes_failed_total{job="vmagent", instance="vmagent:8429", service="vmagent"}'
        values: "0x3 1+1x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-selfmon-victoriametrics
        alertname: VMAgentScrapeErrors
        exp_alerts: []
      - eval_time: 16m
        groupname: obs-selfmon-victoriametrics
        alertname: VMAgentScrapeErrors
        exp_alerts:
          - exp_labels:
              job: vmagent
              instance: vmagent:8429
              severity: info
              service: vmagent
            exp_annotations:
              summary: 'vmagent: ошибки scrape (10 за 10 минут)'
              description: 'Какие-то цели отвечают с ошибками. Найти их: запрос up == 0 в VMUI (https://vm.<домен>/vmui/) или страница vmagent /targets через make tunnel (enable_debug_ports=true).'
              runbook: 'Запрос в Grafana Explore: up == 0'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAgentScrapeErrors.md'
              dashboard_uid: 'obs-lab-overview'

  # deadman_url задан, запросы к сервису падают с 3-й минуты; for: 10m.
  - name: внешний сервис не принимает пинги -> DeadManSwitchPingFailing warning
    interval: 1m
    input_series:
      - series: 'obs_deadman_configured{job="node", instance="host.docker.internal:9100"}'
        values: "1x20"
      - series: 'obs_deadman_ping_ok{job="node", instance="host.docker.internal:9100"}'
        values: "1x2 0x18"
    alert_rule_test:
      - eval_time: 8m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchPingFailing
        exp_alerts: []
      - eval_time: 15m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchPingFailing
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Внешний dead man''s switch не получает пинги с host.docker.internal:9100'
              description: 'scripts/deadman-ping.sh не может достучаться до внешнего heartbeat-сервиса: он поднимет инцидент «нет пингов», хотя стенд, возможно, жив.'
              runbook: 'journalctl -u obs-deadman -n 20; make deadman-check; curl -sS -o /dev/null -w ''%{http_code}'' https://hc-ping.com'
              runbook_url: 'https://grafana.lab.test/runbooks/DeadManSwitchPingFailing.md'
              dashboard_uid: 'obs-lab-overview'

  # deadman_url пуст: скрипт пишет только obs_deadman_configured 0, ping_ok нет.
  - name: dead man's switch выключен -> DeadManSwitchPingFailing молчит
    interval: 1m
    input_series:
      - series: 'obs_deadman_configured{job="node", instance="host.docker.internal:9100"}'
        values: "0x20"
    alert_rule_test:
      - eval_time: 15m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchPingFailing
        exp_alerts: []

  # new_timeseries +200/мин, rows +1000/мин: 0.2 > 0.1; for: 15m.
  - name: 20% вставок создают новые ряды -> VictoriaMetricsHighChurn warning
    interval: 1m
    input_series:
      - series: 'vm_new_timeseries_created_total{job="victoriametrics", instance="victoriametrics:8428", service="victoriametrics"}'
        values: "0+200x30"
      - series: 'vm_rows_inserted_total{job="victoriametrics", instance="victoriametrics:8428", service="victoriametrics", type="promremotewrite"}'
        values: "0+1000x30"
    alert_rule_test:
      - eval_time: 10m
        groupname: obs-selfmon-victoriametrics
        alertname: VictoriaMetricsHighChurn
        exp_alerts: []
      - eval_time: 20m
        groupname: obs-selfmon-victoriametrics
        alertname: VictoriaMetricsHighChurn
        exp_alerts:
          - exp_labels:
              severity: warning
              service: victoriametrics
            exp_annotations:
              summary: 'Высокий churn рядов: 20% новых рядов'
              description: 'Вероятно, высокая кардинальность меток (request_id/path в метриках?).'
              runbook: 'VMUI -> Cardinality explorer (https://vm.<домен>/vmui/#/cardinality)'
              runbook_url: 'https://grafana.lab.test/runbooks/VictoriaMetricsHighChurn.md'
              dashboard_uid: 'obs-lab-overview'

  # Метка alertname ряда конфликтует с именем правила: vmalert сохраняет её как
  # exported_alertname — по ней видно, КАКОЕ правило сломано. increase за 5m = 5; for: 5m.
  - name: правило DemoAppDown не вычисляется -> VMAlertRuleEvaluationErrors warning
    interval: 1m
    input_series:
      - series: 'vmalert_alerting_rules_errors_total{job="vmalert", instance="vmalert:8880", service="vmalert", group="obs-demo-app", alertname="DemoAppDown"}'
        values: "0x3 1+1x15"
    alert_rule_test:
      - eval_time: 3m
        groupname: obs-selfmon-alerting
        alertname: VMAlertRuleEvaluationErrors
        exp_alerts: []
      - eval_time: 11m
        groupname: obs-selfmon-alerting
        alertname: VMAlertRuleEvaluationErrors
        exp_alerts:
          - exp_labels:
              job: vmalert
              group: obs-demo-app
              exported_alertname: DemoAppDown
              severity: warning
              service: vmalert
            exp_annotations:
              summary: 'vmalert: ошибки вычисления правил (группа obs-demo-app)'
              description: 'Правило не вычисляется — алерт может молчать.'
              runbook: 'https://vm.<домен>/vmalert/groups (ошибка в колонке Last error; правила по логам — make tunnel, :8881); make lint'
              runbook_url: 'https://grafana.lab.test/runbooks/VMAlertRuleEvaluationErrors.md'
              dashboard_uid: 'obs-lab-overview'

  # Счётчик неотправленных спанов растёт с 4-й минуты; for: 10m.
  - name: Alloy не может отправить спаны -> AlloyTracesExportFailing warning
    interval: 1m
    input_series:
      - series: 'otelcol_exporter_send_failed_spans_total{job="alloy", instance="alloy:12345", service="alloy", exporter="otlphttp/victoriatraces"}'
        values: "0x3 5+5x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-selfmon-logs
        alertname: AlloyTracesExportFailing
        exp_alerts: []
      - eval_time: 16m
        groupname: obs-selfmon-logs
        alertname: AlloyTracesExportFailing
        exp_alerts:
          - exp_labels:
              severity: warning
              service: alloy
            exp_annotations:
              summary: 'Alloy не может отправить спаны в VictoriaTraces'
              description: 'otelcol.exporter.otlphttp получает ошибки: VictoriaTraces недоступна или отклоняет данные. Трейсы теряются после исчерпания очереди.'
              runbook: 'docker compose ps victoriatraces; docker compose logs --tail=100 alloy | grep -i otlp'
              runbook_url: 'https://grafana.lab.test/runbooks/AlloyTracesExportFailing.md'
              dashboard_uid: 'obs-lab-overview'

  # memory_limiter отклоняет спаны с 4-й минуты; for: 10m.
  - name: Alloy отклоняет входящие спаны -> AlloyTracesRefused warning
    interval: 1m
    input_series:
      - series: 'otelcol_receiver_refused_spans_total{job="alloy", instance="alloy:12345", service="alloy", receiver="otlp"}'
        values: "0x3 5+5x20"
    alert_rule_test:
      - eval_time: 5m
        groupname: obs-selfmon-logs
        alertname: AlloyTracesRefused
        exp_alerts: []
      - eval_time: 16m
        groupname: obs-selfmon-logs
        alertname: AlloyTracesRefused
        exp_alerts:
          - exp_labels:
              severity: warning
              service: alloy
            exp_annotations:
              summary: 'Alloy отклоняет входящие спаны (memory_limiter или ошибки приёма)'
              description: 'Приложение отправляет спаны быстрее, чем Alloy успевает их обработать в пределах лимита памяти.'
              runbook: 'Снизьте OTEL_TRACES_SAMPLE_RATIO или TRAFFIC_RPS; увеличьте mem_limit alloy и limit в memory_limiter'
              runbook_url: 'https://grafana.lab.test/runbooks/AlloyTracesRefused.md'
              dashboard_uid: 'obs-lab-overview'

  # Таймер отработал по минуте до 8-й (отметка росла), затем встал: с 18-й минуты окно
  # [10m] целиком лежит в застывшем участке -> changes() == 0, через for: 5m — firing.
  # Значения относительные: правило не зависит от абсолютного времени, поэтому проверяемо.
  - name: таймер dead man's switch встал -> DeadManSwitchTimerStalled warning
    interval: 1m
    input_series:
      - series: 'obs_deadman_last_run_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1+1x8 9x40"
    alert_rule_test:
      - eval_time: 12m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchTimerStalled
        exp_alerts: []
      - eval_time: 25m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchTimerStalled
        exp_alerts:
          - exp_labels:
              job: node
              instance: host.docker.internal:9100
              severity: warning
            exp_annotations:
              summary: 'Таймер dead man''s switch не запускался больше 10 минут на host.docker.internal:9100'
              description: 'obs-deadman.timer не отработал ни разу за окно: метрики obs_deadman_* застыли, внешнему сервису пинги не уходят. Он поднимет инцидент по пропаже пингов, но изнутри стенд выглядит здоровым.'
              runbook: 'systemctl list-timers obs-deadman.timer; journalctl -u obs-deadman -n 20; make deadman-check'
              runbook_url: 'https://grafana.lab.test/runbooks/DeadManSwitchTimerStalled.md'
              dashboard_uid: 'obs-lab-overview'

  # Негативный кейс: таймер идёт, отметка растёт каждую минуту — алерт молчит всегда.
  - name: таймер dead man's switch работает -> DeadManSwitchTimerStalled молчит
    interval: 1m
    input_series:
      - series: 'obs_deadman_last_run_timestamp_seconds{job="node", instance="host.docker.internal:9100"}'
        values: "1+1x40"
    alert_rule_test:
      - eval_time: 25m
        groupname: obs-selfmon-watchdog
        alertname: DeadManSwitchTimerStalled
        exp_alerts: []
```

</details>

<details>
<summary><code>tests/vmalert/slo.test.yml</code></summary>

```yaml
# =============================================================================
# tests/vmalert/slo.test.yml — unit-тесты SLO (configs/vmalert/rules/slo-demo-app.yml):
# фильтр маршрутов SLI, "or vector(0)" без ошибок, цели и burn-rate алерты.
# Доли подобраны двоично-точными (0.25, 0.5), чтобы значения сравнивались без
# погрешности, а humanizePercentage давал ровно "25%" / "50%".
# =============================================================================
rule_files:
  - ../../configs/vmalert/rules/slo-demo-app.yml

evaluation_interval: 1m

tests:
  # Items API: 45 успешных + 15 ошибок 503 в минуту = 25% плохих событий.
  # /api/slow с 500 не входит в SLI — его огромная доля ошибок не должна влиять.
  - name: 25% 5xx в Items API -> page и ticket алерты доступности
    interval: 1m
    input_series:
      - series: 'http_requests_total{job="demo-app", route="/api/items", method="GET", status="200"}'
        values: "0+45x40"
      - series: 'http_requests_total{job="demo-app", route="/api/items/{item_id}", method="GET", status="503"}'
        values: "0+15x40"
      - series: 'http_requests_total{job="demo-app", route="/api/slow", method="GET", status="500"}'
        values: "0+600x40"
    metricsql_expr_test:
      - expr: slo:sli_error:ratio_rate5m{slo="demo-app-availability"}
        eval_time: 30m
        exp_samples:
          - labels: 'slo:sli_error:ratio_rate5m{slo="demo-app-availability"}'
            value: 0.25
      - expr: slo:sli_error:ratio_rate1h{slo="demo-app-availability"}
        eval_time: 30m
        exp_samples:
          - labels: 'slo:sli_error:ratio_rate1h{slo="demo-app-availability"}'
            value: 0.25
      - expr: slo:objective:ratio
        eval_time: 30m
        exp_samples:
          - labels: 'slo:objective:ratio{slo="demo-app-availability"}'
            value: 0.995
          - labels: 'slo:objective:ratio{slo="demo-app-latency"}'
            value: 0.99
    alert_rule_test:
      - eval_time: 30m
        groupname: obs-slo-alerts
        alertname: SLOErrorBudgetBurnPage
        exp_alerts:
          - exp_labels:
              slo: demo-app-availability
              severity: critical
              service: demo-app
            exp_annotations:
              summary: 'SLO demo-app-availability: быстрое сжигание error budget'
              description: 'Доля плохих событий 25%: при таком темпе бюджет на 30 дней закончится за часы-дни.'
              runbook: 'Дашборд Demo App SLO; затем Demo App RED и Logs Explorer: {service="demo-app"} detected_level:=error'
              runbook_url: 'https://grafana.lab.test/runbooks/SLOErrorBudgetBurnPage.md'
              dashboard_uid: 'obs-demo-slo'
      - eval_time: 30m
        groupname: obs-slo-alerts
        alertname: SLOErrorBudgetBurnTicket
        exp_alerts:
          - exp_labels:
              slo: demo-app-availability
              severity: warning
              service: demo-app
            exp_annotations:
              summary: 'SLO demo-app-availability: медленное сжигание error budget'
              description: 'Доля плохих событий 25% выше допустимой: бюджет будет исчерпан раньше конца 30-дневного окна.'
              runbook: 'Не срочно: заведите задачу, найдите источник ошибок/задержек на дашборде Demo App SLO'
              runbook_url: 'https://grafana.lab.test/runbooks/SLOErrorBudgetBurnTicket.md'
              dashboard_uid: 'obs-demo-slo'

  # Ни одного 5xx: ряда ошибок нет вовсе, "or vector(0)" даёт долю 0, алерты молчат.
  - name: без ошибок SLI = 0 и burn-алерты не горят
    interval: 1m
    input_series:
      - series: 'http_requests_total{job="demo-app", route="/api/items", method="GET", status="200"}'
        values: "0+60x40"
    metricsql_expr_test:
      - expr: slo:sli_error:ratio_rate1h{slo="demo-app-availability"}
        eval_time: 30m
        exp_samples:
          - labels: 'slo:sli_error:ratio_rate1h{slo="demo-app-availability"}'
            value: 0
    alert_rule_test:
      - eval_time: 30m
        groupname: obs-slo-alerts
        alertname: SLOErrorBudgetBurnPage
        exp_alerts: []
      - eval_time: 30m
        groupname: obs-slo-alerts
        alertname: SLOErrorBudgetBurnTicket
        exp_alerts: []

  # Половина запросов Items API медленнее 250 мс: горит page по SLO задержки.
  - name: 50% медленных запросов -> page алерт задержки
    interval: 1m
    input_series:
      - series: 'http_request_duration_seconds_bucket{job="demo-app", route="/api/items", method="GET", le="0.25"}'
        values: "0+30x40"
      - series: 'http_request_duration_seconds_count{job="demo-app", route="/api/items", method="GET"}'
        values: "0+60x40"
    metricsql_expr_test:
      - expr: slo:sli_error:ratio_rate5m{slo="demo-app-latency"}
        eval_time: 30m
        exp_samples:
          - labels: 'slo:sli_error:ratio_rate5m{slo="demo-app-latency"}'
            value: 0.5
    alert_rule_test:
      - eval_time: 30m
        groupname: obs-slo-alerts
        alertname: SLOErrorBudgetBurnPage
        exp_alerts:
          - exp_labels:
              slo: demo-app-latency
              severity: critical
              service: demo-app
            exp_annotations:
              summary: 'SLO demo-app-latency: быстрое сжигание error budget'
              description: 'Доля плохих событий 50%: при таком темпе бюджет на 30 дней закончится за часы-дни.'
              runbook: 'Дашборд Demo App SLO; затем Demo App RED и Logs Explorer: {service="demo-app"} detected_level:=error'
              runbook_url: 'https://grafana.lab.test/runbooks/SLOErrorBudgetBurnPage.md'
              dashboard_uid: 'obs-demo-slo'
```

</details>

