# Validación del instalador en Windows — 5 de diciembre de 2026

Prueba manual en Docker Desktop, Linux containers, x86_64, 8 CPU, 15.5 GiB asignados, Compose v5.0.2. Commit probado: 0a89c00ccd7763e8ddbc73ec2b275a6bf555af4f.

- Primer intento: Docker Engine no iniciado; el instalador se detuvo correctamente.
- Segundo intento: conflicto de puerto 1433. Se conservó .env y se cambió SQL_PORT a 14330.
- Instalación finalizada con SQL Server saludable y seis CSV exportados.
- Segunda ejecución finalizada sin cambios en los conteos e importes observados; hashes de FactVentas y SalesAnalytics coinciden entre ambas capturas.
- Scheduler: error SQL 4060 al arrancar. Se verificaron las tres bases ONLINE y se reinició solamente scheduler. El ciclo posterior terminó con éxito.

| Tabla | Filas |
|---|---:|
| DimFecha | 1461 |
| DimCliente | 663 |
| DimProducto | 227 |
| DimVendedor | 10 |
| FactVentas | 228265 |
| SalesAnalytics | 228265 |

Ventas netas 172261341.20; impuestos 25782098.25; ventas totales 198043439.45; utilidad 85729180.90.

Salida observada del scheduler:
```
Invoices: delta=0 source=70510
InvoiceLines: delta=0 source=228265
Customers: delta=0 source=663
StockItems: delta=0 source=227
People: delta=0 source=1111
CustomerCategories: delta=0 source=8
Cities: delta=0 source=37940
NO SOURCE CHANGES: baseline=1 delta=0
2026-12-05 22:25:26,429 INFO ETL CYCLE PASSED: no changes
```

La corrección posterior mantiene los mismos archivos Compose para SQL Server al iniciar scheduler, detiene scheduler durante el bootstrap y añade reintentos de disponibilidad. El arranque prematuro es una hipótesis consistente con la evidencia, no una causa confirmada. Queda pendiente verificar hashes de archivos independientemente, probar el instalador integral en Debian y ensayar cambios reales y recuperación. No se ejecutó CI.

## Revalidación de la corrección
El 5 de diciembre de 2026, después de actualizar desde main (corrección integrada en 5aa1aa1bf0290dab1fc174ea73b4f6db77e2104c), el estudiante volvió a ejecutar el instalador en Windows sobre el entorno existente. SQL Server quedó Healthy y el scheduler fue recreado. Los logs recientes mostraron delta=0 en las siete entidades, baseline=1 y `2026-12-05 22:30:57,138 INFO ETL CYCLE PASSED: no changes`. No fue necesario reiniciar manualmente el scheduler en esta prueba. La corrección se valida para esta reejecución; no se repitió una instalación limpia con la versión corregida.
