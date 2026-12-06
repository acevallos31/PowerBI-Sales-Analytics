"""Non-destructive bootstrap for the sample analytics environment."""
import os
import re
import secrets
import subprocess
from pathlib import Path
import pyodbc

ROOT = Path("/app/sql")
PASSWORD = os.environ["SQL_PASSWORD"].replace("}", "}}")
def connect(db="master"):
    return pyodbc.connect(
        "DRIVER={ODBC Driver 18 for SQL Server};SERVER=sqlserver,1433;"
        f"DATABASE={db};UID=sa;PWD={{{PASSWORD}}};Encrypt=yes;TrustServerCertificate=yes;",
        autocommit=True, timeout=30)
def run_sql(name, batch=None):
    print("Applying " + name, flush=True)
    sql = (ROOT / name).read_text(encoding="utf-8-sig")
    if batch is not None:
        sql = sql.replace("$(BatchID)", str(int(batch)))
    with connect() as conn:
        cur = conn.cursor()
        for part in re.split(r"(?im)^\s*GO\s*$", sql):
            if part.strip():
                cur.execute(part)
                while cur.nextset():
                    pass
def scalar(sql, db="master"):
    with connect(db) as conn:
        return conn.cursor().execute(sql).fetchone()[0]
def main():
    print("Checking source database", flush=True)
    state = scalar("SELECT COALESCE((SELECT state_desc FROM sys.databases WHERE name=N'WideWorldImporters'),'ABSENT')")
    if state == "ABSENT":
        backup = Path("/backup/WideWorldImporters-Standard.bak")
        if not backup.exists() or not backup.stat().st_size:
            tmp = backup.with_suffix(".part")
            subprocess.run(["curl", "--fail", "--location", "--retry", "3", "--output", str(tmp),
                "https://github.com/microsoft/sql-server-samples/releases/download/wide-world-importers-v1.0/WideWorldImporters-Standard.bak"], check=True)
            tmp.chmod(0o644)
            tmp.replace(backup)
        with connect() as conn:
            cur = conn.cursor()
            cur.execute("RESTORE VERIFYONLY FROM DISK=N'/restore/WideWorldImporters-Standard.bak'")
            while cur.nextset(): pass
            cur.execute("""RESTORE DATABASE WideWorldImporters FROM DISK=N'/restore/WideWorldImporters-Standard.bak'
              WITH MOVE N'WWI_Primary' TO N'/var/opt/mssql/data/WWI_Standard.mdf',
              MOVE N'WWI_UserData' TO N'/var/opt/mssql/data/WWI_Standard_userdata.ndf',
              MOVE N'WWI_Log' TO N'/var/opt/mssql/data/WWI_Standard.ldf', STATS=10""")
            while cur.nextset(): pass
    elif state != "ONLINE":
        raise RuntimeError("Existing source is not online; manual review required")
    for name in ("002_create_analytics_databases.sql","003_create_etl_control.sql",
                 "005_create_raw_tables.sql","009_create_clean_tables.sql",
                 "011_create_ready_sales.sql","014_create_star_schema.sql","022_create_delta_control.sql"):
        run_sql(name)
    pending = scalar("SELECT COUNT(*) FROM control.ETLExecution WHERE Status='RUNNING'", "SalesAnalyticsStage")
    if pending:
        raise RuntimeError("Pending ETL batch; manual review required before installation")
    if not scalar("SELECT COUNT_BIG(*) FROM dw.FactVentas", "SalesAnalyticsDW"):
        subprocess.run(["python","/app/etl/extract.py"], check=True)
        batch = scalar("SELECT MAX(BatchID) FROM control.ETLExecution WHERE Status='RUNNING'", "SalesAnalyticsStage")
        if batch is None: raise RuntimeError("No extracted batch")
        subprocess.run(["python","/app/etl/transform.py","--batch",str(batch)], check=True)
        run_sql("012_integrate_ready_sales.sql",batch)
        run_sql("016_load_initial_dw.sql",batch)
    else:
        print("Existing warehouse retained; initial load skipped", flush=True)
    # Use a persistent local reader secret; never print it.
    secret_file = Path("/exports/.reader-password")
    with connect() as conn:
        cur = conn.cursor()
        if not secret_file.exists():
            if cur.execute("SELECT SUSER_ID(N'powerbi_reader')").fetchone()[0] is not None:
                raise RuntimeError("Existing reader login; supply its password in exports/.reader-password")
            secret_file.write_text("Aa1!" + secrets.token_hex(24),encoding="ascii")
            secret_file.chmod(0o600)
        secret = secret_file.read_text(encoding="ascii").strip()
        if not re.fullmatch(r"[A-Za-z0-9!@#%^_+=.-]{16,128}", secret):
            raise RuntimeError("Reader secret must use supported safe characters")
        if cur.execute("SELECT SUSER_ID(N'powerbi_reader')").fetchone()[0] is None:
            cur.execute("CREATE LOGIN powerbi_reader WITH PASSWORD=N'" + secret + "'")
    run_sql("023_create_powerbi_reader.sql")
    with connect("SalesAnalyticsDW") as conn:
        row = conn.cursor().execute("SELECT COUNT_BIG(*),COUNT(DISTINCT InvoiceID),SUM(VentaNeta),SUM(Impuesto),SUM(VentaTotal),SUM(Utilidad) FROM dw.FactVentas").fetchone()
        print("Warehouse totals:", tuple(row), flush=True)
        from decimal import Decimal
        expected = (228265,70510,Decimal("172261341.20"),Decimal("25782098.25"),Decimal("198043439.45"),Decimal("85729180.90"))
        if tuple(row) != expected:
            raise RuntimeError("Warehouse differs from academic reference snapshot; existing data retained")
    os.environ["POWERBI_READER_PASSWORD"] = secret
    subprocess.run(["python","/app/etl/export_csv.py"],check=True)
    print("BOOTSTRAP PASSED; reader credential stored locally in exports/.reader-password",flush=True)
if __name__ == "__main__":
    main()
