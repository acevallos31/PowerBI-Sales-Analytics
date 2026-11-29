# Fuente de datos

WideWorldImporters es una base de ejemplo de Microsoft que representa una empresa comercial ficticia. Se utiliza el respaldo OLTP Standard v1.0, no el DW preconstruido.

Referencia: https://learn.microsoft.com/en-us/sql/linux/migrate/tutorial-restore-backup-sql-server-container

## Restauracion
Ejecutar bash scripts/restore-source.sh desde la raiz del repositorio. El script descarga el respaldo oficial, muestra SHA-256, verifica el respaldo, adapta rutas de archivos a Linux y evita sobrescribir una base existente. La huella observada debe registrarse tras la prueba; aun no se dispone de un checksum esperado independiente.

## Perfilado
Ejecutar sql/001_profile_source.sql en SSMS. Registrar conteos, fechas, tipos, claves duplicadas, referencias faltantes y valores nulos. No asumir resultados antes de ejecutar las consultas. Guardar capturas reales sin direcciones privadas, usuarios o credenciales visibles.

Estado: implementado en codigo, pendiente de prueba en el servidor.

Se seleccionó Standard tras un fallo de recuperación XTP con Full (INC-001). La restauración Standard queda pendiente de validación.
