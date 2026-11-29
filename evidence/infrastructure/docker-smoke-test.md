# Prueba de instalación de Docker

Fecha local: 2026-11-28. Entorno: Debian 12 amd64 limpio, 4 vCPU, 8 GB RAM. Revisión probada: 6ddc02c.

## Procedimiento

```bash
bash scripts/install-docker.sh
docker --version
docker compose version
systemctl is-active docker
docker run --rm hello-world
```

## Resultados observados

- Docker Engine 29.10.1 (build c48360f).
- Docker Compose v5.8.1.
- containerd.io 2.4.2.
- Servicio Docker: active.
- Descarga de imagen hello-world amd64: exitosa.
- Ejecución: Hello from Docker! This message shows that your installation appears to be working correctly.
- Resultado: APROBADO.

Evidencia basada en la salida de terminal proporcionada durante el despliegue. Se omiten identificadores privados de red y del hipervisor.

## Alcance
La prueba valida la instalación del motor Docker y Compose, descarga y ejecución de un contenedor. No valida todavía SQL Server, la imagen ETL ni el proceso de integración de datos.
