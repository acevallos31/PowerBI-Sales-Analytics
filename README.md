# Power BI Sales Analytics

Proyecto final individual de Ciencia de Datos 1. Análisis comercial de la empresa de ejemplo WideWorldImporters de Microsoft.

## Dos modalidades de revisión del proyecto

### 1. Revisión directa del archivo Power BI (recomendada para la evaluación académica)
Abrir el PBIX entregado por separado en Power BI Desktop para Windows. El modo Importación conserva los datos y permite consultar las páginas, filtros, indicadores, medidas y hallazgos sin Docker, SQL Server ni acceso a la infraestructura del estudiante. No pulsar Actualizar si no se ha configurado un origen accesible. Los CSV entregados permiten revisar los datos de forma independiente.

### 2. Reconstrucción técnica del laboratorio con Docker (opcional)
Clonar este repositorio y seguir el [manual de instalación](docs/03-instalacion.md). Con Docker Desktop iniciado en Windows, ejecutar en PowerShell:

```powershell
git clone https://github.com/acevallos31/PowerBI-Sales-Analytics.git
cd PowerBI-Sales-Analytics
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

En Debian amd64 con Docker Engine y Compose v2, ejecutar `bash install.sh` desde el repositorio. Si el puerto 1433 no está disponible, modificar únicamente SQL_PORT en .env a 14330 y repetir. La instalación reconstruye SQL Server, WideWorldImporters, Stage, DW, ETL, scheduler y exportaciones CSV. El PBIX no se genera mediante Docker: abrir el archivo entregado y, únicamente para actualizarlo, cambiar el origen a localhost,1433 (o localhost,14330), SalesAnalyticsDW y el usuario powerbi_reader con la contraseña local de exports/.reader-password. No compartir credenciales.

La instalación inicial en Windows, segunda ejecución y ciclo automático sin cambios tras la corrección fueron comprobados manualmente. La versión corregida se reejecutó sobre el entorno existente; no se repitió una instalación limpia con esa versión. El instalador integral de Debian no se ha probado. [Evidencias](evidence/installer/windows-validation.md).

## Objetivo
Analizar ventas, rentabilidad, clientes, vendedores y evolución temporal para apoyar decisiones comerciales.

## Arquitectura implementada
WideWorldImporters (SQL Server OLTP) → ETL → SalesAnalyticsStage (raw, clean, ready, control, quarantine) → SalesAnalyticsDW (esquema estrella) → Power BI Desktop (Importación).

SQL Server 2022 y ejecución programada mediante Docker. Carga inicial, validaciones y detección de cambios implementadas en laboratorio. Se incorporó un instalador multiplataforma basado en Docker; la instalación inicial y la segunda ejecución se verificaron en Windows; el instalador integral en Debian está pendiente.

## Avance académico del 50 % — 29 de noviembre de 2026
- Modelo: FactVentas, DimFecha, DimCliente, DimProducto, DimVendedor.
- Power Query: tipos de datos, eliminación de columnas de navegación, sustitución de marcas nulas y nombre de mes.
- DAX: siete medidas y columna calculada InicioMes.
- PBIX: Inicio, Vista Ejecutiva, cuatro KPI, tres gráficos y tres segmentadores; navegación y filtrado combinado comprobados por el estudiante.
- Informe PDF y Word con portada institucional, índice y evidencias preparados fuera del repositorio.
- Exportación de seis CSV y manifiesto SHA-256 preparados fuera del repositorio.

## Resultados de referencia
| Indicador | Valor |
|---|---:|
| Líneas de venta | 228265 |
| Documentos distintos | 70510 |
| Ventas netas | 172261341.20 |
| Impuestos | 25782098.25 |
| Ventas totales | 198043439.45 |
| Utilidad | 85729180.90 |
| Margen | 49.77 % |

Periodo con ventas: enero 2013 a mayo 2016. El PBIX utiliza datos importados; la consulta sin conexión fue confirmada manualmente por el estudiante en Power BI Desktop. Actualizar requiere acceso al origen SQL Server. Los CSV constituyen una exportación independiente, no el origen actual del PBIX.

## Entrega final — 7 de diciembre de 2026
- Versión base: cinco páginas (Inicio, Vista Ejecutiva, Análisis detallado, Análisis temporal e Insights y recomendaciones). Revisión por retroalimentación docente: seis páginas visibles, incluida Análisis de vendedores, y una página oculta de Detalle de vendedor configurada para drill-through; prueba funcional pendiente.
- Trece medidas DAX, incluidas seis medidas de comparación temporal y participación comercial.
- Comparaciones equivalentes para 2016 (enero a mayo), formato condicional y navegación mediante marcadores.
- Seis hallazgos con interpretación y recomendaciones.
- Entregables académicos: PBIX, CSV, informe final ampliado de 45 páginas y video demostrativo, entregados fuera del repositorio público. El estudiante confirmó la entrega en Canvas.
- La revisión incorpora drill-through por vendedor y comparación de margen y composición de ventas. Validación estructural completada; se requiere prueba en Power BI Desktop.

## Seguridad y alcance
Repositorio público: no publicar credenciales, tokens, configuraciones privadas ni documentos académicos con datos personales. Se utiliza la base de ejemplo de Microsoft. No se incluyen React, FastAPI ni servicios de IA.

## Evidencias
- [Validación Power BI y fórmulas DAX](evidence/powerbi/advance-50-validation.md).

- [Validación del dashboard final](evidence/powerbi/final-dashboard-validation.md).

## Pendientes
Entrega académica completada según confirmación del estudiante. Pendientes técnicos (mejoras futuras): prueba integral del instalador en Debian, TLS confiable y pruebas ampliadas de recuperación y cambios en origen. No se afirma una nueva ejecución CI.

## Instalación del laboratorio
Consultar [instrucciones de instalación](docs/03-instalacion.md). Con Docker iniciado, ejecutar `bash install.sh` en Debian o `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1` en Windows. Usar un entorno dedicado. Windows: carga y exportación verificadas; scheduler validado tras reinicio manual y posteriormente mediante reejecución del instalador corregido sin intervención manual. [Evidencia](evidence/installer/windows-validation.md).

## Revisión de recomendaciones docentes
- Archer Lamble lidera ventas netas ($17.94 M); Hudson Onslow lidera margen (50.09 %). Novelty Shop representa entre 70.48 % y 73.50 % de las ventas de cada vendedor.
- Meta ilustrativa propuesta: crecimiento interanual de ventas netas de 8 %; enero–mayo 2016 habría alcanzado 92.40 % de esa meta. No es presupuesto oficial ni pronóstico.
- [Análisis y validación de la revisión](evidence/powerbi/teacher-feedback-review.md). El PBIX y el informe se entregan fuera de este repositorio público.
