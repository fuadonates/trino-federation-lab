-- Reseñas desde MongoDB (documentos)
select
    product_id,
    customer_id,
    rating,
    comment,
    review_date
from mongodb.omnishop.reviews
