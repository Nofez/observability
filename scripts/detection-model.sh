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
