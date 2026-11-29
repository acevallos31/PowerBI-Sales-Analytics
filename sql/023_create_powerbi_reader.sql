USE master;
GO
IF SUSER_ID(N'powerbi_reader') IS NULL
    THROW 51400,'Create powerbi_reader login with a private password first',1;
GO
USE SalesAnalyticsDW;
GO
IF DATABASE_PRINCIPAL_ID(N'powerbi_reader') IS NULL
    CREATE USER powerbi_reader FOR LOGIN powerbi_reader;
GRANT SELECT ON SCHEMA::dw TO powerbi_reader;
GO
