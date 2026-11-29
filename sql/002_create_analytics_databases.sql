USE master;
GO
IF DB_ID(N'SalesAnalyticsStage') IS NULL
    CREATE DATABASE SalesAnalyticsStage;
GO
IF DB_ID(N'SalesAnalyticsDW') IS NULL
    CREATE DATABASE SalesAnalyticsDW;
GO
USE SalesAnalyticsStage;
GO
IF SCHEMA_ID(N'raw') IS NULL EXEC(N'CREATE SCHEMA raw');
IF SCHEMA_ID(N'clean') IS NULL EXEC(N'CREATE SCHEMA clean');
IF SCHEMA_ID(N'ready') IS NULL EXEC(N'CREATE SCHEMA ready');
IF SCHEMA_ID(N'quarantine') IS NULL EXEC(N'CREATE SCHEMA quarantine');
IF SCHEMA_ID(N'control') IS NULL EXEC(N'CREATE SCHEMA control');
GO
USE SalesAnalyticsDW;
GO
IF SCHEMA_ID(N'dw') IS NULL EXEC(N'CREATE SCHEMA dw');
GO
