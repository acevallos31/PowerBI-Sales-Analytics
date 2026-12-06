"""Single-container ETL scheduler; no host Docker socket or systemd."""
import argparse
import logging
import os
import re
import time
from pathlib import Path
import pyodbc
from extract import connect
from extract_delta import run as extract_delta
from transform import transform

ROOT=Path(__file__).resolve().parent.parent
logging.basicConfig(level=logging.INFO,format="%(asctime)s %(levelname)s %(message)s")

def sql_file(name,batch=None):
    conn=connect()
    try:
        conn.autocommit=True
        sql=(ROOT/"sql"/name).read_text(encoding="utf-8")
        if batch is not None:
            sql=sql.replace("$(BatchID)",str(int(batch)))
        cur=conn.cursor()
        for part in re.split(r"(?im)^\s*GO\s*$",sql):
            if not part.strip():
                continue
            cur.execute(part)
            while True:
                if cur.description:
                    for row in cur.fetchall():
                        logging.info("%s",tuple(row))
                if not cur.nextset():
                    break
    finally:
        conn.close()

def wait_for_databases():
    # SQL Server healthcheck can pass before user databases finish recovery.
    for attempt in range(1, 61):
        conn = None
        try:
            conn = connect()
            row = conn.cursor().execute("SELECT COUNT(*) FROM sys.databases WHERE name IN ('WideWorldImporters','SalesAnalyticsStage','SalesAnalyticsDW') AND state_desc='ONLINE'").fetchone()
            if row[0] == 3:
                return
            logging.warning("Waiting for analytical databases: attempt %s/60", attempt)
        except pyodbc.Error:
            logging.warning("Waiting for SQL connection: attempt %s/60", attempt)
        finally:
            if conn is not None:
                conn.close()
        if attempt < 60:
            time.sleep(5)
    raise RuntimeError("Analytical databases not ready after bounded retries")

def cycle():
    wait_for_databases()
    guard=connect()
    try:
        guard.autocommit=True
        cur=guard.cursor()
        cur.execute("SET NOCOUNT ON; DECLARE @r int; EXEC @r=sp_getapplock @Resource=N'SalesAnalyticsScheduler',@LockMode='Exclusive',@LockOwner='Session',@LockTimeout=0; SELECT @r;")
        if cur.fetchone()[0]<0:
            raise RuntimeError("Another scheduler is active")
        sql_file("022_create_delta_control.sql")
        pending=cur.execute("SELECT BatchID FROM control.ETLExecution WHERE Status='RUNNING'").fetchall()
        if not pending:
            extract_delta()
            pending=cur.execute("SELECT BatchID FROM control.ETLExecution WHERE Status='RUNNING'").fetchall()
        if not pending:
            logging.info("ETL CYCLE PASSED: no changes")
            return
        if len(pending)!=1:
            raise RuntimeError("Multiple pending batches; manual review required")
        batch=int(pending[0][0])
        # Resume only complete reconstructed RAW snapshots from the delta engine.
        ok=cur.execute("""SELECT COUNT(*) FROM control.ETLExecution e
            WHERE e.BatchID=? AND e.ExtractedRows IS NOT NULL AND e.LoadMode='FULL'
            AND (SELECT COUNT(*) FROM control.DeltaExtraction d WHERE d.BatchID=e.BatchID)=7
            AND e.ExtractedRows=(SELECT SUM(SnapshotRows) FROM control.DeltaExtraction d WHERE d.BatchID=e.BatchID)""",batch).fetchone()[0]
        if not ok:
            raise RuntimeError("Pending batch requires manual review")
        transform(batch)
        sql_file("011_create_ready_sales.sql")
        sql_file("012_integrate_ready_sales.sql",batch)
        sql_file("018_load_differential_dw.sql",batch)
        status=cur.execute("SELECT Status FROM control.ETLExecution WHERE BatchID=?",batch).fetchone()
        if not status or status[0]!="SUCCEEDED":
            raise RuntimeError("Batch did not complete")
        logging.info("ETL CYCLE PASSED: batch=%s",batch)
    finally:
        guard.close()

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--once",action="store_true")
    args=parser.parse_args()
    interval=int(os.environ.get("ETL_INTERVAL_SECONDS","900"))
    if interval<60:
        raise ValueError("ETL interval must be at least 60 seconds")
    while True:
        try:
            cycle()
        except Exception:
            logging.exception("ETL CYCLE FAILED")
            if args.once:
                raise
        if args.once:
            return
        time.sleep(interval)

if __name__=="__main__":
    main()
