#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Pass secret through environment, not command line or logs.
SQL_PASSWORD="$(sed -n 's/^MSSQL_SA_PASSWORD=//p' .env)"
test -n "$SQL_PASSWORD"
export SQL_PASSWORD
docker compose --profile etl run --rm -T -e SQL_PASSWORD -v "$PWD/etl/extract.py:/app/extract.py:ro" etl python /app/extract.py
unset SQL_PASSWORD
