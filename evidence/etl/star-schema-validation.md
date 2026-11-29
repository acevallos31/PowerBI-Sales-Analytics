# Validación del esquema estrella

La captura de SSMS confirma cinco tablas en el esquema dw de SalesAnalyticsDW: DimFecha, DimCliente, DimProducto, DimVendedor y FactVentas. La consulta de sys.foreign_keys confirma cuatro relaciones desde FactVentas hacia las dimensiones correspondientes.

Resultado: aprobado para creación de estructura y presencia de claves foráneas. No se ha validado aún la carga de datos, reconciliación monetaria ni idempotencia. El diagrama READY recibido muestra la relación física entre ready.Sales y control.ETLExecution. Archivos de imagen pendientes de publicación.
