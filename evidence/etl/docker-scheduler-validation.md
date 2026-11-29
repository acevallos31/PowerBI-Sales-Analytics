# Validación del orquestador Docker

Fecha local: 2026-11-29. La captura de terminal confirma construcción de imagen scheduler, SQL Server healthy, siete entidades examinadas (338724 filas), delta=0, baseline=2 y ETL CYCLE PASSED: no changes. Prueba manual --once aprobada en Debian. Pendientes: ejecución periódica, ciclo con cambios desde OLTP, recuperación ante fallos y validación en Docker Desktop Windows. No se requiere systemd ni cron del anfitrión.
