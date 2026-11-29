# INC-004 — Alcance de tablas temporales

La prueba de extract-delta.sh falló con SQL Server 208, Invalid object name '#Delta_Invoices', al consultar la tabla temporal después de SELECT INTO parametrizado. Causa probable: alcance del batch preparado por el controlador ODBC. Se separa SELECT TOP (0) INTO sin parámetros de INSERT SELECT parametrizado. Se conserva la misma conexión, transacción y parámetros de datos. El error ocurrió antes de crear un lote; la corrección requiere nueva prueba en el laboratorio.
