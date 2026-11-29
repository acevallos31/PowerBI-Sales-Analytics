USE SalesAnalyticsDW;
GO
SELECT 'DimFecha' AS Entity,COUNT_BIG(*) AS TotalRows FROM dw.DimFecha
UNION ALL SELECT 'DimCliente',COUNT_BIG(*) FROM dw.DimCliente
UNION ALL SELECT 'DimProducto',COUNT_BIG(*) FROM dw.DimProducto
UNION ALL SELECT 'DimVendedor',COUNT_BIG(*) FROM dw.DimVendedor
UNION ALL SELECT 'FactVentas',COUNT_BIG(*) FROM dw.FactVentas;
SELECT COUNT_BIG(*) AS Lines,COUNT(DISTINCT InvoiceID) AS Invoices,SUM(VentaNeta) AS NetSales,SUM(Impuesto) AS Taxes,SUM(VentaTotal) AS TotalSales,SUM(Utilidad) AS Profit FROM dw.FactVentas;
SELECT BatchID,Status,ExtractedRows,AcceptedRows,RejectedRows,LoadedRows,FinishedAt FROM SalesAnalyticsStage.control.ETLExecution WHERE BatchID=1;
SELECT SourceEntity,LastModifiedAt,LastSourceKey,LastBatchID FROM SalesAnalyticsStage.control.ETLCheckpoint ORDER BY SourceEntity;
GO
