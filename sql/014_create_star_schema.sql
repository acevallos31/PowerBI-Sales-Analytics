USE SalesAnalyticsDW;
GO
IF OBJECT_ID(N'dw.DimFecha',N'U') IS NULL
CREATE TABLE dw.DimFecha (
 FechaKey int PRIMARY KEY,
 Fecha date NOT NULL UNIQUE,
 Anio smallint NOT NULL,
 Mes tinyint NOT NULL,
 Trimestre tinyint NOT NULL,
 Dia tinyint NOT NULL
);
GO
IF OBJECT_ID(N'dw.DimCliente',N'U') IS NULL
CREATE TABLE dw.DimCliente (
 ClienteKey int IDENTITY PRIMARY KEY,
 CustomerID int NOT NULL UNIQUE,
 Cliente nvarchar(100) NOT NULL,
 CategoriaID int NOT NULL,
 Categoria nvarchar(50) NOT NULL,
 CiudadID int NOT NULL,
 Ciudad nvarchar(50) NOT NULL
);
GO
IF OBJECT_ID(N'dw.DimProducto',N'U') IS NULL
CREATE TABLE dw.DimProducto (
 ProductoKey int IDENTITY PRIMARY KEY,
 StockItemID int NOT NULL UNIQUE,
 Producto nvarchar(100) NOT NULL,
 Marca nvarchar(50) NULL
);
GO
IF OBJECT_ID(N'dw.DimVendedor',N'U') IS NULL
CREATE TABLE dw.DimVendedor (
 VendedorKey int IDENTITY PRIMARY KEY,
 SalespersonID int NOT NULL UNIQUE,
 Vendedor nvarchar(50) NOT NULL
);
GO
IF OBJECT_ID(N'dw.FactVentas',N'U') IS NULL
CREATE TABLE dw.FactVentas (
 VentaKey bigint IDENTITY PRIMARY KEY,
 InvoiceLineID int NOT NULL UNIQUE,
 InvoiceID int NOT NULL,
 FechaKey int NOT NULL REFERENCES dw.DimFecha(FechaKey),
 ClienteKey int NOT NULL REFERENCES dw.DimCliente(ClienteKey),
 ProductoKey int NOT NULL REFERENCES dw.DimProducto(ProductoKey),
 VendedorKey int NOT NULL REFERENCES dw.DimVendedor(VendedorKey),
 BatchID bigint NOT NULL,
 EsNotaCredito bit NOT NULL,
 Cantidad int NOT NULL,
 PrecioUnitario decimal(18,2) NOT NULL,
 VentaNeta decimal(20,2) NOT NULL,
 Impuesto decimal(18,2) NOT NULL,
 VentaTotal decimal(18,2) NOT NULL,
 Utilidad decimal(18,2) NOT NULL,
 CONSTRAINT CK_FactVentas_Importe CHECK (VentaNeta + Impuesto = VentaTotal)
);
GO
