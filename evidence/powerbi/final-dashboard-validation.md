# Validación del dashboard final

Entrega académica prevista: 7 de diciembre de 2026.

## Modelo y presentación
Se conserva el esquema estrella de cinco tablas y cuatro relaciones. El modelo contiene 13 medidas DAX y la columna calculada InicioMes. Las seis medidas adicionales se incorporaron mediante TMDL en Power BI Desktop.

Páginas: Inicio, Vista Ejecutiva, Análisis detallado, Análisis temporal, Insights y recomendaciones. El estudiante comprobó la apertura del informe modificado, los botones vinculados a marcadores y la corrección del formato monetario. Las capturas muestran las páginas de análisis detallado y temporal, incluyendo formato condicional verde/rojo. El PBIX definitivo se inspeccionó estructuralmente; no se ejecutó esa última copia en este entorno.

## Validación temporal
La consulta DAX ejecutada por el estudiante devolvió:

| Año | Ventas netas | Periodo anterior comparable |
|---|---:|---:|
| 2013 | 45707188.00 | Sin histórico |
| 2014 | 49929487.20 | 45707188.00 |
| 2015 | 53991490.45 | 49929487.20 |
| 2016 | 22633175.55 | 22679145.45 |

2016 contiene ventas hasta mayo. La comparación con 2015 se limita al mismo periodo. Las tasas aproximadas son 9.24 %, 8.14 % y -0.20 %. La consulta mostró valores decimales redondeados, no porcentajes con toda su precisión. Las medidas YTD también devolvieron los importes comparables mostrados; no se afirma una validación exhaustiva de cada contexto de filtro.

## Hallazgos y recomendaciones
- Crecimiento de aproximadamente 18.12 % entre 2013 y 2015: investigar los factores del crecimiento.
- Concentración de ventas en Novelty Shop: diversificar la cartera. En 2015 representó aproximadamente 70 %.
- Margen global 49.77 %: vigilar la rentabilidad por segmento.
- Descenso de aproximadamente 0.20 % en enero-mayo 2016 frente a 2015: revisar causas.
- Air cushion machine (Blue) lidera el ranking de productos observado: priorizar disponibilidad.
- Los diez vendedores presentan ventas relativamente similares: comparar también margen y composición de ventas.

## Alcance
El formato condicional y los botones se validaron mediante capturas y confirmación del estudiante. El drill-through no se añadió; la guía lo solicita cuando aplica. La consulta offline se verificó en el avance previo; actualizar desde SQL Server requiere conectividad y credenciales. Los CSV son exportaciones independientes.
El instalador integral multiplataforma, TLS confiable y pruebas ampliadas de recuperación permanecen fuera del cierre académico. No se ejecutaron nuevas pruebas CI ni se publican archivos con datos personales. El video y la entrega en Canvas son actividades externas al repositorio.
