// Fuente MongoDB: RESEÑAS de productos (documentos)
// Se ejecuta automáticamente al primer arranque del contenedor.
db = db.getSiblingDB('omnishop');

db.reviews.insertMany([
  { product_id: 10, customer_id: 1, rating: 5, comment: 'Excelente notebook', review_date: '2024-05-20' },
  { product_id: 10, customer_id: 4, rating: 4, comment: 'Buena pero cara',     review_date: '2024-05-25' },
  { product_id: 20, customer_id: 2, rating: 3, comment: 'Cumple',              review_date: '2024-05-18' },
  { product_id: 30, customer_id: 1, rating: 5, comment: 'Colores increibles',  review_date: '2024-06-02' },
  { product_id: 30, customer_id: 5, rating: 4, comment: 'Muy nitido',          review_date: '2024-06-12' },
  { product_id: 40, customer_id: 7, rating: 5, comment: 'Switches perfectos',  review_date: '2024-06-27' },
  { product_id: 50, customer_id: 8, rating: 4, comment: 'Potente',             review_date: '2024-06-30' },
  { product_id: 50, customer_id: 4, rating: 2, comment: 'Se calienta',         review_date: '2024-06-08' }
]);

print('Mongo: ' + db.reviews.countDocuments() + ' reseñas insertadas.');
