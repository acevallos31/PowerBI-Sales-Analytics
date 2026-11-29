#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sql() {
  docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"' sh "$@"
}
docker compose up -d --wait sqlserver
for script in sql/002_create_analytics_databases.sql sql/003_create_etl_control.sql; do
  echo "Applying $script"
  sql -d master < "$script"
done
sql -Q "SELECT name,state_desc FROM sys.databases WHERE name IN ('WideWorldImporters','SalesAnalyticsStage','SalesAnalyticsDW');"
sql -d SalesAnalyticsStage -Q "SELECT SCHEMA_NAME(schema_id) AS SchemaName,name AS TableName FROM sys.tables ORDER BY SchemaName,TableName;"
echo "ANALYTICS DATABASE SETUP PASSED"
