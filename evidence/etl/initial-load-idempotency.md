# Prueba de idempotencia del lote inicial

Fecha local: 2026-11-28. Se reejecutó `bash scripts/load-initial-dw.sh 1`. Salida observada: `Batch already completed; no changes made`.

SSMS confirmó 228265 filas, 228265 claves InvoiceLineID distintas, cero duplicados, ventas netas 172261341.20 y utilidad 85729180.90. Los conteos e importes coinciden con la validación inicial.

Resultado: APROBADO para reejecución del mismo lote completado. No prueba todavía reintentos de lotes interrumpidos, cambios incrementales ni igualdad exhaustiva de todos los atributos. Evidencia basada en dos capturas suministradas durante la prueba.
