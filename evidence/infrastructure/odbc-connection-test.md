# Validación de conectividad ODBC

Fecha local: 2026-11-28.

## Resultados observados
- Pandas 2.2.3.
- PyODBC 5.2.0.
- ODBC Driver 18 for SQL Server disponible.
- Conexión autenticada desde el contenedor ETL al servicio sqlserver, puerto 1433.
- Consulta SELECT name FROM sys.databases ORDER BY name ejecutada correctamente.
- Bases devueltas: master, model, msdb, tempdb.
- Mensaje final: CONNECTION TEST PASSED.

Resultado: APROBADO. Evidencia basada en la captura de terminal del laboratorio. La contraseña no se incluye. Se utilizó la cuenta administrativa únicamente para esta prueba inicial; el usuario de servicio ETL con permisos limitados queda pendiente.

Alcance: conectividad, autenticación y consulta de lectura. No valida aún extracción de datos comerciales, transformaciones ni carga al Data Warehouse.
