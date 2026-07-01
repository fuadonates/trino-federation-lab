-- Catálogo de productos desde SQL Server
select
    product_id,
    name as product_name,
    category,
    brand,
    list_price
from sqlserver.dbo.products
