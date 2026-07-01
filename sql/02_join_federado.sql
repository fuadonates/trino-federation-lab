-- ============================================================
-- 02 · EL momento estrella: UN SOLO SQL sobre 4 RDBMS distintos
-- clientes(PostgreSQL) + pedidos(MySQL) + productos(SQL Server) + reseñas(Mongo)
-- ============================================================

-- Detalle de líneas de pedido cruzando las 3 bases relacionales
SELECT
    c.full_name                       AS cliente,
    c.country                         AS pais,
    o.order_id                        AS pedido,
    p.name                            AS producto,
    p.category                        AS categoria,
    oi.quantity                       AS unidades,
    oi.quantity * oi.unit_price       AS total_linea
FROM postgresql.shop.customers  c
JOIN mysql.omnishop.orders      o  ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
JOIN sqlserver.dbo.products     p  ON p.product_id  = oi.product_id
WHERE o.status <> 'cancelled'
ORDER BY total_linea DESC;


-- Gasto total por cliente + nota media que ese cliente ha dado (Mongo)
SELECT
    c.full_name                                   AS cliente,
    c.segment                                     AS segmento,
    SUM(oi.quantity * oi.unit_price)              AS gasto_total,
    ROUND(AVG(CAST(r.rating AS double)), 2)       AS nota_media_dada
FROM postgresql.shop.customers  c
JOIN mysql.omnishop.orders      o  ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
LEFT JOIN mongodb.omnishop.reviews r ON r.customer_id = c.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.full_name, c.segment
ORDER BY gasto_total DESC;


-- Productos más vendidos con su stock actual (SQL Server) y rating medio (Mongo)
SELECT
    p.name                                        AS producto,
    p.brand                                       AS marca,
    SUM(oi.quantity)                              AS unidades_vendidas,
    MAX(inv.stock_total)                          AS stock_total,
    ROUND(AVG(CAST(r.rating AS double)), 2)       AS rating_medio
FROM sqlserver.dbo.products     p
JOIN mysql.omnishop.order_items oi ON oi.product_id = p.product_id
LEFT JOIN (
    SELECT product_id, SUM(stock_units) AS stock_total
    FROM sqlserver.dbo.inventory
    GROUP BY product_id
) inv ON inv.product_id = p.product_id
LEFT JOIN mongodb.omnishop.reviews r ON r.product_id = p.product_id
GROUP BY p.name, p.brand
ORDER BY unidades_vendidas DESC;
