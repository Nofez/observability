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
