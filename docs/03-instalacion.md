# Instalación reproducible (procedimiento previsto)

## Preparación
1. Crear VM nueva Debian 12 amd64, con recursos descritos en arquitectura.
2. Asignar hostname powerbi-analytics e IP propia; habilitar SSH y actualizar el sistema.
3. Instalar Git y certificados CA si no están disponibles.
4. Clonar el repositorio público.

```bash
sudo apt update
sudo apt install -y git ca-certificates
git clone https://github.com/acevallos31/PowerBI-Sales-Analytics.git
cd PowerBI-Sales-Analytics
```

## Contrato del instalador (pendiente)
El comando objetivo será sudo bash install.sh. El instalador deberá comprobar arquitectura y recursos, instalar Docker y Compose, solicitar o generar credenciales locales, levantar servicios, esperar disponibilidad SQL, descargar y restaurar respaldo verificado, crear el DW, ejecutar carga inicial, configurar automatización y exportar datos. Una segunda ejecución no deberá destruir datos ni duplicar ventas.

## Verificación prevista
- Docker Compose: servicios saludables.
- SQL Server: origen y destino accesibles.
- ETL: conteos de origen, destino y rechazos reconciliados; claves únicas y relaciones válidas.
- Incremental: repetir sin cambios y probar registros nuevos y modificados en un entorno de prueba.
- Programador: comprobar frecuencia, próxima ejecución y registro de resultados.
- Power BI: configurar servidor y base, actualizar, guardar y verificar apertura desconectada.

## Evidencias
Guardar salida de comandos y capturas sin contraseñas, IP privadas ni datos sensibles. Registrar versión, fecha, resultado y cualquier fallo. No marcar como exitoso hasta ejecutar cada prueba.

**Estado:** el instalador aún no existe. Los pasos posteriores a clonar son criterios de implementación, no instrucciones funcionales verificadas.
