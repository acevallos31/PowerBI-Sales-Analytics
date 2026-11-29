USE SalesAnalyticsStage;
GO
IF OBJECT_ID(N'control.DeltaExtraction',N'U') IS NULL
CREATE TABLE control.DeltaExtraction (
 BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
 SourceEntity sysname NOT NULL,
 ChangedRows bigint NOT NULL,
 SnapshotRows bigint NOT NULL,
 CONSTRAINT PK_DeltaExtraction PRIMARY KEY(BatchID,SourceEntity),
 CONSTRAINT CK_DeltaExtraction_Counts CHECK(ChangedRows>=0 AND SnapshotRows>=ChangedRows)
);
GO
