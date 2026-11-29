# Validación CLEAN — lote 1

Fecha local: 2026-11-28. Resultado observado: CLEAN TRANSFORM PASSED: batch=1 accepted=338724 rejected=0.

| Entidad | RAW | CLEAN | Rechazados |
|---|---:|---:|---:|
| Cities | 37940 | 37940 | 0 |
| CustomerCategories | 8 | 8 | 0 |
| People | 1111 | 1111 | 0 |
| StockItems | 227 | 227 | 0 |
| Customers | 663 | 663 | 0 |
| Invoices | 70510 | 70510 | 0 |
| InvoiceLines | 228265 | 228265 | 0 |
| Total | 338724 | 338724 | 0 |

SSMS confirma ExtractedRows=338724, AcceptedRows=338724, RejectedRows=0 y estado RUNNING. LoadedRows permanece NULL. Evidencia: capturas de terminal y SSMS proporcionadas durante la prueba. Se valida la transformación del conjunto actual; faltan pruebas negativas, READY y carga dimensional. No se afirma que todas las reglas posibles de calidad estén cubiertas.
