-- Detalle de pedidos desde MySQL
select
    order_id,
    product_id,
    quantity,
    unit_price,
    quantity * unit_price as line_total
from mysql.omnishop.order_items
