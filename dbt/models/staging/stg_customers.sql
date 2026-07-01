-- Clientes desde PostgreSQL
select
    customer_id,
    full_name,
    email,
    country,
    segment,
    created_at
from postgresql.shop.customers
