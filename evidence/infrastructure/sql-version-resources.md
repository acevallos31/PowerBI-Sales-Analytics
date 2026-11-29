# Validacion de SQL Server

Fecha local: 2026-11-28.

## Resultados observados
- SQL Server 2022 Developer Edition, RTM-CU28, 16.0.4325.4, Linux x64.
- Contenedor healthy; SELECT @@VERSION ejecutado correctamente.
- CPU: 1.49%; RAM: 764.5 MiB de 7.755 GiB (9.63%).
- Espacio libre del sistema: 50 GB.
- Volumen persistente disponible.
- Puerto publicado exclusivamente en localhost.

Resultado: aprobado para disponibilidad SQL y medicion basal de recursos. Los valores representan una captura puntual, no una prueba bajo carga.

Pendiente: restauracion del origen, conexion ODBC, modelo dimensional y pruebas de integracion.
