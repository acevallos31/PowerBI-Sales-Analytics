"""Export a consistent analytical snapshot using a restricted SQL login."""
import csv
import os
import json
import hashlib
import tempfile
from pathlib import Path
from decimal import Decimal
import pyodbc

TABLES=("DimFecha","DimCliente","DimProducto","DimVendedor","FactVentas")
FLAT="""SELECT f.*, d.Fecha,d.Anio,d.Mes,d.Trimestre,d.Dia,
 c.CustomerID,c.Cliente,c.CategoriaID,c.Categoria,c.CiudadID,c.Ciudad,
 p.StockItemID,p.Producto,p.Marca,v.SalespersonID,v.Vendedor
 FROM dw.FactVentas f JOIN dw.DimFecha d ON d.FechaKey=f.FechaKey
 JOIN dw.DimCliente c ON c.ClienteKey=f.ClienteKey
 JOIN dw.DimProducto p ON p.ProductoKey=f.ProductoKey
 JOIN dw.DimVendedor v ON v.VendedorKey=f.VendedorKey
 ORDER BY f.InvoiceLineID"""

def run():
    password=os.environ["POWERBI_READER_PASSWORD"].replace("}","}}")
    out=Path("/exports")
    conn=pyodbc.connect("DRIVER={ODBC Driver 18 for SQL Server};SERVER=sqlserver,1433;DATABASE=SalesAnalyticsDW;UID=powerbi_reader;PWD={"+password+"};Encrypt=yes;TrustServerCertificate=yes;",autocommit=False)
    try:
        cur=conn.cursor()
        cur.execute("SET TRANSACTION ISOLATION LEVEL SERIALIZABLE")
        expected=cur.execute("SELECT COUNT_BIG(*), SUM(VentaNeta), SUM(Impuesto), SUM(VentaTotal), SUM(Utilidad) FROM dw.FactVentas").fetchone()
        manifest={}
        with tempfile.TemporaryDirectory(dir=out) as tmp:
            folder=Path(tmp)
            for name,query in [(t,"SELECT * FROM dw."+t+" ORDER BY 1") for t in TABLES]+[("SalesAnalytics",FLAT)]:
                cur.execute(query)
                headers=[d[0] for d in cur.description]
                count=0
                totals=[Decimal(0)]*4
                indexes=[headers.index(k) for k in ("VentaNeta","Impuesto","VentaTotal","Utilidad")] if name in ("FactVentas","SalesAnalytics") else []
                path=folder/(name+".csv")
                with path.open("w",encoding="utf-8-sig",newline="") as stream:
                    writer=csv.writer(stream)
                    writer.writerow(headers)
                    while True:
                        rows=cur.fetchmany(5000)
                        if not rows:
                            break
                        writer.writerows(rows)
                        count+=len(rows)
                        if indexes:
                            for row in rows:
                                for i,j in enumerate(indexes):
                                    totals[i]+=row[j]
                if indexes and (count!=expected[0] or totals!=list(expected[1:])):
                    raise RuntimeError("Financial reconciliation failed: "+name)
                if not indexes and count!=cur.execute("SELECT COUNT_BIG(*) FROM dw."+name).fetchone()[0]:
                    raise RuntimeError("Dimension count mismatch: "+name)
                with path.open("rb") as stream:
                    digest=hashlib.file_digest(stream,"sha256").hexdigest()
                manifest[path.name]={"rows":count,"sha256":digest}
                print(f"{path.name}: rows={count}",flush=True)
            conn.commit()
            manifest["financial_totals"]={k:str(v) for k,v in zip(("net_sales","tax","total_sales","profit"),expected[1:])}
            (folder/"manifest.json").write_text(json.dumps(manifest,indent=2),encoding="utf-8")
            # Publish manifest last; do not treat partially copied files as a validated set.
            (out/"manifest.json").unlink(missing_ok=True)
            for path in folder.glob("*.csv"):
                path.replace(out/path.name)
            (folder/"manifest.json").replace(out/"manifest.json")
        print("CSV EXPORT PASSED",flush=True)
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

if __name__=="__main__":
    run()
