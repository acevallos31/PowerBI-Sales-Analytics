USE SalesAnalyticsStage;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @BatchID bigint = $(BatchID), @LockResult int, @Expected bigint, @Actual bigint;
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC @LockResult=sp_getapplock @Resource=N'SalesAnalyticsETL', @LockMode='Exclusive', @LockOwner='Transaction', @LockTimeout=0;
 IF @LockResult<0 THROW 51000,'ETL lock unavailable',1;
 IF NOT EXISTS (SELECT 1 FROM control.ETLExecution WHERE BatchID=@BatchID AND Status='RUNNING' AND LoadMode='FULL' AND AcceptedRows IS NOT NULL AND RejectedRows=0 AND ExtractedRows=AcceptedRows)
 THROW 51001,'Expected validated full batch without rejects',1;
 SELECT @Expected=COUNT_BIG(*) FROM clean.InvoiceLines WHERE BatchID=@BatchID;
 IF @Expected=0 THROW 51002,'Empty clean invoice lines',1;
 DELETE FROM ready.Sales WHERE BatchID=@BatchID;
 INSERT ready.Sales (BatchID,InvoiceLineID,InvoiceID,InvoiceDate,CustomerID,CustomerName,CustomerCategoryID,CustomerCategoryName,CityID,CityName,StockItemID,StockItemName,Brand,SalespersonID,SalespersonName,IsCreditNote,Quantity,UnitPrice,NetAmount,TaxAmount,TotalAmount,LineProfit)
 SELECT l.BatchID,l.InvoiceLineID,i.InvoiceID,i.InvoiceDate,c.CustomerID,c.CustomerName,cc.CustomerCategoryID,cc.CustomerCategoryName,ci.CityID,ci.CityName,p.StockItemID,p.StockItemName,p.Brand,pe.PersonID,pe.FullName,i.IsCreditNote,l.Quantity,l.UnitPrice,CAST(l.ExtendedPrice AS decimal(20,2))-l.TaxAmount,l.TaxAmount,l.ExtendedPrice,l.LineProfit
 FROM clean.InvoiceLines l
 JOIN clean.Invoices i ON i.BatchID=l.BatchID AND i.InvoiceID=l.InvoiceID
 JOIN clean.Customers c ON c.BatchID=i.BatchID AND c.CustomerID=i.CustomerID
 JOIN clean.CustomerCategories cc ON cc.BatchID=c.BatchID AND cc.CustomerCategoryID=c.CustomerCategoryID
 JOIN clean.Cities ci ON ci.BatchID=c.BatchID AND ci.CityID=c.DeliveryCityID
 JOIN clean.StockItems p ON p.BatchID=l.BatchID AND p.StockItemID=l.StockItemID
 JOIN clean.People pe ON pe.BatchID=i.BatchID AND pe.PersonID=i.SalespersonPersonID
 WHERE l.BatchID=@BatchID;
 SELECT @Actual=COUNT_BIG(*) FROM ready.Sales WHERE BatchID=@BatchID;
 IF @Actual<>@Expected THROW 51003,'READY row count mismatch',1;
 IF EXISTS (SELECT InvoiceLineID,Quantity,ExtendedPrice,TaxAmount,LineProfit FROM clean.InvoiceLines WHERE BatchID=@BatchID EXCEPT SELECT InvoiceLineID,Quantity,TotalAmount,TaxAmount,LineProfit FROM ready.Sales WHERE BatchID=@BatchID)
 THROW 51004,'READY monetary reconciliation failed',1;
 COMMIT;
 SELECT @BatchID AS BatchID,@Expected AS CleanLines,@Actual AS ReadyLines;
 PRINT 'READY INTEGRATION PASSED';
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
