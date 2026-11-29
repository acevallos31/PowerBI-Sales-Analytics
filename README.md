# Power BI Sales Analytics

Proyecto final individual de Ciencia de Datos 1. Análisis comercial de la empresa de ejemplo WideWorldImporters de Microsoft.

## Objetivo
Analizar ventas, rentabilidad, clientes, vendedores y evolución temporal para apoyar decisiones comerciales.

## Arquitectura implementada
WideWorldImporters (SQL Server OLTP) → ETL → SalesAnalyticsStage (raw, clean, ready, control, quarantine) → SalesAnalyticsDW (esquema estrella) → Power BI Desktop (Importación).

SQL Server 2022 y ejecución programada mediante Docker. Carga inicial, validaciones y detección de cambios implementadas en laboratorio. El instalador multiplataforma y las pruebas adicionales de recuperación quedan para la entrega final.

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

## Entrega del avance
PDF, PBIX y datos preparados. La lista de requisitos registrada contempla problema, usuarios, decisiones, preguntas, fuente, registros, variables, limpieza, objetivo, modelo y tres hallazgos; Inicio y Vista Ejecutiva con al menos tres KPI, tres visualizaciones distintas y un segmentador. Confirmar contra la rúbrica oficial antes de entregar.

## Seguridad y alcance
Repositorio público: no publicar credenciales, tokens, configuraciones privadas ni documentos académicos con datos personales. Se utiliza la base de ejemplo de Microsoft. No se incluyen React, FastAPI ni servicios de IA.

## Evidencias
- [Validación Power BI y fórmulas DAX](evidence/powerbi/advance-50-validation.md).

## Pendientes
Revisión de rúbrica oficial y entrega en Canvas. Instalador multiplataforma y pruebas ampliadas del ETL para el proyecto final.
