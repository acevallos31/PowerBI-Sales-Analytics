# Power BI Sales Analytics

Proyecto final individual de Ciencia de Datos 1: análisis de ventas mediante integración de datos y Microsoft Power BI.

## Objetivo
Analizar el desempeño comercial de la empresa simulada WideWorldImporters para apoyar decisiones sobre ventas, productos, clientes y evolución temporal.

## Arquitectura prevista
WideWorldImporters (SQL Server OLTP) → ETL (Python, Pandas y SQL) → SalesAnalyticsDW (esquema estrella) → Power BI Desktop (modo Importación).

El despliegue será reproducible desde Debian 12 limpio, mediante Docker Compose y un instalador automatizado. Se implementarán carga inicial, validaciones, registros de ejecución y cargas incrementales programadas. El dashboard será exclusivamente Power BI.

## Entrega del avance (50 %)
- PDF: problema, usuarios, decisiones, preguntas, fuente, cantidad de registros, variables, limpieza, objetivo, captura del modelo y tres hallazgos sustentados.
- Archivo de datos preparado (CSV, Excel o exportación de base de datos).
- PBIX con página de inicio y vista ejecutiva: mínimo tres KPIs, tres visualizaciones diferentes y un segmentador funcional.
- Dimensión temporal, relaciones y medidas DAX; títulos, ejes y colores coherentes.

## Estructura prevista
- `etl/`: extracción, transformación y carga.
- `sql/`: esquema dimensional y controles.
- `scripts/`: instalación y automatización.
- `tests/`: pruebas de calidad e incrementalidad.
- `data/`: exportaciones y catálogo.
- `powerbi/`: PBIX, Power Query y DAX.
- `docs/`: requerimientos y documentación.
- `evidence/`: evidencias verificables.

## Seguridad y alcance
Repositorio público independiente. No publicar credenciales, tokens, configuraciones privadas ni datos personales. Se utilizará la base de ejemplo de Microsoft. El código reutilizado del proyecto anterior deberá revisarse antes de publicarse. No se incluyen React, FastAPI ni servicios de IA.

## Estado
Inicialización documental. El instalador, ETL, datos y PBIX aún no están implementados en este repositorio.
