# Modelo dimensional
Grano: una fila por linea de factura. InvoiceLineID es la clave comercial unica. DimFecha usa YYYYMMDD; las demas dimensiones usan claves sustitutas identity. Atributos de clientes y productos vigentes (SCD tipo 1 previsto), no reconstruccion historica. BatchID conserva linaje logico hacia Stage; no existe FK entre bases. La carga y las pruebas incrementales aun estan pendientes.

```mermaid
erDiagram
 DIMFECHA ||--o{ FACTVENTAS : fecha
 DIMCLIENTE ||--o{ FACTVENTAS : cliente
 DIMPRODUCTO ||--o{ FACTVENTAS : producto
 DIMVENDEDOR ||--o{ FACTVENTAS : vendedor
```

Ejecutar bash scripts/create-star-schema.sh y verificar sql/015_verify_star_schema.sql. El esquema aun no se ha probado en el servidor. El calendario continuo se poblara durante la carga, incluyendo dias sin ventas.
