#!/usr/bin/env bash
set -euo pipefail
[[ "$REPLICATION_PASSWORD" =~ ^[0-9a-fA-F]{32,}$ ]] || exit 1
install -d -m 0700 -o postgres -g postgres "$PGDATA"
passfile=/var/lib/postgresql/.pgpass
umask 077
printf 'primary:5432:replication:replicator:%s\n' "$REPLICATION_PASSWORD" > "$passfile"
chown postgres:postgres "$passfile"
chmod 0600 "$passfile"
if [[ ! -s "$PGDATA/PG_VERSION" ]]; then
  if [[ -n "$(find "$PGDATA" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    printf 'Nonempty replica PGDATA; stop and inspect, do not overwrite.\n' >&2
    exit 1
  fi
  gosu postgres pg_basebackup \
    -d "host=primary port=5432 user=replicator passfile=$passfile application_name=lab_replica connect_timeout=5" \
    -D "$PGDATA" -Fp -Xs -R -w
fi
exec gosu postgres postgres -D "$PGDATA" -c hot_standby=on -c 'listen_addresses=*'
