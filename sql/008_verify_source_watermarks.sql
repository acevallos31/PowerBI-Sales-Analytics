USE WideWorldImporters;
GO
SELECT s.name AS SchemaName,t.name AS TableName,c.name AS ColumnName,TYPE_NAME(c.user_type_id) AS DataType,t.temporal_type_desc AS TemporalType
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id=s.schema_id
JOIN sys.columns c ON c.object_id=t.object_id
WHERE ((s.name='Sales' AND t.name IN ('Invoices','InvoiceLines','Customers','CustomerCategories'))
OR (s.name='Warehouse' AND t.name='StockItems')
OR (s.name='Application' AND t.name IN ('People','Cities')))
AND c.name IN ('LastEditedWhen','ValidFrom','ValidTo')
ORDER BY s.name,t.name,c.column_id;
GO
