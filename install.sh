#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker info >/dev/null
docker compose version
if [[ ! -f .env ]]; then
  umask 077
  cp .env.example .env
  secret="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
  sed -i "s/^MSSQL_SA_PASSWORD=$/MSSQL_SA_PASSWORD=Aa1!$secret/" .env
fi
docker compose -f docker-compose.yml -f compose.scheduler.yml --profile scheduler stop scheduler
docker compose -f docker-compose.yml -f compose.install.yml up -d --wait --wait-timeout 600 sqlserver
docker compose -f docker-compose.yml -f compose.install.yml run --build --rm installer
docker compose -f docker-compose.yml -f compose.install.yml -f compose.scheduler.yml --profile scheduler up -d --build scheduler
echo "Installation finished. CSV files: exports/. Power BI server: localhost,1433 (or configured SQL_PORT)."
