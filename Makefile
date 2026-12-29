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
