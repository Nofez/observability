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
