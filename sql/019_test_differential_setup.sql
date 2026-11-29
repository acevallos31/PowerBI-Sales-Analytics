USE SalesAnalyticsStage;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT<>0 THROW 51200,'Expected independent test session',1;
BEGIN TRANSACTION;
DECLARE @Lock int;
EXEC @Lock=sp_getapplock @Resource=N'SalesAnalyticsETL',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0;
IF @Lock<0 THROW 51201,'ETL lock unavailable',1;
IF NOT EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID=2 AND Status='SUCCEEDED' AND LoadMode='FULL')
 OR EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID>2)
 OR (SELECT COUNT_BIG(*) FROM SalesAnalyticsDW.dw.FactVentas)<>228265
 THROW 51202,'Test requires validated baseline at batch 2',1;
-- Reuse a completed snapshot only inside an uncommitted test transaction.
-- The actual load script is executed in this same SQL connection.
SELECT * INTO #BeforeFact FROM SalesAnalyticsDW.dw.FactVentas;
SELECT * INTO #BeforeClient FROM SalesAnalyticsDW.dw.DimCliente;
SELECT * INTO #BeforeCheckpoint FROM control.ETLCheckpoint;
SELECT * INTO #BeforeBatch FROM control.ETLExecution WHERE BatchID=2;
DECLARE @Line int,@NewLine int,@Customer int;
SELECT TOP(1) @Line=InvoiceLineID,@Customer=CustomerID FROM ready.Sales WHERE BatchID=2 AND IsCreditNote=0 ORDER BY InvoiceLineID;
SELECT @NewLine=MAX(InvoiceLineID)+1 FROM ready.Sales WHERE BatchID=2;
IF @Line IS NULL OR @NewLine IS NULL THROW 51203,'Missing test fixture',1;
SELECT @Line AS ExistingLine,@NewLine AS NewLine,@Customer AS CustomerID INTO #TestKeys;
UPDATE control.ETLExecution SET Status='RUNNING',FinishedAt=NULL,LoadedRows=NULL WHERE BatchID=2;
-- Synthetic new line uses a duplicate of a valid commercial line with a new key.
INSERT clean.InvoiceLines(BatchID,ExtractedAt,InvoiceLineID,InvoiceID,StockItemID,Description,Quantity,UnitPrice,TaxRate,TaxAmount,LineProfit,ExtendedPrice,LastEditedWhen)
SELECT BatchID,ExtractedAt,@NewLine,InvoiceID,StockItemID,Description,Quantity,UnitPrice,TaxRate,TaxAmount,LineProfit,ExtendedPrice,LastEditedWhen
FROM clean.InvoiceLines WHERE BatchID=2 AND InvoiceLineID=@Line;
INSERT ready.Sales(BatchID,InvoiceLineID,InvoiceID,InvoiceDate,CustomerID,CustomerName,CustomerCategoryID,CustomerCategoryName,CityID,CityName,StockItemID,StockItemName,Brand,SalespersonID,SalespersonName,IsCreditNote,Quantity,UnitPrice,NetAmount,TaxAmount,TotalAmount,LineProfit)
SELECT BatchID,@NewLine,InvoiceID,InvoiceDate,CustomerID,CustomerName,CustomerCategoryID,CustomerCategoryName,CityID,CityName,StockItemID,StockItemName,Brand,SalespersonID,SalespersonName,IsCreditNote,Quantity,UnitPrice,NetAmount,TaxAmount,TotalAmount,LineProfit
FROM ready.Sales WHERE BatchID=2 AND InvoiceLineID=@Line;
-- Change only profit on an existing line, preserving monetary reconciliation.
UPDATE clean.InvoiceLines SET LineProfit=LineProfit+1 WHERE BatchID=2 AND InvoiceLineID=@Line;
UPDATE ready.Sales SET LineProfit=LineProfit+1 WHERE BatchID=2 AND InvoiceLineID=@Line;
UPDATE ready.Sales SET CustomerName=N'QA Synthetic Customer' WHERE BatchID=2 AND CustomerID=@Customer;
UPDATE clean.Customers SET CustomerName=N'QA Synthetic Customer' WHERE BatchID=2 AND CustomerID=@Customer;
PRINT 'TEST FIXTURE PREPARED - UNCOMMITTED';
GO
