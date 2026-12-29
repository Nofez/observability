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
