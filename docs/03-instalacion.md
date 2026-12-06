# Instalación reproducible

Requiere Docker Desktop con contenedores Linux en Windows x86-64, o Docker Engine con Compose v2 en Debian amd64; conexión a Internet, espacio libre suficiente y memoria para SQL Server y ETL (se recomiendan 8 GB disponibles y 20 GB libres). Docker debe estar iniciado. No requiere Proxmox.

## Alcance de la revisión
La revisión académica directa se realiza abriendo el PBIX entregado por separado en Power BI Desktop, sin instalar este laboratorio ni actualizar datos. Este manual corresponde a la segunda modalidad, la reconstrucción técnica opcional del entorno de datos. Docker no genera ni ejecuta el archivo PBIX.

## Windows (PowerShell)
```powershell
git clone https://github.com/acevallos31/PowerBI-Sales-Analytics.git
cd PowerBI-Sales-Analytics
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

## Debian (Bash)
```bash
git clone https://github.com/acevallos31/PowerBI-Sales-Analytics.git
cd PowerBI-Sales-Analytics
bash install.sh
```

Los lanzadores generan .env si no existe, arrancan SQL Server, ejecutan el bootstrap común en Docker, restauran el respaldo estándar de Microsoft, crean tablas, cargan el DW vacío, validan totales, exportan CSV y arrancan el scheduler. No eliminan volúmenes ni sobrescriben bases existentes. Ejecutar en un entorno dedicado, no simultáneamente con otro ETL. Si hay un lote pendiente o una instantánea distinta de la referencia, se detienen para revisión manual. No borrar volúmenes para solucionar errores.

## Power BI
Abrir el PBIX entregado por separado. No es necesario instalar SQL para consultarlo. Para actualizar desde el entorno reconstruido, cambiar el servidor en Power Query a localhost,1433 (o el SQL_PORT configurado), base SalesAnalyticsDW, usuario powerbi_reader y contraseña local en exports/.reader-password. No compartir .env ni dicho archivo. TLS confiable requiere configuración adicional; el laboratorio usa confianza en el certificado del servidor. Los CSV y manifest.json se generan en exports/; no compartir el archivo de contraseña. El PBIX no cambia automáticamente a CSV.

## Verificación
```bash
docker compose ps
docker compose -f docker-compose.yml -f compose.scheduler.yml --profile scheduler logs --tail 50 scheduler
```
Esperados: 228265 líneas, 70510 documentos, ventas netas 172261341.20, utilidad 85729180.90. El intervalo se toma de ETL_INTERVAL_SECONDS en .env (86400 en la plantilla actual; para 15 minutos usar 900). El instalador no instala Docker ni Power BI Desktop.

## Conflicto de puerto en Windows
Si 1433 no está disponible, conservar .env y cambiar únicamente SQL_PORT=14330. Volver a ejecutar el instalador. Power BI usará localhost,14330.

**Estado:** instalación inicial y segunda ejecución verificadas en Windows el 5 de diciembre de 2026. Scheduler validado inicialmente tras reinicio manual y posteriormente mediante reejecución del instalador corregido, sin reinicio manual. La instalación limpia de la versión corregida no se repitió. Instalador integral en Debian pendiente. Ver [evidencia](../evidence/installer/windows-validation.md).
