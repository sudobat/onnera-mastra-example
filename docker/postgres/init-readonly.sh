#!/bin/bash
set -euo pipefail

readonly_password="${WIKIJS_DB_READONLY_PASSWORD:-wikijs-readonly-secret}"

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
  DO \$\$
  BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'wikijs_readonly') THEN
      CREATE ROLE wikijs_readonly WITH LOGIN PASSWORD '${readonly_password}';
    END IF;
  END
  \$\$;

  GRANT CONNECT ON DATABASE wiki TO wikijs_readonly;
  GRANT USAGE ON SCHEMA public TO wikijs_readonly;
  GRANT SELECT ON ALL TABLES IN SCHEMA public TO wikijs_readonly;
  GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO wikijs_readonly;
  ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO wikijs_readonly;
  ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON SEQUENCES TO wikijs_readonly;
EOSQL
