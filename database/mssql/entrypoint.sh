#!/bin/bash
# SQL Server has no /docker-entrypoint-initdb.d, so run /init/*.sql once the server is up.
# Scripts are idempotent, so running them on every start is safe.

/opt/mssql/bin/sqlservr &
pid=$!
trap 'kill -TERM $pid' TERM INT

SQLCMD=$(ls /opt/mssql-tools*/bin/sqlcmd 2>/dev/null | head -n 1)

echo "Waiting for SQL Server to accept connections..."
for i in $(seq 1 60); do
  if "$SQLCMD" -C -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -Q "SELECT 1" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

for f in /init/*.sql; do
  [ -e "$f" ] || continue
  echo "Running $f"
  "$SQLCMD" -C -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -b -i "$f"
done
echo "MSSQL initialization completed"

wait $pid
