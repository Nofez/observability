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
