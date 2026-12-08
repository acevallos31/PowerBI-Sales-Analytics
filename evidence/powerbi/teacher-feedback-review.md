# Revisión final por recomendaciones docentes — 7 de diciembre de 2026

Se amplió la problemática y se priorizó el análisis comercial en el informe final ampliado de 45 páginas, conservando las 36 figuras del avance de 34 páginas y ampliando el análisis comercial. Se conservaron ETL, DW, 13 medidas y dos modalidades de revisión.

## Comparación de vendedores
Cálculos reproducidos sobre 228265 líneas del CSV integrado, agrupando por vendedor. Margen = utilidad/ventas netas; participación Novelty Shop = ventas netas de esa categoría/ventas netas del vendedor.

| Vendedor | Ventas ($ M) | Margen (%) | Novelty Shop (%) |
|---|---:|---:|---:|
| Archer Lamble | 17.94 | 49.90 | 71.83 |
| Kayla Woodcock | 17.57 | 49.69 | 71.52 |
| Hudson Onslow | 17.32 | 50.09 | 73.50 |
| Taj Shand | 17.29 | 49.80 | 70.48 |
| Sophia Hinton | 17.28 | 49.40 | 71.05 |
| Hudson Hollinworth | 17.13 | 49.89 | 70.75 |
| Lily Code | 17.09 | 49.90 | 71.50 |
| Jack Potter | 17.07 | 49.82 | 71.36 |
| Amy Trefl | 16.78 | 49.72 | 72.54 |
| Anthony Grosse | 16.78 | 49.44 | 70.76 |

El liderazgo de ventas no coincide con el mayor margen porcentual. La diferencia máxima de margen es aproximadamente 0.68 puntos porcentuales (sin redondear). La concentración por categoría se observa en todo el equipo. Se recomienda evaluar conjuntamente volumen, margen y mezcla de clientes; no atribuir causalidad.

## Meta propuesta
8 % de crecimiento interanual de ventas netas, tomando como referencia 9.24 % (2014) y 8.14 % (2015). Base enero–mayo 2015: 22679145.45; meta ilustrativa: 24493477.09; resultado 2016: 22633175.55; cumplimiento 92.40 %. No es meta oficial ni pronóstico.

## PBIX de revisión
Se verificó CRC ZIP, lectura JSON y presencia de seis páginas visibles y una oculta. El flujo DataModel es idéntico al PBIX anterior (SHA-256 a0a6556b4aefb3bacc032cb7d8c916343f4257d2aa847906dbd14692bae015dc).
Análisis de vendedores contiene gráfico de margen, composición por categoría al 100 %, filtro de año y botón de acceso a detalle. Detalle de vendedor contiene binding Drillthrough sobre DimVendedor[Vendedor], KPI, gráficos por categoría, tendencia y botón Volver. No se ha ejecutado la revisión en Power BI Desktop.

## Aceptación pendiente
1. Abrir PBIX de revisión.
2. Mostrar ambos gráficos sin filtros de año.
3. Seleccionar Hudson Onslow y utilizar menú contextual de obtención de detalles (o botón de drill-through).
4. Comprobar ventas 17315102.70, utilidad 8672342.65 y margen 50.09 %; volver y repetir con Archer Lamble.
5. Guardar y grabar demostración. No presentar esta prueba como aprobada hasta ejecutarla.

## Cierre académico
El estudiante confirmó que cargó el video y realizó la entrega. El informe definitivo ampliado conserva las evidencias originales e incorpora la comparación de las cinco categorías de clientes por vendedor, las 13 medidas y las pruebas de reproducibilidad. La confirmación de entrega no constituye por sí sola evidencia de validación funcional del drill-through.

Referencia: https://learn.microsoft.com/es-es/power-bi/create-reports/desktop-drillthrough
No se publican PBIX, informe, guion ni datos personales. No se modificó infraestructura ni se ejecutó CI.
