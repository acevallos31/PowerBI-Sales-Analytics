USE SalesAnalyticsStage;
GO
DECLARE @BatchID bigint = 1;
SELECT BatchID, LoadMode, Status, ExtractedRows, AcceptedRows, RejectedRows, LoadedRows
FROM control.ETLExecution WHERE BatchID=@BatchID;
SELECT SourceEntity, RuleName, CheckedRows, FailedRows
FROM control.DataQualityLog WHERE BatchID=@BatchID
ORDER BY SourceEntity, RuleName;
SELECT SourceEntity, RuleName, COUNT_BIG(*) AS RejectionIncidents
FROM quarantine.RejectedRecords WHERE BatchID=@BatchID
GROUP BY SourceEntity, RuleName;
SELECT 'Invoices' AS Entity,COUNT_BIG(*) AS CleanRows FROM clean.Invoices WHERE BatchID=@BatchID
UNION ALL SELECT 'InvoiceLines',COUNT_BIG(*) FROM clean.InvoiceLines WHERE BatchID=@BatchID
UNION ALL SELECT 'Customers',COUNT_BIG(*) FROM clean.Customers WHERE BatchID=@BatchID
UNION ALL SELECT 'StockItems',COUNT_BIG(*) FROM clean.StockItems WHERE BatchID=@BatchID
UNION ALL SELECT 'People',COUNT_BIG(*) FROM clean.People WHERE BatchID=@BatchID
UNION ALL SELECT 'CustomerCategories',COUNT_BIG(*) FROM clean.CustomerCategories WHERE BatchID=@BatchID
UNION ALL SELECT 'Cities',COUNT_BIG(*) FROM clean.Cities WHERE BatchID=@BatchID;
GO
