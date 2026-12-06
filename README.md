# Power BI Sales Analytics

Proyecto final individual de Ciencia de Datos 1. Análisis comercial de la empresa de ejemplo WideWorldImporters de Microsoft.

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
- Cinco páginas: Inicio, Vista Ejecutiva, Análisis detallado, Análisis temporal e Insights y recomendaciones.
- Trece medidas DAX, incluidas seis medidas de comparación temporal y participación comercial.
- Comparaciones equivalentes para 2016 (enero a mayo), formato condicional y navegación mediante marcadores.
- Seis hallazgos con interpretación y recomendaciones.
- Entregables académicos: PBIX, CSV, informe breve y video demostrativo. Los tres primeros se prepararon fuera del repositorio público; video y entrega en Canvas pendientes.
- El drill-through no se incorporó; se priorizó la exploración mediante segmentadores y gráficos.

## Seguridad y alcance
Repositorio público: no publicar credenciales, tokens, configuraciones privadas ni documentos académicos con datos personales. Se utiliza la base de ejemplo de Microsoft. No se incluyen React, FastAPI ni servicios de IA.

## Evidencias
- [Validación Power BI y fórmulas DAX](evidence/powerbi/advance-50-validation.md).

- [Validación del dashboard final](evidence/powerbi/final-dashboard-validation.md).

## Pendientes
Video demostrativo y entrega en Canvas. Pendientes técnicos: revalidación de la corrección de arranque del scheduler y prueba integral del instalador en Debian, TLS confiable y pruebas ampliadas de recuperación y cambios en origen. No se afirma una nueva ejecución CI.

## Instalación del laboratorio
Consultar [instrucciones de instalación](docs/03-instalacion.md). Con Docker iniciado, ejecutar `bash install.sh` en Debian o `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1` en Windows. Usar un entorno dedicado. Windows: carga y exportación verificadas; scheduler validado tras reinicio manual. Corrección de arranque pendiente de revalidación. [Evidencia](evidence/installer/windows-validation.md).
