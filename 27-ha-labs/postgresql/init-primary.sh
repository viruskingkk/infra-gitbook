#!/usr/bin/env bash
# Lab only. Use an environment-provided hex password.
(
  set -euo pipefail
  [[ "$REPLICATION_PASSWORD" =~ ^[0-9a-fA-F]{32,}$ ]] || {
    printf 'Use a random hex REPLICATION_PASSWORD (at least 32 characters).\n' >&2
    exit 1
  }
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    -v repl_password="$REPLICATION_PASSWORD" <<'SQL'
CREATE ROLE replicator WITH REPLICATION LOGIN PASSWORD :'repl_password';
CREATE TABLE lab_events (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         message text NOT NULL);
INSERT INTO lab_events(message) VALUES ('initial lab event');
SQL
  printf '\nhost replication replicator samenet scram-sha-256\n' >> "$PGDATA/pg_hba.conf"
)
