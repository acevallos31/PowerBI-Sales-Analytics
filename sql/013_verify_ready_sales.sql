USE SalesAnalyticsStage;
GO
DECLARE @BatchID bigint=1;
SELECT BatchID,COUNT_BIG(*) AS ReadyLines,COUNT(DISTINCT InvoiceID) AS Invoices,SUM(NetAmount) AS NetSales,SUM(TaxAmount) AS Taxes,SUM(TotalAmount) AS TotalSales,SUM(LineProfit) AS Profit
FROM ready.Sales WHERE BatchID=@BatchID GROUP BY BatchID;
SELECT TOP (20) InvoiceLineID,InvoiceDate,CustomerName,StockItemName,Quantity,NetAmount,TaxAmount,TotalAmount,LineProfit
FROM ready.Sales WHERE BatchID=@BatchID ORDER BY InvoiceLineID;
GO
