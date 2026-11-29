USE SalesAnalyticsStage;
GO
IF OBJECT_ID(N'control.ETLExecution',N'U') IS NULL
CREATE TABLE control.ETLExecution (
    BatchID bigint IDENTITY(1,1) PRIMARY KEY,
    LoadMode varchar(12) NOT NULL CHECK (LoadMode IN ('FULL','INCREMENTAL')),
    Status varchar(12) NOT NULL CHECK (Status IN ('RUNNING','SUCCEEDED','FAILED')),
    StartedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    FinishedAt datetime2(7) NULL,
    ExtractedRows bigint NULL CHECK (ExtractedRows >= 0),
    AcceptedRows bigint NULL CHECK (AcceptedRows >= 0),
    RejectedRows bigint NULL CHECK (RejectedRows >= 0),
    LoadedRows bigint NULL CHECK (LoadedRows >= 0),
    ErrorMessage nvarchar(2048) NULL,
    CONSTRAINT CK_ETLExecution_Times CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt)
);
GO
IF OBJECT_ID(N'control.ETLCheckpoint',N'U') IS NULL
CREATE TABLE control.ETLCheckpoint (
    SourceEntity nvarchar(128) PRIMARY KEY,
    LastModifiedAt datetime2(7) NULL,
    LastSourceKey bigint NULL,
    LastBatchID bigint NULL REFERENCES control.ETLExecution(BatchID),
    UpdatedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO
IF OBJECT_ID(N'control.DataQualityLog',N'U') IS NULL
CREATE TABLE control.DataQualityLog (
    QualityLogID bigint IDENTITY(1,1) PRIMARY KEY,
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    RuleName nvarchar(128) NOT NULL,
    SourceEntity nvarchar(128) NOT NULL,
    CheckedRows bigint NOT NULL CHECK (CheckedRows >= 0),
    FailedRows bigint NOT NULL,
    LoggedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT CK_DataQualityLog_FailedRows CHECK (FailedRows >= 0 AND FailedRows <= CheckedRows)
);
GO
IF OBJECT_ID(N'quarantine.RejectedRecords',N'U') IS NULL
CREATE TABLE quarantine.RejectedRecords (
    RejectionID bigint IDENTITY(1,1) PRIMARY KEY,
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    SourceEntity nvarchar(128) NOT NULL,
    SourceKey nvarchar(128) NULL,
    RuleName nvarchar(128) NOT NULL,
    Reason nvarchar(1000) NOT NULL,
    Payload nvarchar(max) NULL,
    RejectedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO
