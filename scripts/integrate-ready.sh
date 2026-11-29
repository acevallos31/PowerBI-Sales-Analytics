#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
batch="${1:?Usage: integrate-ready.sh BATCH_ID}"
[[ "$batch" =~ ^[0-9]+$ ]] || exit 1
sql() {
 docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"' sh "$@"
}
sql < sql/011_create_ready_sales.sql
sql -v BatchID="$batch" < sql/012_integrate_ready_sales.sql
