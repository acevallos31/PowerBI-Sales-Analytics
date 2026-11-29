USE WideWorldImporters;
GO
SET NOCOUNT ON;
SELECT 'Sales.Invoices' AS TableName, COUNT_BIG(*) AS RecordCount FROM Sales.Invoices
UNION ALL SELECT 'Sales.InvoiceLines', COUNT_BIG(*) FROM Sales.InvoiceLines
UNION ALL SELECT 'Sales.Customers', COUNT_BIG(*) FROM Sales.Customers
UNION ALL SELECT 'Warehouse.StockItems', COUNT_BIG(*) FROM Warehouse.StockItems
UNION ALL SELECT 'Application.People', COUNT_BIG(*) FROM Application.People;
SELECT MIN(InvoiceDate) AS FirstInvoiceDate, MAX(InvoiceDate) AS LastInvoiceDate FROM Sales.Invoices;
SELECT TABLE_SCHEMA,TABLE_NAME,COLUMN_NAME,DATA_TYPE,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE (TABLE_SCHEMA='Sales' AND TABLE_NAME IN ('Invoices','InvoiceLines','Customers'))
OR (TABLE_SCHEMA='Warehouse' AND TABLE_NAME='StockItems')
ORDER BY TABLE_SCHEMA,TABLE_NAME,ORDINAL_POSITION;
SELECT COUNT_BIG(*) AS DuplicateInvoiceLineKeys FROM
(SELECT InvoiceLineID FROM Sales.InvoiceLines GROUP BY InvoiceLineID HAVING COUNT_BIG(*)>1) d;
SELECT COUNT_BIG(*) AS MissingInvoiceReferences FROM Sales.InvoiceLines l LEFT JOIN Sales.Invoices i ON i.InvoiceID=l.InvoiceID WHERE i.InvoiceID IS NULL;
SELECT COUNT_BIG(*) AS MissingProductReferences FROM Sales.InvoiceLines l LEFT JOIN Warehouse.StockItems p ON p.StockItemID=l.StockItemID WHERE p.StockItemID IS NULL;
SELECT COUNT_BIG(*) AS MissingCustomerReferences FROM Sales.Invoices i LEFT JOIN Sales.Customers c ON c.CustomerID=i.CustomerID WHERE c.CustomerID IS NULL;
SELECT COUNT_BIG(*) AS NullCriticalValues FROM Sales.InvoiceLines WHERE Quantity IS NULL OR UnitPrice IS NULL OR ExtendedPrice IS NULL OR LineProfit IS NULL;
