"""Validate full RAW batches with pandas; retain exact SQL numeric and timestamp values."""
import argparse
import pandas as pd
from extract import connect, ENTITIES

TEXT = {"InvoiceLines":["Description"],"Customers":["CustomerName"],"StockItems":["StockItemName","Brand"],"People":["FullName"],"CustomerCategories":["CustomerCategoryName"],"Cities":["CityName"]}
REFS = {"Customers":[("CustomerCategoryID","CustomerCategories"),("DeliveryCityID","Cities")],"Invoices":[("CustomerID","Customers"),("SalespersonPersonID","People")],"InvoiceLines":[("InvoiceID","Invoices"),("StockItemID","StockItems")]}
ORDER = ["Cities","CustomerCategories","People","StockItems","Customers","Invoices","InvoiceLines"]

def transform(batch):
    conn=connect()
    try:
        cur=conn.cursor()
        cur.execute("SET NOCOUNT ON; SET XACT_ABORT ON;")
        cur.execute("DECLARE @r int; EXEC @r=sp_getapplock @Resource=N'SalesAnalyticsETL', @LockMode='Exclusive', @LockOwner='Session', @LockTimeout=0; SELECT @r;")
        if cur.fetchone()[0]<0:
            raise RuntimeError("ETL lock unavailable")
        row=cur.execute("SELECT Status,LoadMode,ExtractedRows FROM control.ETLExecution WHERE BatchID=?",batch).fetchone()
        if not row or row[0]!="RUNNING" or row[1]!="FULL" or row[2] is None:
            raise RuntimeError("Expected extracted RUNNING FULL batch")
        expected=int(row[2])
        cur.execute("DELETE control.DataQualityLog WHERE BatchID=?",batch)
        cur.execute("DELETE quarantine.RejectedRecords WHERE BatchID=?",batch)
        valid_keys={}
        accepted=rejected=total=0
        for entity in ORDER:
            fields=ENTITIES[entity][1].split()
            key=fields[0]
            columns=[x for x in fields if x!="LastEditedWhen"]
            projection=",".join("["+x+"]" for x in columns)
            cur.execute(f"SELECT {projection} FROM raw.[{entity}] WHERE BatchID=?",batch)
            df=pd.DataFrame.from_records([tuple(r) for r in cur.fetchall()],columns=columns,coerce_float=False)
            bad=pd.Series(False,index=df.index)
            rules={"required_fields":df[[x for x in columns if x!="Brand"]].isna().any(axis=1),"duplicate_key":df[key].duplicated(keep=False)}
            for col in TEXT.get(entity,[]):
                if col!="Brand":
                    rules["nonblank_"+col]=df[col].astype("string").str.strip().eq("").fillna(False)
            for col,parent in REFS.get(entity,[]):
                rules["reference_"+col]=~df[col].isin(valid_keys[parent])
            if entity=="InvoiceLines":
                rules["amount_consistency"]=pd.Series([False if any(pd.isna(x) for x in (q,p,t,e)) else abs(q*p+t-e)>__import__("decimal").Decimal("0.01") for q,p,t,e in zip(df.Quantity,df.UnitPrice,df.TaxAmount,df.ExtendedPrice)],index=df.index,dtype=bool)
            for rule,mask in rules.items():
                mask=mask.fillna(False)
                cur.execute("INSERT control.DataQualityLog(BatchID,RuleName,SourceEntity,CheckedRows,FailedRows) VALUES (?,?,?,?,?)",batch,rule,entity,len(df),int(mask.sum()))
                for k in df.loc[mask,key]:
                    cur.execute("INSERT quarantine.RejectedRecords(BatchID,SourceEntity,SourceKey,RuleName,Reason) VALUES (?,?,?,?,?)",batch,entity,str(k),rule,"Validation failed")
                bad |= mask
            valid_keys[entity]=set(df.loc[~bad,key].tolist())
            cur.execute(f"DELETE clean.[{entity}] WHERE BatchID=?",batch)
            # Keep decimals and datetime2(7) in SQL, only trim selected strings.
            cols=",".join("["+x+"]" for x in fields)
            expr=",".join("TRIM(r.["+x+"])" if x in TEXT.get(entity,[]) else "r.["+x+"]" for x in fields)
            cur.execute(f"INSERT clean.[{entity}](BatchID,ExtractedAt,{cols}) SELECT r.BatchID,r.ExtractedAt,{expr} FROM raw.[{entity}] r WHERE r.BatchID=? AND NOT EXISTS (SELECT 1 FROM quarantine.RejectedRecords q WHERE q.BatchID=r.BatchID AND q.SourceEntity=? AND q.SourceKey=CONVERT(nvarchar(128),r.[{key}]))",batch,entity)
            actual=int(cur.execute(f"SELECT COUNT_BIG(*) FROM clean.[{entity}] WHERE BatchID=?",batch).fetchone()[0])
            if actual!=int((~bad).sum()):
                raise RuntimeError(f"Clean reconciliation failed: {entity}")
            total+=len(df); accepted+=actual; rejected+=int(bad.sum())
            print(f"{entity}: raw={len(df)} clean={actual} rejected={int(bad.sum())}",flush=True)
        if total!=expected or total!=accepted+rejected:
            raise RuntimeError("Batch reconciliation failed")
        cur.execute("UPDATE control.ETLExecution SET AcceptedRows=?,RejectedRows=? WHERE BatchID=?",accepted,rejected,batch)
        conn.commit()
        print(f"CLEAN TRANSFORM PASSED: batch={batch} accepted={accepted} rejected={rejected}")
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--batch",type=int,required=True)
    transform(parser.parse_args().batch)
