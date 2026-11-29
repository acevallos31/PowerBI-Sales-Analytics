# Prueba de carga diferencial sin cambios

Fecha local: 2026-11-29. Lote 2. Capturas de terminal suministradas por el estudiante.

- RAW: 338724 registros.
- CLEAN: 338724 aceptados, 0 rechazados.
- READY: 228265 lineas.
- DIFFERENTIAL DW LOAD PASSED: InsertedRows=0, UpdatedRows=0, MissingSourceRows=0, TotalFacts=228265.

Resultado: aprobado para carga diferencial sin cambios. La extracción sigue siendo FULL. Pendiente comprobar el cierre y checkpoints desde SSMS, inserciones y modificaciones reales, detección de eliminaciones y extracción incremental. No se afirma que se haya probado la recuperación ante fallos.
