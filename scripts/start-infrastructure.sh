#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f .env ]]; then
  umask 077
  python3 - <<'PY'
from pathlib import Path
import secrets
p = Path(".env")
content = Path(".env.example").read_text()
content = content.replace("MSSQL_SA_PASSWORD=\n", "MSSQL_SA_PASSWORD=Aa1!" + secrets.token_hex(24) + "\n", 1)
with p.open("x") as f:
    f.write(content)
PY
fi
chmod 600 .env
docker compose config --quiet
docker compose up -d --wait --wait-timeout 600 sqlserver
docker compose --profile etl build etl
docker compose --profile etl run --rm etl
docker compose ps
echo "Infrastructure smoke check finished. Source restore and ETL are separate steps."
