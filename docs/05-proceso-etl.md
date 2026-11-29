# Proceso ETL

## Arquitectura
WideWorldImporters -> SalesAnalyticsStage (raw, clean, ready) -> SalesAnalyticsDW -> Power BI.

La capa raw conserva los campos extraidos y su identificador de lote. clean valida y estandariza tipos, fechas y textos. ready integra los registros para la carga dimensional. quarantine conserva los rechazos y control registra ejecuciones, reglas y checkpoints.

## Control
ETLExecution identifica cada lote y su estado. DataQualityLog registra filas evaluadas e incidencias. RejectedRecords conserva razones de rechazo. ETLCheckpoint almacena puntos de avance por entidad. El avance se confirmara en la misma transaccion que la carga final. Se deberan bloquear ejecuciones concurrentes y probar reintentos sin duplicados. Estas garantias dependen de la implementacion posterior del motor ETL.

## Perfilado inicial observado
Fecha local 2026-11-28. 70,510 facturas y 228,265 lineas. Periodo: 2013-01-01 a 2016-05-31. Facturas por anio: 2013: 18,767; 2014: 20,303; 2015: 22,250; 2016: 9,190 (periodo parcial). Cero claves duplicadas de lineas, nulos en los cuatro campos monetarios/cantidad evaluados y referencias faltantes a facturas, productos o clientes en las consultas ejecutadas. No equivale a una auditoria exhaustiva.

## Automatizacion prevista
Contenedor Python/Pandas, ejecucion manual y systemd timer. No se requiere API. Power BI se conecta exclusivamente al DW para el analisis.

Estado: bases, esquemas y tablas de control definidos en SQL; despliegue pendiente de prueba. Tablas raw, clean, ready, dimensiones y hechos, motor ETL e incrementalidad pendientes.
