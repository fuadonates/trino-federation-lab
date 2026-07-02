-- ============================================================
-- 06 · Misma consulta federada para Trino Y Presto
-- SQL idéntico (nombres catalogo.esquema.tabla) que corre igual en ambos motores.
-- Córrela en cada uno y compara — deben dar el MISMO resultado:
--
--   docker compose exec -T trino  trino      --execute "$(cat sql/06_trino_vs_presto.sql)"
--   docker compose exec -T presto presto-cli --execute "$(cat sql/06_trino_vs_presto.sql)"
--
-- O usa el atajo:  scripts/compare.sh
-- ============================================================
SELECT c.country AS pais,
       COUNT(DISTINCT o.order_id)     AS pedidos,
       SUM(oi.quantity*oi.unit_price) AS ingresos
FROM postgresql.shop.customers c
JOIN mysql.omnishop.orders o       ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.country
ORDER BY ingresos DESC
