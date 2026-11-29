#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# All batches must use the same sqlcmd connection. Disconnect rolls back any
# uncommitted transaction on failure. The loader's inner COMMIT does not
# commit the outer transaction. Do not run concurrently with other jobs.
cat sql/019_test_differential_setup.sql sql/018_load_differential_dw.sql sql/020_test_differential_assert.sql | docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b -v BatchID=2'
