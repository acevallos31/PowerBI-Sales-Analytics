USE SalesAnalyticsStage;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @BatchID bigint=$(BatchID), @Lock int, @Expected bigint, @First date, @Last date;
BEGIN TRY
 BEGIN TRAN;
 EXEC @Lock=sp_getapplock @Resource=N'SalesAnalyticsETL',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0;
 IF @Lock<0 THROW 51100,'ETL lock unavailable',1;
 IF EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID=@BatchID AND Status='SUCCEEDED')
 BEGIN
  COMMIT;
  PRINT 'Batch already completed; no changes made';
  RETURN;
 END;
 IF NOT EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID=@BatchID AND Status='RUNNING' AND LoadMode='FULL' AND AcceptedRows=ExtractedRows AND RejectedRows=0)
 THROW 51101,'Expected validated FULL batch',1;
 IF NOT EXISTS(SELECT 1 FROM control.ETLExecution WHERE Status='SUCCEEDED' AND BatchID<@BatchID)
 THROW 51102,'Initial load must be completed first',1;
 IF EXISTS(SELECT 1 FROM control.ETLExecution WHERE Status='SUCCEEDED' AND BatchID>@BatchID)
 THROW 51107,'Stale snapshot',1;
 SELECT @Expected=COUNT_BIG(*) FROM clean.InvoiceLines WHERE BatchID=@BatchID;
 IF @Expected=0 OR @Expected<>(SELECT COUNT_BIG(*) FROM ready.Sales WHERE BatchID=@BatchID)
 THROW 51103,'READY count mismatch',1;
 IF EXISTS(SELECT InvoiceLineID,Quantity,ExtendedPrice,TaxAmount,LineProfit FROM clean.InvoiceLines WHERE BatchID=@BatchID EXCEPT SELECT InvoiceLineID,Quantity,TotalAmount,TaxAmount,LineProfit FROM ready.Sales WHERE BatchID=@BatchID)
 THROW 51104,'READY reconciliation failed',1;
 SELECT @First=DATEFROMPARTS(YEAR(MIN(InvoiceDate)),1,1),@Last=DATEFROMPARTS(YEAR(MAX(InvoiceDate)),12,31) FROM ready.Sales WHERE BatchID=@BatchID;
 ;WITH Dates AS (SELECT @First AS Fecha UNION ALL SELECT DATEADD(day,1,Fecha) FROM Dates WHERE Fecha<@Last)
 INSERT SalesAnalyticsDW.dw.DimFecha(FechaKey,Fecha,Anio,Mes,Trimestre,Dia)
 SELECT CONVERT(int,CONVERT(char(8),Fecha,112)),Fecha,YEAR(Fecha),MONTH(Fecha),DATEPART(quarter,Fecha),DAY(Fecha)
 FROM Dates d WHERE NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.DimFecha x WHERE x.Fecha=d.Fecha) OPTION(MAXRECURSION 0);
 UPDATE d SET Cliente=r.CustomerName,CategoriaID=r.CustomerCategoryID,Categoria=r.CustomerCategoryName,CiudadID=r.CityID,Ciudad=r.CityName
 FROM SalesAnalyticsDW.dw.DimCliente d JOIN (SELECT DISTINCT CustomerID,CustomerName,CustomerCategoryID,CustomerCategoryName,CityID,CityName FROM ready.Sales WHERE BatchID=@BatchID) r ON d.CustomerID=r.CustomerID
 WHERE EXISTS(SELECT d.Cliente,d.CategoriaID,d.Categoria,d.CiudadID,d.Ciudad EXCEPT SELECT r.CustomerName,r.CustomerCategoryID,r.CustomerCategoryName,r.CityID,r.CityName);
 UPDATE d SET Producto=r.StockItemName,Marca=r.Brand FROM SalesAnalyticsDW.dw.DimProducto d JOIN (SELECT DISTINCT StockItemID,StockItemName,Brand FROM ready.Sales WHERE BatchID=@BatchID) r ON d.StockItemID=r.StockItemID WHERE EXISTS(SELECT d.Producto,d.Marca EXCEPT SELECT r.StockItemName,r.Brand);
 UPDATE d SET Vendedor=r.SalespersonName FROM SalesAnalyticsDW.dw.DimVendedor d JOIN (SELECT DISTINCT SalespersonID,SalespersonName FROM ready.Sales WHERE BatchID=@BatchID) r ON d.SalespersonID=r.SalespersonID WHERE d.Vendedor<>r.SalespersonName;
 INSERT SalesAnalyticsDW.dw.DimCliente(CustomerID,Cliente,CategoriaID,Categoria,CiudadID,Ciudad)
 SELECT DISTINCT CustomerID,CustomerName,CustomerCategoryID,CustomerCategoryName,CityID,CityName FROM ready.Sales r WHERE BatchID=@BatchID AND NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.DimCliente d WHERE d.CustomerID=r.CustomerID);
 INSERT SalesAnalyticsDW.dw.DimProducto(StockItemID,Producto,Marca)
 SELECT DISTINCT StockItemID,StockItemName,Brand FROM ready.Sales r WHERE BatchID=@BatchID AND NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.DimProducto d WHERE d.StockItemID=r.StockItemID);
 INSERT SalesAnalyticsDW.dw.DimVendedor(SalespersonID,Vendedor)
 SELECT DISTINCT SalespersonID,SalespersonName FROM ready.Sales r WHERE BatchID=@BatchID AND NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.DimVendedor d WHERE d.SalespersonID=r.SalespersonID);
 SELECT r.InvoiceLineID,r.InvoiceID,f.FechaKey,c.ClienteKey,p.ProductoKey,v.VendedorKey,r.IsCreditNote AS EsNotaCredito,r.Quantity AS Cantidad,r.UnitPrice AS PrecioUnitario,r.NetAmount AS VentaNeta,r.TaxAmount AS Impuesto,r.TotalAmount AS VentaTotal,r.LineProfit AS Utilidad
 INTO #Desired
 FROM ready.Sales r JOIN SalesAnalyticsDW.dw.DimFecha f ON f.Fecha=r.InvoiceDate
 JOIN SalesAnalyticsDW.dw.DimCliente c ON c.CustomerID=r.CustomerID
 JOIN SalesAnalyticsDW.dw.DimProducto p ON p.StockItemID=r.StockItemID
 JOIN SalesAnalyticsDW.dw.DimVendedor v ON v.SalespersonID=r.SalespersonID WHERE r.BatchID=@BatchID;
 CREATE UNIQUE CLUSTERED INDEX IX_Desired ON #Desired(InvoiceLineID);
 IF @Expected<>(SELECT COUNT_BIG(*) FROM #Desired) THROW 51105,'Dimension resolution mismatch',1;
 DECLARE @Inserted bigint,@Updated bigint,@Deleted bigint;
 UPDATE f SET InvoiceID=d.InvoiceID,FechaKey=d.FechaKey,ClienteKey=d.ClienteKey,ProductoKey=d.ProductoKey,VendedorKey=d.VendedorKey,BatchID=@BatchID,EsNotaCredito=d.EsNotaCredito,Cantidad=d.Cantidad,PrecioUnitario=d.PrecioUnitario,VentaNeta=d.VentaNeta,Impuesto=d.Impuesto,VentaTotal=d.VentaTotal,Utilidad=d.Utilidad
 FROM SalesAnalyticsDW.dw.FactVentas f JOIN #Desired d ON f.InvoiceLineID=d.InvoiceLineID
 WHERE EXISTS(SELECT f.InvoiceID,f.FechaKey,f.ClienteKey,f.ProductoKey,f.VendedorKey,f.EsNotaCredito,f.Cantidad,f.PrecioUnitario,f.VentaNeta,f.Impuesto,f.VentaTotal,f.Utilidad EXCEPT SELECT d.InvoiceID,d.FechaKey,d.ClienteKey,d.ProductoKey,d.VendedorKey,d.EsNotaCredito,d.Cantidad,d.PrecioUnitario,d.VentaNeta,d.Impuesto,d.VentaTotal,d.Utilidad);
 SET @Updated=@@ROWCOUNT;
 INSERT SalesAnalyticsDW.dw.FactVentas(InvoiceLineID,InvoiceID,FechaKey,ClienteKey,ProductoKey,VendedorKey,BatchID,EsNotaCredito,Cantidad,PrecioUnitario,VentaNeta,Impuesto,VentaTotal,Utilidad)
 SELECT d.InvoiceLineID,d.InvoiceID,d.FechaKey,d.ClienteKey,d.ProductoKey,d.VendedorKey,@BatchID,d.EsNotaCredito,d.Cantidad,d.PrecioUnitario,d.VentaNeta,d.Impuesto,d.VentaTotal,d.Utilidad FROM #Desired d WHERE NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.FactVentas f WHERE f.InvoiceLineID=d.InvoiceLineID);
 SET @Inserted=@@ROWCOUNT;
 -- Do not silently propagate deletions: require explicit review.
 SELECT @Deleted=COUNT_BIG(*) FROM SalesAnalyticsDW.dw.FactVentas f WHERE NOT EXISTS(SELECT 1 FROM #Desired d WHERE d.InvoiceLineID=f.InvoiceLineID);
 IF @Deleted>0 THROW 51108,'Source deletions detected; review required',1;
 IF @Expected<>(SELECT COUNT_BIG(*) FROM SalesAnalyticsDW.dw.FactVentas) THROW 51109,'DW count mismatch',1;
 IF EXISTS(SELECT * FROM #Desired EXCEPT SELECT InvoiceLineID,InvoiceID,FechaKey,ClienteKey,ProductoKey,VendedorKey,EsNotaCredito,Cantidad,PrecioUnitario,VentaNeta,Impuesto,VentaTotal,Utilidad FROM SalesAnalyticsDW.dw.FactVentas) THROW 51110,'DW value mismatch',1;
 DECLARE @Marks TABLE(Entity nvarchar(128),Stamp datetime2(7),SourceKey bigint);
 INSERT @Marks SELECT 'Invoices',LastEditedWhen,InvoiceID FROM (SELECT TOP(1) LastEditedWhen,InvoiceID FROM raw.Invoices WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,InvoiceID DESC)x
 UNION ALL SELECT 'InvoiceLines',LastEditedWhen,InvoiceLineID FROM (SELECT TOP(1) LastEditedWhen,InvoiceLineID FROM raw.InvoiceLines WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,InvoiceLineID DESC)x
 UNION ALL SELECT 'Customers',LastEditedWhen,CustomerID FROM (SELECT TOP(1) LastEditedWhen,CustomerID FROM raw.Customers WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,CustomerID DESC)x
 UNION ALL SELECT 'StockItems',LastEditedWhen,StockItemID FROM (SELECT TOP(1) LastEditedWhen,StockItemID FROM raw.StockItems WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,StockItemID DESC)x
 UNION ALL SELECT 'People',LastEditedWhen,PersonID FROM (SELECT TOP(1) LastEditedWhen,PersonID FROM raw.People WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,PersonID DESC)x
 UNION ALL SELECT 'CustomerCategories',LastEditedWhen,CustomerCategoryID FROM (SELECT TOP(1) LastEditedWhen,CustomerCategoryID FROM raw.CustomerCategories WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,CustomerCategoryID DESC)x
 UNION ALL SELECT 'Cities',LastEditedWhen,CityID FROM (SELECT TOP(1) LastEditedWhen,CityID FROM raw.Cities WHERE BatchID=@BatchID ORDER BY LastEditedWhen DESC,CityID DESC)x;
 UPDATE c SET LastModifiedAt=m.Stamp,LastSourceKey=m.SourceKey,LastBatchID=@BatchID,UpdatedAt=SYSUTCDATETIME() FROM control.ETLCheckpoint c JOIN @Marks m ON m.Entity=c.SourceEntity;
 INSERT control.ETLCheckpoint(SourceEntity,LastModifiedAt,LastSourceKey,LastBatchID) SELECT Entity,Stamp,SourceKey,@BatchID FROM @Marks m WHERE NOT EXISTS(SELECT 1 FROM control.ETLCheckpoint c WHERE c.SourceEntity=m.Entity);
 UPDATE control.ETLExecution SET Status='SUCCEEDED',LoadedRows=@Inserted+@Updated,FinishedAt=SYSUTCDATETIME(),ErrorMessage=NULL WHERE BatchID=@BatchID;
 COMMIT;
 SELECT @BatchID AS BatchID,@Inserted AS InsertedRows,@Updated AS UpdatedRows,@Deleted AS MissingSourceRows,@Expected AS TotalFacts;
 PRINT 'DIFFERENTIAL DW LOAD PASSED';
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
