"""Extract only changed source projections; reconstruct a complete RAW snapshot."""
from extract import connect, ENTITIES, source_projection

def run():
    conn=connect()
    try:
        cur=conn.cursor()
        cur.execute("SET NOCOUNT ON; SET XACT_ABORT ON; SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;")
        cur.execute("DECLARE @r int; EXEC @r=sp_getapplock @Resource=N'SalesAnalyticsETL',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0; SELECT @r;")
        if cur.fetchone()[0]<0:
            raise RuntimeError("ETL lock unavailable")
        base=cur.execute("SELECT MAX(BatchID) FROM control.ETLExecution WHERE Status='SUCCEEDED'").fetchone()[0]
        if base is None:
            raise RuntimeError("Initial load required")
        if cur.execute("SELECT COUNT(*) FROM control.ETLCheckpoint WHERE LastBatchID=?",base).fetchone()[0]!=7:
            raise RuntimeError("Expected seven baseline checkpoints")
        if cur.execute("SELECT COUNT(*) FROM control.ETLExecution WHERE Status='RUNNING'").fetchone()[0]:
            raise RuntimeError("Pending batch must be resolved first")
        stats=[]
        for entity,(schema,fields) in ENTITIES.items():
            cols=",".join("["+x+"]" for x in fields.split())
            key=fields.split()[0]
            source=f"(SELECT {source_projection(entity,fields)} FROM WideWorldImporters.[{schema}].[{entity}])"
            old=f"raw.[{entity}]"
            # Binary comparison for strings preserves case and trailing spaces.
            types={r[0]:r[1] for r in cur.execute("SELECT c.name,TYPE_NAME(c.system_type_id) FROM sys.columns c WHERE c.object_id=OBJECT_ID(?)",old).fetchall()}
            def projection(alias):
                return ",".join(f"CONVERT(varbinary(max),{alias}.[{x}])" if types.get(x) in ("nvarchar","varchar","nchar","char") else f"{alias}.[{x}]" for x in fields.split())
            missing=cur.execute(f"SELECT COUNT_BIG(*) FROM {old} r WHERE BatchID=? AND NOT EXISTS(SELECT 1 FROM {source} s WHERE s.[{key}]=r.[{key}])",base).fetchone()[0]
            if missing:
                raise RuntimeError(f"{entity}: {missing} missing source keys; review required")
            # Create the temp table in the session scope, without bound parameters.
            cur.execute(f"SELECT TOP (0) s.* INTO #Delta_{entity} FROM {source} s")
            cur.execute(f"INSERT #Delta_{entity}({cols}) SELECT s.* FROM {source} s LEFT JOIN {old} r ON r.BatchID=? AND r.[{key}]=s.[{key}] WHERE r.[{key}] IS NULL OR EXISTS(SELECT {projection('s')} EXCEPT SELECT {projection('r')})",base)
            changed=cur.execute(f"SELECT COUNT_BIG(*) FROM #Delta_{entity}").fetchone()[0]
            count=cur.execute(f"SELECT COUNT_BIG(*) FROM {source} s").fetchone()[0]
            stats.append((entity,cols,key,changed,count))
            print(f"{entity}: delta={changed} source={count}",flush=True)
        total=sum(x[3] for x in stats)
        if total==0:
            conn.commit()
            print(f"NO SOURCE CHANGES: baseline={base} delta=0",flush=True)
            return
        # FULL denotes the reconstructed snapshot, not the source transfer.
        batch=cur.execute("INSERT control.ETLExecution(LoadMode,Status) OUTPUT INSERTED.BatchID VALUES ('FULL','RUNNING')").fetchone()[0]
        for entity,cols,key,changed,count in stats:
            cur.execute(f"INSERT raw.[{entity}](BatchID,ExtractedAt,{cols}) SELECT ?,r.ExtractedAt,{cols} FROM raw.[{entity}] r WHERE r.BatchID=? AND NOT EXISTS(SELECT 1 FROM #Delta_{entity} d WHERE d.[{key}]=r.[{key}])",batch,base)
            cur.execute(f"INSERT raw.[{entity}](BatchID,{cols}) SELECT ?,{cols} FROM #Delta_{entity}",batch)
            if cur.execute(f"SELECT COUNT_BIG(*) FROM raw.[{entity}] WHERE BatchID=?",batch).fetchone()[0]!=count:
                raise RuntimeError(f"{entity}: snapshot count mismatch")
            cur.execute("INSERT control.DeltaExtraction(BatchID,SourceEntity,ChangedRows,SnapshotRows) VALUES (?,?,?,?)",batch,entity,changed,count)
        cur.execute("UPDATE control.ETLExecution SET ExtractedRows=? WHERE BatchID=?",sum(x[4] for x in stats),batch)
        conn.commit()
        print(f"DELTA EXTRACTION PASSED: batch={batch} delta={total} snapshot={sum(x[4] for x in stats)}",flush=True)
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

if __name__=="__main__":
    run()
