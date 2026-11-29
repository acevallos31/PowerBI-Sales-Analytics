# INC-002 — Restricción de calidad

Durante la ejecución de scripts/create-analytics-databases.sh se crearon las bases analíticas y se inició el despliegue de las tablas de control. SQL Server devolvió Msg 8141 y Msg 1750 al crear control.DataQualityLog: la restricción CHECK de FailedRows hacía referencia a CheckedRows desde una definición de columna.

Corrección: restricción CHECK a nivel de tabla CK_DataQualityLog_FailedRows, conservando la regla 0 <= FailedRows <= CheckedRows.

Reejecutar el script sin eliminar bases ni tablas existentes. Estado: corrección publicada, pendiente de validación en laboratorio. Evidencia: captura de terminal proporcionada por el estudiante; archivo de imagen pendiente de incorporación.
