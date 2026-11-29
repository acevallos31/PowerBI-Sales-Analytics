# Validación de WideWorldImporters Standard

Fecha local: 2026-11-28. Corrección probada: 992faff.

## Resultados observados
- RESTORE DATABASE successfully processed 72262 pages in 2.819 seconds (200.263 MB/sec).
- WideWorldImporters: ONLINE, modelo SIMPLE.
- SOURCE RESTORE CHECK PASSED.
- Consultas independientes desde SSMS exitosas.

| Tabla | Registros |
|---|---:|
| Sales.Invoices | 70510 |
| Sales.InvoiceLines | 228265 |
| Sales.Customers | 663 |
| Warehouse.StockItems | 227 |

INC-001: resuelto operativamente mediante restauración del respaldo Standard. No se determinó la causa interna exacta del fallo XTP de Full. No se ha ejecutado DBCC CHECKDB ni el perfilado completo. Resultados basados en capturas reales proporcionadas durante la prueba; archivos de imagen pendientes de incorporación.
