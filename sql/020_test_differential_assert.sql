USE SalesAnalyticsStage;
GO
SET NOCOUNT ON;
IF @@TRANCOUNT<>1 THROW 51210,'Expected outer rollback-only transaction',1;
DECLARE @Line int,@NewLine int,@Customer int;
SELECT @Line=ExistingLine,@NewLine=NewLine,@Customer=CustomerID FROM #TestKeys;
IF (SELECT COUNT_BIG(*) FROM SalesAnalyticsDW.dw.FactVentas)<>228266 THROW 51211,'Expected one new fact',1;
IF NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.FactVentas f JOIN #BeforeFact b ON b.InvoiceLineID=f.InvoiceLineID WHERE f.InvoiceLineID=@Line AND f.Utilidad=b.Utilidad+1 AND f.VentaKey=b.VentaKey) THROW 51212,'Existing fact update failed',1;
IF NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.FactVentas WHERE InvoiceLineID=@NewLine) THROW 51213,'New fact not found',1;
IF NOT EXISTS(SELECT 1 FROM SalesAnalyticsDW.dw.DimCliente d JOIN #BeforeClient b ON b.CustomerID=d.CustomerID WHERE d.CustomerID=@Customer AND d.Cliente=N'QA Synthetic Customer' AND d.ClienteKey=b.ClienteKey) THROW 51214,'SCD type 1 update failed',1;
IF NOT EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID=2 AND Status='SUCCEEDED' AND LoadedRows=2) THROW 51215,'Expected two changed facts',1;
PRINT 'INSERT UPDATE SCD TYPE 1 ASSERTIONS PASSED';
ROLLBACK TRANSACTION;
GO
-- Confirm permanent baseline after rollback in a fresh transaction context.
IF (SELECT COUNT_BIG(*) FROM SalesAnalyticsDW.dw.FactVentas)<>228265 THROW 51216,'Baseline fact count mismatch',1;
IF NOT EXISTS(SELECT 1 FROM control.ETLExecution WHERE BatchID=2 AND Status='SUCCEEDED' AND LoadedRows=0) THROW 51217,'Baseline batch not restored',1;
IF (SELECT SUM(VentaNeta) FROM SalesAnalyticsDW.dw.FactVentas)<>172261341.20 OR (SELECT SUM(Utilidad) FROM SalesAnalyticsDW.dw.FactVentas)<>85729180.90 THROW 51218,'Baseline financial mismatch',1;
PRINT 'ROLLBACK BASELINE CHECK PASSED';
GO
