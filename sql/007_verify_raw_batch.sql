USE SalesAnalyticsStage;
GO
DECLARE @BatchID bigint = (SELECT MAX(BatchID) FROM control.ETLExecution WHERE ExtractedRows IS NOT NULL);
SELECT BatchID,LoadMode,Status,StartedAt,ExtractedRows,AcceptedRows,RejectedRows,LoadedRows
FROM control.ETLExecution WHERE BatchID=@BatchID;
SELECT 'Invoices' AS Entity,COUNT_BIG(*) AS RawRows FROM raw.Invoices WHERE BatchID=@BatchID
UNION ALL SELECT 'InvoiceLines',COUNT_BIG(*) FROM raw.InvoiceLines WHERE BatchID=@BatchID
UNION ALL SELECT 'Customers',COUNT_BIG(*) FROM raw.Customers WHERE BatchID=@BatchID
UNION ALL SELECT 'StockItems',COUNT_BIG(*) FROM raw.StockItems WHERE BatchID=@BatchID
UNION ALL SELECT 'People',COUNT_BIG(*) FROM raw.People WHERE BatchID=@BatchID
UNION ALL SELECT 'CustomerCategories',COUNT_BIG(*) FROM raw.CustomerCategories WHERE BatchID=@BatchID
UNION ALL SELECT 'Cities',COUNT_BIG(*) FROM raw.Cities WHERE BatchID=@BatchID;
GO
