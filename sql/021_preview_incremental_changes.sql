USE SalesAnalyticsStage;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
 BEGIN TRAN;
 DECLARE @Lock int,@Base bigint;
 EXEC @Lock=sp_getapplock @Resource=N'SalesAnalyticsETL',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=0;
 IF @Lock<0 THROW 51300,'ETL lock unavailable',1;
 SELECT @Base=MAX(BatchID) FROM control.ETLExecution WHERE Status='SUCCEEDED' AND LoadMode='FULL';
 IF @Base IS NULL OR (SELECT COUNT(*) FROM control.ETLCheckpoint WHERE LastBatchID=@Base)<>7
 THROW 51301,'Expected seven checkpoints for latest full snapshot',1;
 CREATE TABLE #Entities(Entity sysname,SourceSchema sysname,KeyColumn sysname,StampColumn sysname);
 INSERT #Entities VALUES
 ('Invoices','Sales','InvoiceID','LastEditedWhen'),
 ('InvoiceLines','Sales','InvoiceLineID','LastEditedWhen'),
 ('Customers','Sales','CustomerID','ValidFrom'),
 ('StockItems','Warehouse','StockItemID','ValidFrom'),
 ('People','Application','PersonID','ValidFrom'),
 ('CustomerCategories','Sales','CustomerCategoryID','ValidFrom'),
 ('Cities','Application','CityID','ValidFrom');
 CREATE TABLE #Delta(Entity sysname,SourceRows bigint,PreviousRows bigint,WatermarkCandidates bigint,NewKeys bigint,MissingKeys bigint,ChangedTimestamps bigint);
 DECLARE @Entity sysname,@Schema sysname,@Key sysname,@Stamp sysname,@SQL nvarchar(max),@Last datetime2(7),@LastKey bigint;
 DECLARE entities CURSOR LOCAL FAST_FORWARD FOR SELECT Entity,SourceSchema,KeyColumn,StampColumn FROM #Entities;
 OPEN entities;
 FETCH NEXT FROM entities INTO @Entity,@Schema,@Key,@Stamp;
 WHILE @@FETCH_STATUS=0
 BEGIN
  SELECT @Last=LastModifiedAt,@LastKey=LastSourceKey FROM control.ETLCheckpoint WHERE SourceEntity=@Entity;
  IF @Last IS NULL OR @LastKey IS NULL THROW 51302,'Missing checkpoint value',1;
  SET @SQL=N'INSERT #Delta
 SELECT @Entity,
 (SELECT COUNT_BIG(*) FROM WideWorldImporters.'+QUOTENAME(@Schema)+N'.'+QUOTENAME(@Entity)+N'),
 (SELECT COUNT_BIG(*) FROM raw.'+QUOTENAME(@Entity)+N' WHERE BatchID=@Base),
 (SELECT COUNT_BIG(*) FROM WideWorldImporters.'+QUOTENAME(@Schema)+N'.'+QUOTENAME(@Entity)+N' WHERE '+QUOTENAME(@Stamp)+N'>@Last OR ('+QUOTENAME(@Stamp)+N'=@Last AND '+QUOTENAME(@Key)+N'>@LastKey)),
 (SELECT COUNT_BIG(*) FROM WideWorldImporters.'+QUOTENAME(@Schema)+N'.'+QUOTENAME(@Entity)+N' s WHERE NOT EXISTS(SELECT 1 FROM raw.'+QUOTENAME(@Entity)+N' r WHERE r.BatchID=@Base AND r.'+QUOTENAME(@Key)+N'=s.'+QUOTENAME(@Key)+N')),
 (SELECT COUNT_BIG(*) FROM raw.'+QUOTENAME(@Entity)+N' r WHERE r.BatchID=@Base AND NOT EXISTS(SELECT 1 FROM WideWorldImporters.'+QUOTENAME(@Schema)+N'.'+QUOTENAME(@Entity)+N' s WHERE s.'+QUOTENAME(@Key)+N'=r.'+QUOTENAME(@Key)+N')),
 (SELECT COUNT_BIG(*) FROM WideWorldImporters.'+QUOTENAME(@Schema)+N'.'+QUOTENAME(@Entity)+N' s JOIN raw.'+QUOTENAME(@Entity)+N' r ON r.BatchID=@Base AND r.'+QUOTENAME(@Key)+N'=s.'+QUOTENAME(@Key)+N' WHERE s.'+QUOTENAME(@Stamp)+N'<>r.LastEditedWhen);';
  EXEC sp_executesql @SQL,N'@Entity sysname,@Base bigint,@Last datetime2(7),@LastKey bigint',@Entity,@Base,@Last,@LastKey;
  FETCH NEXT FROM entities INTO @Entity,@Schema,@Key,@Stamp;
 END;
 CLOSE entities;
 DEALLOCATE entities;
 SELECT @Base AS BaselineBatch;
 SELECT * FROM #Delta ORDER BY Entity;
 COMMIT;
 PRINT 'INCREMENTAL PREVIEW PASSED';
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
