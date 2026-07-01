-- ============================================================
-- 04 · Escribir en el DATA WAREHOUSE (DuckDB) desde Trino
-- Trino usa su connector 'duckdb' para ESCRIBIR en un archivo .duckdb como si
-- fuera un warehouse columnar. Contraste didáctico:
--     iceberg  = data lake  (archivos en object storage / SeaweedFS)
--     duckdb   = data warehouse (motor columnar embebido, un solo archivo)
-- ============================================================

-- DuckDB expone su esquema por defecto 'main'
SHOW SCHEMAS FROM duckdb;

-- CTAS FEDERADO: lee de las 4 fuentes y materializa el resultado DENTRO de DuckDB
CREATE TABLE duckdb.main.ventas_por_cliente AS
SELECT
    c.customer_id,
    c.full_name,
    c.country,
    c.segment,
    COUNT(DISTINCT o.order_id)          AS num_pedidos,
    SUM(oi.quantity * oi.unit_price)    AS gasto_total
FROM postgresql.shop.customers  c
JOIN mysql.omnishop.orders      o  ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.customer_id, c.full_name, c.country, c.segment;

-- INSERT: agrega filas nuevas al warehouse (aquí, los clientes sin pedidos)
INSERT INTO duckdb.main.ventas_por_cliente
SELECT c.customer_id, c.full_name, c.country, c.segment, 0, 0
FROM postgresql.shop.customers c
WHERE c.customer_id NOT IN (SELECT customer_id FROM mysql.omnishop.orders);

-- Leerlo de vuelta a través de Trino
SELECT * FROM duckdb.main.ventas_por_cliente ORDER BY gasto_total DESC;

-- Compara: la MISMA consulta puede ir al data lake (Iceberg) o al warehouse
-- (DuckDB) solo cambiando el catálogo destino. Trino escribe en ambos.
