# Validación Power BI — avance 50 %

Fecha: 2026-11-29.

- El estudiante confirmó apertura y funcionamiento del PBIX sin conexión de red. La prueba es manual, reportada por el estudiante, no ejecutada por CI.
- Modelo Importación: FactVentas, DimFecha, DimCliente, DimProducto, DimVendedor; relaciones 1:N activas, filtro de dimensión a hechos.
- Inicio y Vista Ejecutiva; navegación confirmada por el estudiante. Cuatro KPI, tres gráficos y tres segmentadores. Pruebas combinadas de año, categoría y vendedor documentadas en el informe académico.
- Totales de referencia: 228265 líneas, 70510 documentos, ventas netas 172261341.20, utilidad 85729180.90, margen 49.77 %.
- CSV: exportación plana y cinco tablas dimensionales; no son el origen activo del PBIX. Actualizar el PBIX requiere SQL Server y credenciales. No se ha probado una variante CSV actualizable.
- Power BI se conectó con el lector dedicado en el laboratorio; se desactivó temporalmente el requisito de cifrado por un problema de confianza del certificado. Pendiente configurar TLS confiable.
- Informe y capturas con datos personales se conservan fuera del repositorio público. No se publican contraseñas, PBIX ni archivos académicos identificables.
- Pendientes finales: instalador multiplataforma, pruebas ampliadas de cambios en origen y recuperación, revisión de rúbrica oficial y entrega en Canvas.

## DAX
```dax
Ventas Netas = SUM(FactVentas[VentaNeta])
Ventas Totales = SUM(FactVentas[VentaTotal])
Utilidad Total = SUM(FactVentas[Utilidad])
Margen de Utilidad = DIVIDE([Utilidad Total], [Ventas Netas], 0)
Total Facturas = DISTINCTCOUNT(FactVentas[InvoiceID])
Ticket Promedio = DIVIDE([Ventas Netas], [Total Facturas], 0)
Unidades Vendidas = SUM(FactVentas[Cantidad])
InicioMes = DATE(DimFecha[Anio], DimFecha[Mes], 1)
```
Total Facturas cuenta documentos distintos, incluidas notas de crédito si existen. InicioMes es columna calculada de DimFecha.
