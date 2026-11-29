# Carga diferencial
Primera fase de incrementalidad: reutiliza una instantanea FULL validada en RAW, CLEAN y READY; aplica INSERT/UPDATE solamente a hechos nuevos o modificados. Dimensiones tipo 1. Se conservan claves sustitutas existentes. Las eliminaciones se detectan y bloquean la carga para revision; no se propagan automaticamente. Checkpoints y cierre se confirman dentro de la transaccion. LoadedRows cuenta hechos insertados o actualizados, no dimensiones.
 
Prueba sin cambios: ejecutar extract-raw.sh una sola vez, identificar el nuevo BatchID, transform-clean.sh ID, integrate-ready.sh ID, load-differential-dw.sh ID. Esperar 0 inserciones y 0 actualizaciones si el origen no cambio, 228265 hechos. Reejecutar la carga del mismo lote y verificar conteos e importes. No usar load-initial-dw.sh para lotes posteriores.
 
Esta es carga diferencial con extraccion completa, no extraccion incremental por checkpoint. Se conserva LoadMode FULL. La extraccion incremental real requiere estrategia de dependencias, cambios tardios y eliminaciones; sigue pendiente. No se ha probado este codigo en SQL Server. No modificar el origen real para pruebas sin respaldo y aislamiento.
