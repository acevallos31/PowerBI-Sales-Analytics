-- Read-only verification queries for SSMS or sqlcmd.
USE master;
GO
SELECT name AS DatabaseName,
       state_desc AS DatabaseStatus,
       recovery_model_desc AS RecoveryModel
FROM sys.databases
WHERE name IN ('WideWorldImporters','SalesAnalyticsStage','SalesAnalyticsDW')
ORDER BY name;
GO

USE SalesAnalyticsStage;
GO
SELECT s.name AS SchemaName,
       t.name AS TableName
FROM sys.schemas AS s
LEFT JOIN sys.tables AS t ON s.schema_id = t.schema_id
WHERE s.name IN ('raw','clean','ready','quarantine','control')
ORDER BY s.name, t.name;
GO

USE SalesAnalyticsDW;
GO
SELECT s.name AS SchemaName,
       t.name AS TableName
FROM sys.schemas AS s
LEFT JOIN sys.tables AS t ON s.schema_id = t.schema_id
WHERE s.name = 'dw'
ORDER BY t.name;
GO
