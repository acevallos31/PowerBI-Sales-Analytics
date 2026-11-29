#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sql() {
  docker compose exec -T sqlserver sh -c 'export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"' sh "$@"
}
docker compose up -d --wait sqlserver
state="$(sql -h -1 -W -Q "SET NOCOUNT ON; SELECT COALESCE((SELECT state_desc FROM sys.databases WHERE name=N'WideWorldImporters'),'ABSENT');" | tr -d '\r' | xargs)"
if [[ "$state" == ONLINE ]]; then
  echo "Source already online; skipping restore."
elif [[ "$state" != ABSENT ]]; then
  echo "ERROR: Existing database state: $state. Manual review required."
  exit 1
else
  mkdir -p data/raw
  backup=data/raw/WideWorldImporters-Full.bak
  url=https://github.com/microsoft/sql-server-samples/releases/download/wide-world-importers-v1.0/WideWorldImporters-Full.bak
  if [[ ! -s "$backup" ]]; then
    curl --fail --location --retry 3 --output "$backup.part" "$url"
    mv "$backup.part" "$backup"
  fi
  sha256sum "$backup"
  docker compose exec -T -u 0 sqlserver mkdir -p /var/opt/mssql/backup
  docker compose cp "$backup" sqlserver:/var/opt/mssql/backup/wwi.bak
  docker compose exec -T -u 0 sqlserver chmod 644 /var/opt/mssql/backup/wwi.bak
  sql -Q "RESTORE FILELISTONLY FROM DISK=N'/var/opt/mssql/backup/wwi.bak';"
  sql -Q "RESTORE VERIFYONLY FROM DISK=N'/var/opt/mssql/backup/wwi.bak';"
  sql -Q "RESTORE DATABASE WideWorldImporters FROM DISK=N'/var/opt/mssql/backup/wwi.bak' WITH MOVE N'WWI_Primary' TO N'/var/opt/mssql/data/WideWorldImporters.mdf', MOVE N'WWI_UserData' TO N'/var/opt/mssql/data/WideWorldImporters_userdata.ndf', MOVE N'WWI_Log' TO N'/var/opt/mssql/data/WideWorldImporters.ldf', MOVE N'WWI_InMemory_Data_1' TO N'/var/opt/mssql/data/WideWorldImporters_InMemory_Data_1', STATS=10;"
fi
sql -Q "SELECT name,state_desc FROM sys.databases WHERE name=N'WideWorldImporters';"
sql -d WideWorldImporters -Q "SET NOCOUNT ON; SELECT COUNT_BIG(*) AS InvoiceCount FROM Sales.Invoices; SELECT COUNT_BIG(*) AS InvoiceLineCount FROM Sales.InvoiceLines;"
echo "SOURCE RESTORE CHECK PASSED"
