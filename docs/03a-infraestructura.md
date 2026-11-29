# Infraestructura Docker

## Alcance de esta fase
SQL Server 2022 Developer con volumen persistente, verificacion de salud y puerto local; imagen ETL Python 3.12 con Pandas, NumPy y PyODBC. El contenedor ETL actualmente solo comprueba importaciones; no ejecuta cargas de datos.

## Prueba prevista en Debian 12 amd64 limpio
Desde la raiz del repositorio:

```bash
sudo apt-get update
sudo apt-get install -y python3
sudo bash scripts/install-docker.sh
sudo bash scripts/start-infrastructure.sh
sudo docker compose ps
```
El script genera una contrasena local si no existe .env; no imprime el secreto. Si existe, conserva su contenido. No ejecutar down -v sobre datos que deban preservarse. SQL Server escucha inicialmente solo en localhost. La conexion remota para Power BI se habilitara de forma controlada cuando se cree el usuario de lectura.

## Limitaciones pendientes
La imagen SQL Server y la imagen base Python usan etiquetas mutables; fijar digest y registrar versiones efectivamente desplegadas. La instalacion de Docker usa versiones disponibles en el repositorio oficial. Portainer, restauracion de WideWorldImporters, esquema DW, permisos de ETL, programacion y exportaciones son fases posteriores. No se han ejecutado estas pruebas en una VM real.
