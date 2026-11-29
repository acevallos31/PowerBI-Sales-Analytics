"""Extract a consistent source snapshot into batch-scoped RAW tables."""
import os
import pyodbc

ENTITIES = {
    "Invoices": ("Sales", "InvoiceID CustomerID SalespersonPersonID InvoiceDate IsCreditNote LastEditedWhen"),
    "InvoiceLines": ("Sales", "InvoiceLineID InvoiceID StockItemID Description Quantity UnitPrice TaxRate TaxAmount LineProfit ExtendedPrice LastEditedWhen"),
    "Customers": ("Sales", "CustomerID CustomerName CustomerCategoryID DeliveryCityID LastEditedWhen"),
    "StockItems": ("Warehouse", "StockItemID StockItemName Brand LastEditedWhen"),
    "People": ("Application", "PersonID FullName IsSalesperson LastEditedWhen"),
    "CustomerCategories": ("Sales", "CustomerCategoryID CustomerCategoryName LastEditedWhen"),
    "Cities": ("Application", "CityID CityName StateProvinceID LastEditedWhen"),
}

# Temporal dimensions expose ValidFrom, not LastEditedWhen.
# Preserve the source timestamp in SQL without converting its precision.
TEMPORAL_ENTITIES = {"Customers", "StockItems", "People", "CustomerCategories", "Cities"}

def source_projection(entity, fields):
    return ",".join(
        "[ValidFrom] AS [LastEditedWhen]"
        if field == "LastEditedWhen" and entity in TEMPORAL_ENTITIES
        else "[" + field + "]"
        for field in fields.split()
    )

def connect():
    password = os.environ["SQL_PASSWORD"].replace("}", "}}")
    return pyodbc.connect(
        "DRIVER={ODBC Driver 18 for SQL Server};SERVER=sqlserver,1433;"
        "DATABASE=SalesAnalyticsStage;UID=sa;PWD={" + password + "};"
        "Encrypt=yes;TrustServerCertificate=yes;",
        timeout=30, autocommit=False
    )

def extract():
    conn = connect()
    batch = None
    try:
        cur = conn.cursor()
        cur.execute("SET NOCOUNT ON; SET XACT_ABORT ON;")
        cur.execute("DECLARE @r int; EXEC @r=sp_getapplock @Resource=N'SalesAnalyticsETL', @LockMode='Exclusive', @LockOwner='Session', @LockTimeout=0; SELECT @r;")
        if cur.fetchone()[0] < 0:
            raise RuntimeError("Another ETL execution holds the lock")
        # Check source and target projections before creating a batch.
        for entity, (schema, fields) in ENTITIES.items():
            cols = ",".join("[" + x + "]" for x in fields.split())
            cur.execute(f"SELECT TOP (0) {source_projection(entity, fields)} FROM WideWorldImporters.[{schema}].[{entity}]")
            cur.execute(f"SELECT TOP (0) BatchID,{cols} FROM raw.[{entity}]")
        cur.execute("INSERT control.ETLExecution(LoadMode,Status) OUTPUT INSERTED.BatchID VALUES ('FULL','RUNNING')")
        batch = int(cur.fetchone()[0])
        conn.commit()
        print(f"Batch {batch}: starting RAW extraction", flush=True)
        # SERIALIZABLE holds read locks until the batch commits.
        # Timestamp values and decimal values stay in SQL Server to avoid
        # Python float conversion and datetime precision loss.
        cur.execute("SET TRANSACTION ISOLATION LEVEL SERIALIZABLE")
        total = 0
        for entity, (schema, fields) in ENTITIES.items():
            cols = ",".join("[" + x + "]" for x in fields.split())
            source = f"WideWorldImporters.[{schema}].[{entity}]"
            target = f"raw.[{entity}]"
            expected = cur.execute(f"SELECT COUNT_BIG(*) FROM {source}").fetchone()[0]
            cur.execute(f"INSERT {target}(BatchID,{cols}) SELECT ?,{source_projection(entity, fields)} FROM {source}", batch)
            actual = cur.execute(f"SELECT COUNT_BIG(*) FROM {target} WHERE BatchID=?", batch).fetchone()[0]
            if actual != expected:
                raise RuntimeError(f"Count mismatch for {entity}")
            total += actual
            print(f"{entity}: source={expected} raw={actual}", flush=True)
        cur.execute("UPDATE control.ETLExecution SET ExtractedRows=? WHERE BatchID=?", total, batch)
        conn.commit()
        print(f"RAW EXTRACTION PASSED: batch={batch} total={total}", flush=True)
        print("Batch remains RUNNING until warehouse load completes.", flush=True)
    except Exception as exc:
        conn.rollback()
        if batch is not None:
            conn.cursor().execute("UPDATE control.ETLExecution SET Status='FAILED', FinishedAt=SYSUTCDATETIME(), ErrorMessage=? WHERE BatchID=?", type(exc).__name__, batch)
            conn.commit()
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    extract()
