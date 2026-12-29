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
