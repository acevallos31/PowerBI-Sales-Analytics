# Prueba de infraestructura SQL y ETL

Fecha local: 2026-11-28.

## Procedimiento
Ejecutar `bash scripts/start-infrastructure.sh` en Debian 12 con Docker previamente validado.

## Resultados observados
- Imagen SQL Server 2022 descargada y contenedor en estado Healthy.
- Puerto SQL publicado exclusivamente en localhost:1433.
- Imagen del motor ETL construida correctamente.
- Contenedor temporal ejecutado con mensaje `ETL dependencies available`, comprobando importaciones de pandas y pyodbc.
- Script finalizado con mensaje `Infrastructure smoke check finished. Source restore and ETL are separate steps.`

Resultado: APROBADO para el alcance de la prueba de infraestructura. Evidencia basada en captura de terminal proporcionada durante el despliegue.

## Pendientes
Registrar digest de imagen, version SQL y recursos. Verificar conexion ODBC, restaurar WideWorldImporters, crear Data Warehouse y ejecutar pruebas ETL. No se considera validada la integracion de datos.
