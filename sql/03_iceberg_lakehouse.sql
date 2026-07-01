-- ============================================================
-- 03 · Materializar en el data lake (Iceberg sobre SeaweedFS/S3)
-- Aquí ves cómo Trino ESCRIBE, no solo lee. Requiere iceberg-rest + seaweedfs.
-- ============================================================

-- Crea el esquema en el catálogo Iceberg (se guarda en s3://warehouse/)
CREATE SCHEMA IF NOT EXISTS iceberg.analytics;

-- CTAS federado: lee de 4 fuentes y persiste el resultado como tabla Iceberg
CREATE TABLE iceberg.analytics.top_clientes AS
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

-- Ya es una tabla Iceberg consultable como cualquier otra
SELECT * FROM iceberg.analytics.top_clientes ORDER BY gasto_total DESC;

-- Time travel / metadatos que aporta Iceberg
SELECT * FROM iceberg.analytics."top_clientes$snapshots";
SELECT * FROM iceberg.analytics."top_clientes$files";
