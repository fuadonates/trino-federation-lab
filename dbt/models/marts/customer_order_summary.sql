-- MART FEDERADO: una fila por cliente, combinando las 4 fuentes.
--   clientes (PostgreSQL) + pedidos/detalle (MySQL) + productos (SQL Server)
--   + reseñas (MongoDB), materializado como tabla Iceberg en el data lake.
with items as (
    select
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.line_total,
        p.category,
        p.brand
    from {{ ref('stg_order_items') }} oi
    join {{ ref('stg_products') }} p on p.product_id = oi.product_id
),

orders_enriched as (
    select
        o.customer_id,
        o.order_id,
        o.status,
        i.line_total,
        i.quantity
    from {{ ref('stg_orders') }} o
    join items i on i.order_id = o.order_id
    where o.status <> 'cancelled'
),

review_stats as (
    select
        customer_id,
        avg(cast(rating as double)) as avg_rating_given,
        count(*)                    as reviews_written
    from {{ ref('stg_reviews') }}
    group by customer_id
)

select
    c.customer_id,
    c.full_name,
    c.country,
    c.segment,
    count(distinct oe.order_id)          as num_orders,
    coalesce(sum(oe.line_total), 0)      as total_spent,
    coalesce(sum(oe.quantity), 0)        as total_units,
    rs.reviews_written,
    rs.avg_rating_given
from {{ ref('stg_customers') }} c
left join orders_enriched oe on oe.customer_id = c.customer_id
left join review_stats    rs on rs.customer_id = c.customer_id
group by
    c.customer_id, c.full_name, c.country, c.segment,
    rs.reviews_written, rs.avg_rating_given
