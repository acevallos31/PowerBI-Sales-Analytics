USE SalesAnalyticsDW;
GO
SELECT name AS TableName FROM sys.tables WHERE schema_id=SCHEMA_ID('dw') ORDER BY name;
SELECT fk.name AS ForeignKeyName, OBJECT_NAME(fk.parent_object_id) AS FactTable, OBJECT_NAME(fk.referenced_object_id) AS DimensionTable
FROM sys.foreign_keys fk WHERE fk.parent_object_id=OBJECT_ID('dw.FactVentas');
GO
