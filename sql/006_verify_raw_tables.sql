USE SalesAnalyticsStage;
GO
SELECT t.name AS TableName, COUNT(c.column_id) AS ColumnCount
FROM sys.tables t JOIN sys.columns c ON t.object_id=c.object_id
WHERE t.schema_id=SCHEMA_ID('raw')
GROUP BY t.name ORDER BY t.name;
GO
SELECT 'Invoices' AS Entity, COUNT_BIG(*) AS SourceRows FROM WideWorldImporters.Sales.Invoices
UNION ALL SELECT 'InvoiceLines',COUNT_BIG(*) FROM WideWorldImporters.Sales.InvoiceLines
UNION ALL SELECT 'Customers',COUNT_BIG(*) FROM WideWorldImporters.Sales.Customers
UNION ALL SELECT 'StockItems',COUNT_BIG(*) FROM WideWorldImporters.Warehouse.StockItems
UNION ALL SELECT 'People',COUNT_BIG(*) FROM WideWorldImporters.Application.People
UNION ALL SELECT 'CustomerCategories',COUNT_BIG(*) FROM WideWorldImporters.Sales.CustomerCategories
UNION ALL SELECT 'Cities',COUNT_BIG(*) FROM WideWorldImporters.Application.Cities;
GO
