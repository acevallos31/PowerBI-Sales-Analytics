# Requerimientos del proyecto

## Alcance académico
Proyecto final individual de Ciencia de Datos 1. Dashboard interactivo para analizar el desempeño comercial de WideWorldImporters, una empresa simulada.

## Avance del 50 %
| ID | Requisito | Evidencia de aceptación |
|---|---|---|
| R01 | Definir problema, importancia, usuarios, decisiones y preguntas | Informe PDF |
| R02 | Describir fuente, cantidad de registros, variables y limpieza | Informe con conteos verificados |
| R03 | Explicar objetivo y valor del dashboard | Informe PDF |
| R04 | Entregar datos preparados | CSV, Excel o exportación de base de datos |
| R05 | Modelo de datos organizado, tablas y relaciones | Captura del modelo Power BI |
| R06 | Página de inicio: proyecto, estudiante y problema | PBIX |
| R07 | Vista ejecutiva: mínimo tres KPIs, tres visualizaciones distintas y un segmentador funcional | PBIX y pruebas de interacción |
| R08 | Tres hallazgos preliminares y su relevancia | Informe con resultados verificables |

Formato oficial: PDF + archivo de datos + PBIX. Se permite un intento.

## Aclaraciones de la clase del 25 de noviembre de 2026
- 00:23:19: dashboard en Power BI, aplicar lo enseñado, dimensión temporal y capacidad de defender la solución.
- 00:23:55: títulos relevantes, ejes necesarios y colores coherentes.
- 00:24:50: esquema estrella o copo de nieve permitido.
- 00:37:43: bases de datos existentes de ejemplo permitidas.
- 00:38:38 a 00:39:49: ETL con Pandas y SQL Server sobre Linux permitido; automatización y frecuencia de ejecución; carga inicial y jobs incrementales aprobados.
- 01:33:24 a 01:34:54: extracción, transformación y carga a Data Warehouse o destino equivalente; validar formatos y estandarización aunque los datos de origen estén limpios; carga incremental sin borrar el histórico.

## Requisitos técnicos propios
- Repositorio público independiente, sin secretos ni datos privados.
- Instalación reproducible en Debian 12 limpio con Docker.
- SQL Server 2022 Developer, origen WideWorldImporters y destino SalesAnalyticsDW.
- ETL con validaciones, checkpoints y logs; pruebas de repetición sin duplicados.
- Power BI en modo Importación para evaluación sin conexión al servidor.
- Exportaciones de tablas analíticas y documentación de actualización.

## Estado
Requisitos documentados. Ninguna prueba de implementación se considera aprobada hasta contar con resultados reales.
