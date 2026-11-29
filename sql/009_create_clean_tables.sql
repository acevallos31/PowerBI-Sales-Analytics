USE SalesAnalyticsStage;
GO
IF OBJECT_ID(N'clean.Invoices',N'U') IS NULL
CREATE TABLE clean.Invoices (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    InvoiceID int NOT NULL,
    CustomerID int NOT NULL,
    SalespersonPersonID int NOT NULL,
    InvoiceDate date NOT NULL,
    IsCreditNote bit NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_Invoices PRIMARY KEY (BatchID, InvoiceID)
);
GO
IF OBJECT_ID(N'clean.InvoiceLines',N'U') IS NULL
CREATE TABLE clean.InvoiceLines (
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
    CONSTRAINT PK_Clean_InvoiceLines PRIMARY KEY (BatchID, InvoiceLineID)
);
GO
IF OBJECT_ID(N'clean.Customers',N'U') IS NULL
CREATE TABLE clean.Customers (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CustomerID int NOT NULL,
    CustomerName nvarchar(100) NOT NULL,
    CustomerCategoryID int NOT NULL,
    DeliveryCityID int NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_Customers PRIMARY KEY (BatchID, CustomerID)
);
GO
IF OBJECT_ID(N'clean.StockItems',N'U') IS NULL
CREATE TABLE clean.StockItems (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    StockItemID int NOT NULL,
    StockItemName nvarchar(100) NOT NULL,
    Brand nvarchar(50) NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_StockItems PRIMARY KEY (BatchID, StockItemID)
);
GO
IF OBJECT_ID(N'clean.People',N'U') IS NULL
CREATE TABLE clean.People (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    PersonID int NOT NULL,
    FullName nvarchar(50) NOT NULL,
    IsSalesperson bit NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_People PRIMARY KEY (BatchID, PersonID)
);
GO
IF OBJECT_ID(N'clean.CustomerCategories',N'U') IS NULL
CREATE TABLE clean.CustomerCategories (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CustomerCategoryID int NOT NULL,
    CustomerCategoryName nvarchar(50) NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_CustomerCategories PRIMARY KEY (BatchID, CustomerCategoryID)
);
GO
IF OBJECT_ID(N'clean.Cities',N'U') IS NULL
CREATE TABLE clean.Cities (
    BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
    ExtractedAt datetime2(7) NOT NULL DEFAULT SYSUTCDATETIME(),
    CityID int NOT NULL,
    CityName nvarchar(50) NOT NULL,
    StateProvinceID int NOT NULL,
    LastEditedWhen datetime2(7) NOT NULL,
    CONSTRAINT PK_Clean_Cities PRIMARY KEY (BatchID, CityID)
);
GO
