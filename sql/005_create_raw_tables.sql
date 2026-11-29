USE SalesAnalyticsStage;
GO
IF OBJECT_ID(N'raw.Invoices',N'U') IS NULL
CREATE TABLE raw.Invoices (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    InvoiceID int NOT NULL,
    CustomerID int NOT NULL,
    SalespersonPersonID int NOT NULL,
    InvoiceDate date NOT NULL,
    IsCreditNote bit NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_Invoices PRIMARY KEY (BatchID, InvoiceID)
);
GO
IF OBJECT_ID(N'raw.InvoiceLines',N'U') IS NULL
CREATE TABLE raw.InvoiceLines (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    InvoiceLineID int NOT NULL,
    InvoiceID int NOT NULL,
    StockItemID int NOT NULL,
    Description nvarchar(100) NOT NULL,
    Quantity int NOT NULL,
    UnitPrice decimal(18,2) NULL,
    TaxRate decimal(18,3) NOT NULL,
    TaxAmount decimal(18,2) NOT NULL,
    LineProfit decimal(18,2) NOT NULL,
    ExtendedPrice decimal(18,2) NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_InvoiceLines PRIMARY KEY (BatchID, InvoiceLineID)
);
GO
IF OBJECT_ID(N'raw.Customers',N'U') IS NULL
CREATE TABLE raw.Customers (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CustomerID int NOT NULL,
    CustomerName nvarchar(100) NOT NULL,
    CustomerCategoryID int NOT NULL,
    DeliveryCityID int NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_Customers PRIMARY KEY (BatchID, CustomerID)
);
GO
IF OBJECT_ID(N'raw.StockItems',N'U') IS NULL
CREATE TABLE raw.StockItems (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    StockItemID int NOT NULL,
    StockItemName nvarchar(100) NOT NULL,
    Brand nvarchar(50) NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_StockItems PRIMARY KEY (BatchID, StockItemID)
);
GO
IF OBJECT_ID(N'raw.People',N'U') IS NULL
CREATE TABLE raw.People (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    PersonID int NOT NULL,
    FullName nvarchar(50) NOT NULL,
    IsSalesperson bit NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_People PRIMARY KEY (BatchID, PersonID)
);
GO
IF OBJECT_ID(N'raw.CustomerCategories',N'U') IS NULL
CREATE TABLE raw.CustomerCategories (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CustomerCategoryID int NOT NULL,
    CustomerCategoryName nvarchar(50) NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_CustomerCategories PRIMARY KEY (BatchID, CustomerCategoryID)
);
GO
IF OBJECT_ID(N'raw.Cities',N'U') IS NULL
CREATE TABLE raw.Cities (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CityID int NOT NULL,
    CityName nvarchar(50) NOT NULL,
    StateProvinceID int NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Raw_Cities PRIMARY KEY (BatchID, CityID)
);
GO
