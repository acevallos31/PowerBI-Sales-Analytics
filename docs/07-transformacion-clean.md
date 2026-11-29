# Transformacion CLEAN

Ejecutar `bash scripts/transform-clean.sh 1` despues de completar RAW para el lote 1. Pandas evalua campos obligatorios, claves duplicadas, textos no vacios, referencias a entidades aceptadas y consistencia de importe con impuesto (tolerancia 0.01). SQL Server conserva valores decimales y datetime2(7), y aplica TRIM a los campos de texto seleccionados. Los valores negativos no se rechazan solamente por su signo. Brand admite nulos.

La unidad de rechazo es una fila; puede tener varias incidencias registradas en cuarentena. AcceptedRows y RejectedRows representan filas, no incidencias. La suma debe coincidir con ExtractedRows. El lote conserva estado RUNNING hasta la carga dimensional. Reejecutar CLEAN para el mismo lote FULL reemplaza sus resultados dentro de una transaccion. No se actualizan checkpoints en esta fase. Si falla la transformacion se revierte la transaccion y se conserva RAW para reintento. El bloqueo de sesion impide ejecuciones simultaneas de los procesos que utilicen el mismo recurso.

Verificar mediante sql/010_verify_clean_batch.sql (ajustar @BatchID cuando corresponda). Revisar todos los rechazos antes de cargar READY. La consistencia monetaria y el tratamiento de notas de credito requieren validacion contra datos reales; no se afirma que la regla haya sido aprobada. Estado: implementado, pendiente de prueba. Solo FULL soportado; credenciales limitadas, recuperacion de lotes y carga incremental pendientes.

La captura SSMS del lote 1 confirma RAW: 338724 registros, siete entidades y estado RUNNING. No confirma resultados CLEAN.
