# Arquitectura propuesta

## Flujo de datos
```mermaid
flowchart TD
  A[WideWorldImporters - OLTP] --> B[Extraccion Python y SQL]
  B --> C[Validacion y transformacion Pandas]
  C --> D[SalesAnalyticsDW - SQL Server]
  D --> E[Power Query y modelo estrella]
  E --> F[Medidas DAX y dashboard Power BI]
  D --> G[Exportacion CSV]
  H[Programador de tareas] --> B
  B --> I[Logs y checkpoints]
  C --> I
```

## Infraestructura
VM independiente Debian 12, inicialmente 4 vCPU, 8 GB RAM y 60 GB de disco (propuesta sujeta a medición). Docker Compose administrará SQL Server y el motor ETL. Portainer CE será una herramienta de administración opcional; Power BI Desktop se ejecutará en Windows.

## Modelo dimensional propuesto
Grano: una línea de factura. FactVentas tendrá identificador de línea, factura, claves de dimensiones, cantidad, importe y utilidad cuando exista en el origen. DimFecha, DimCliente, DimProducto y DimVendedor se relacionarán 1:N con la tabla de hechos. Los nombres y atributos definitivos se validarán contra el esquema real. No se inventarán categorías o costos que no estén disponibles.

## ETL
Carga inicial, extracción incremental, validaciones de calidad, carga transaccional y checkpoint actualizado únicamente al confirmar la carga. La estrategia para detectar modificaciones tardías y eliminaciones se definirá al verificar las columnas del origen. Los errores deberán registrarse sin avanzar indebidamente el checkpoint. Propuesta de ejecución diaria a las 02:00, configurable y pendiente de validación.

## Consumo y seguridad
Power BI utilizará un usuario de solo lectura y modo Importación; servidor y base parametrizados. No exponer SQL Server a Internet; restringir acceso a la red autorizada. Secretos mediante variables locales, nunca en Git. Exportar CSV para entregar datos sin dependencia de la VM.

## Reproducibilidad
Fijar versiones de imágenes y dependencias, registrar origen y checksum del respaldo, conservar datos en volúmenes, incluir pruebas y documentar recuperación. No se incluyen API web ni frontend externo.

Estado: diseño propuesto, pendiente de implementación y pruebas.
