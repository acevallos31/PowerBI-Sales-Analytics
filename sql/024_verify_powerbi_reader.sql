USE SalesAnalyticsDW;
GO
EXECUTE AS LOGIN = 'powerbi_reader';
BEGIN TRY
 SELECT SUSER_SNAME() AS LoginName,
 HAS_PERMS_BY_NAME('dw.FactVentas','OBJECT','SELECT') AS CanRead,
 HAS_PERMS_BY_NAME('dw.FactVentas','OBJECT','INSERT') AS CanInsert,
 HAS_PERMS_BY_NAME('dw.FactVentas','OBJECT','UPDATE') AS CanUpdate,
 HAS_PERMS_BY_NAME('dw.FactVentas','OBJECT','DELETE') AS CanDelete,
 HAS_DBACCESS('WideWorldImporters') AS SourceAccess,
 HAS_DBACCESS('SalesAnalyticsStage') AS StageAccess,
 IS_SRVROLEMEMBER('sysadmin') AS IsSysadmin;
 SELECT COUNT_BIG(*) AS FactRows FROM dw.FactVentas;
END TRY
BEGIN CATCH
 REVERT;
 THROW;
END CATCH;
REVERT;
GO
