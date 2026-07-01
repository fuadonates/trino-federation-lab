-- Pedidos desde MySQL
select
    order_id,
    customer_id,
    order_date,
    status,
    channel
from mysql.omnishop.orders
