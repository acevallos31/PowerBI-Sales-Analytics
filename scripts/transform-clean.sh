#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
batch="${1:?Usage: transform-clean.sh BATCH_ID}"
[[ "$batch" =~ ^[0-9]+$ ]] || exit 1
docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b' < sql/009_create_clean_tables.sql
SQL_PASSWORD="$(sed -n 's/^MSSQL_SA_PASSWORD=//p' .env)"
test -n "$SQL_PASSWORD"
export SQL_PASSWORD
docker compose --profile etl run --rm -T -e SQL_PASSWORD -v "$PWD/etl:/app/etl:ro" etl python /app/etl/transform.py --batch "$batch"
unset SQL_PASSWORD
