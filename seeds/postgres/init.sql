-- Fuente PostgreSQL: maestro de CLIENTES
CREATE SCHEMA IF NOT EXISTS shop;

CREATE TABLE shop.customers (
    customer_id  INT PRIMARY KEY,
    full_name    VARCHAR(100)  NOT NULL,
    email        VARCHAR(120)  NOT NULL,
    country      VARCHAR(40)   NOT NULL,
    segment      VARCHAR(20)   NOT NULL,   -- retail | premium | wholesale
    created_at   DATE          NOT NULL
);

INSERT INTO shop.customers (customer_id, full_name, email, country, segment, created_at) VALUES
    (1, 'Fuad Onate',        'fuad@example.com',    'Chile',     'premium',   '2024-01-15'),
    (2, 'Ana Rojas',         'ana@example.com',     'Chile',     'retail',    '2024-02-03'),
    (3, 'Bruno Silva',       'bruno@example.com',   'Brasil',    'wholesale', '2024-02-20'),
    (4, 'Carla Mendez',      'carla@example.com',   'Argentina', 'retail',    '2024-03-11'),
    (5, 'Diego Fuentes',     'diego@example.com',   'Chile',     'premium',   '2024-03-28'),
    (6, 'Elena Vargas',      'elena@example.com',   'Peru',      'retail',    '2024-04-05'),
    (7, 'Felipe Castro',     'felipe@example.com',  'Chile',     'wholesale', '2024-04-19'),
    (8, 'Gabriela Nunez',    'gaby@example.com',    'Colombia',  'premium',   '2024-05-02');
