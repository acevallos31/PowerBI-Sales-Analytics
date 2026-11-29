# Conciliación de carga inicial

Capturas SSMS suministradas durante la prueba del lote inicial.

| Tabla | Registros |
|---|---:|
| DimFecha | 1461 |
| DimCliente | 663 |
| DimProducto | 227 |
| DimVendedor | 10 |
| FactVentas | 228265 |

| Indicador | READY | DW |
|---|---:|---:|
| Lineas | 228265 | 228265 |
| Facturas | 70510 | 70510 |
| Ventas netas | 172261341.20 | 172261341.20 |
| Impuestos | 25782098.25 | 25782098.25 |
| Ventas totales | 198043439.45 | 198043439.45 |
| Utilidad | 85729180.90 | 85729180.90 |

Resultado: conciliación de seis indicadores agregados aprobada. SSMS ejecutó las consultas correctamente pese a diagnósticos locales aparentemente asociados con IntelliSense. Pendientes: confirmar cierre SUCCEEDED del lote, siete checkpoints y prueba de reejecución. Las capturas como archivos y su incorporación al informe quedan pendientes.
