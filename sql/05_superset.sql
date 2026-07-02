-- ============================================================
-- 05 · Consultas para Superset SQL Lab (o el Trino CLI)
-- Todas usan nombres completos catalogo.esquema.tabla, así funcionan desde
-- CUALQUIER conexión de Superset sin importar el catálogo por defecto.
-- ============================================================

-- ------------------------------------------------------------
-- A. Exploración
-- ------------------------------------------------------------

-- SHOW TABLES global: todas las tablas de TODOS los catálogos en una query.
-- system.jdbc.tables es la vista de metadatos que Trino arma preguntando a cada
-- fuente. (SHOW TABLES normal es de un solo esquema.)
SELECT table_cat AS catalogo, table_schem AS esquema, table_name AS tabla
FROM system.jdbc.tables
WHERE table_cat NOT IN ('system', 'tpch')            -- quita tpch: tiene muchos scale factors
  AND table_schem NOT IN ('information_schema', 'pg_catalog', 'sys', 'system')
ORDER BY 1, 2, 3;

-- Todas las COLUMNAS de todo (misma idea):
-- SELECT table_cat, table_schem, table_name, column_name, type_name
-- FROM system.jdbc.columns WHERE table_cat NOT IN ('system','tpch');


-- ------------------------------------------------------------
-- B. Métricas de negocio (buenas para gráficos)
-- ------------------------------------------------------------

-- 1. Ingresos por país  [Bar chart]
SELECT c.country, SUM(oi.quantity*oi.unit_price) AS ingresos
FROM postgresql.shop.customers c
JOIN mysql.omnishop.orders o       ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.country ORDER BY ingresos DESC;

-- 2. Ingresos por categoría de producto  [Pie chart]
SELECT p.category, SUM(oi.quantity*oi.unit_price) AS ingresos, SUM(oi.quantity) AS unidades
FROM mysql.omnishop.order_items oi
JOIN sqlserver.dbo.products p ON p.product_id = oi.product_id
GROUP BY p.category ORDER BY ingresos DESC;

-- 3. Rendimiento por canal (web/app/store)  [Bar chart]
SELECT o.channel,
       COUNT(DISTINCT o.order_id)     AS pedidos,
       SUM(oi.quantity*oi.unit_price) AS ingresos
FROM mysql.omnishop.orders o
JOIN mysql.omnishop.order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY o.channel ORDER BY ingresos DESC;

-- 4. Ticket promedio por segmento de cliente  [Bar chart]
SELECT c.segment,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(oi.quantity*oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS ticket_promedio
FROM postgresql.shop.customers c
JOIN mysql.omnishop.orders o       ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.segment ORDER BY ticket_promedio DESC;

-- 5. Ingresos por mes  [Time-series / Line chart, columna temporal = mes]
SELECT date_trunc('month', o.order_date) AS mes,
       SUM(oi.quantity*oi.unit_price)    AS ingresos
FROM mysql.omnishop.orders o
JOIN mysql.omnishop.order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY date_trunc('month', o.order_date) ORDER BY mes;


-- ------------------------------------------------------------
-- C. Federación total (las 4 fuentes en un query)
-- ------------------------------------------------------------

-- 6. Producto: vendido + stock + rating  [Table / Mixed chart]
SELECT p.name AS producto, p.brand AS marca,
       SUM(oi.quantity)                        AS unidades_vendidas,
       COALESCE(inv.stock_total, 0)            AS stock,
       ROUND(AVG(CAST(r.rating AS double)), 2) AS rating_medio
FROM sqlserver.dbo.products p
JOIN mysql.omnishop.order_items oi ON oi.product_id = p.product_id
LEFT JOIN (SELECT product_id, SUM(stock_units) AS stock_total
           FROM sqlserver.dbo.inventory GROUP BY product_id) inv ON inv.product_id = p.product_id
LEFT JOIN mongodb.omnishop.reviews r ON r.product_id = p.product_id
GROUP BY p.name, p.brand, inv.stock_total
ORDER BY unidades_vendidas DESC;

-- 7. Gasto vs. satisfacción por cliente  [Scatter plot: X=gasto, Y=rating]
SELECT c.full_name AS cliente, c.country,
       SUM(oi.quantity*oi.unit_price)          AS gasto,
       ROUND(AVG(CAST(r.rating AS double)), 2) AS rating_medio
FROM postgresql.shop.customers c
JOIN mysql.omnishop.orders o       ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
LEFT JOIN mongodb.omnishop.reviews r ON r.customer_id = c.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.full_name, c.country ORDER BY gasto DESC;

-- 8. Clientes sin pedidos (anti-join)  [Table]
SELECT c.full_name, c.country, c.segment
FROM postgresql.shop.customers c
LEFT JOIN mysql.omnishop.orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;


-- ------------------------------------------------------------
-- D. Lo ya materializado (data warehouse y data lake)
-- ------------------------------------------------------------
SELECT * FROM duckdb.main.ventas_por_cliente ORDER BY gasto_total DESC;   -- warehouse DuckDB
SELECT * FROM iceberg.analytics.top_clientes  ORDER BY gasto_total DESC;  -- data lake Iceberg


-- ------------------------------------------------------------
-- E. Escala real con TPC-H (datos sintéticos, ~1.5M pedidos en sf1)
-- ------------------------------------------------------------

-- 9. Ingresos por segmento de mercado  [Bar chart]
-- Corre esto y mira la UI de Trino (localhost:8080): verás la query partida en
-- stages/splits. Sube a tpch.sf10.* para ~15M filas.
SELECT c.mktsegment, ROUND(SUM(o.totalprice)/1e6, 1) AS ingresos_millones
FROM tpch.sf1.customer c
JOIN tpch.sf1.orders o ON o.custkey = c.custkey
GROUP BY c.mktsegment ORDER BY ingresos_millones DESC;
