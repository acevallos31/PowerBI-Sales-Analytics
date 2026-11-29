USE SalesAnalyticsStage;
GO
IF OBJECT_ID(N'ready.Sales',N'U') IS NULL
CREATE TABLE ready.Sales (
 BatchID bigint NOT NULL REFERENCES control.ETLExecution(BatchID),
 InvoiceLineID int NOT NULL,
 InvoiceID int NOT NULL,
 InvoiceDate date NOT NULL,
 CustomerID int NOT NULL,
 CustomerName nvarchar(100) NOT NULL,
 CustomerCategoryID int NOT NULL,
 CustomerCategoryName nvarchar(50) NOT NULL,
 CityID int NOT NULL,
 CityName nvarchar(50) NOT NULL,
 StockItemID int NOT NULL,
 StockItemName nvarchar(100) NOT NULL,
 Brand nvarchar(50) NULL,
 SalespersonID int NOT NULL,
 SalespersonName nvarchar(50) NOT NULL,
 IsCreditNote bit NOT NULL,
 Quantity int NOT NULL,
 UnitPrice decimal(18,2) NOT NULL,
 NetAmount decimal(20,2) NOT NULL,
 TaxAmount decimal(18,2) NOT NULL,
 TotalAmount decimal(18,2) NOT NULL,
 LineProfit decimal(18,2) NOT NULL,
 CONSTRAINT PK_Ready_Sales PRIMARY KEY (BatchID,InvoiceLineID)
);
GO
