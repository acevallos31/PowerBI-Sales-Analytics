#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
batch="${1:?Usage: load-differential-dw.sh BATCH_ID}"
[[ "$batch" =~ ^[0-9]+$ ]] || exit 1
docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"' sh -v BatchID="$batch" < sql/018_load_differential_dw.sql
