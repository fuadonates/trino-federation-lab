-- Fuente MySQL: PEDIDOS y su detalle
USE omnishop;

CREATE TABLE orders (
    order_id     INT PRIMARY KEY,
    customer_id  INT           NOT NULL,   -- -> postgresql.shop.customers
    order_date   DATE          NOT NULL,
    status       VARCHAR(20)   NOT NULL,   -- paid | shipped | cancelled
    channel      VARCHAR(20)   NOT NULL    -- web | app | store
);

CREATE TABLE order_items (
    order_id    INT NOT NULL,
    product_id  INT NOT NULL,              -- -> sqlserver.dbo.products
    quantity    INT NOT NULL,
    unit_price  DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO orders (order_id, customer_id, order_date, status, channel) VALUES
    (1001, 1, '2024-05-10', 'paid',      'web'),
    (1002, 1, '2024-06-01', 'shipped',   'app'),
    (1003, 2, '2024-05-15', 'paid',      'store'),
    (1004, 3, '2024-05-20', 'shipped',   'web'),
    (1005, 4, '2024-06-05', 'cancelled', 'app'),
    (1006, 5, '2024-06-10', 'paid',      'web'),
    (1007, 5, '2024-06-22', 'paid',      'app'),
    (1008, 7, '2024-06-25', 'shipped',   'store'),
    (1009, 8, '2024-06-28', 'paid',      'web');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1001, 10, 1, 799.00),
    (1001, 20, 2,  29.90),
    (1002, 30, 1, 149.00),
    (1003, 20, 1,  29.90),
    (1004, 10, 3, 799.00),
    (1004, 40, 1,  59.90),
    (1005, 50, 1, 1199.00),
    (1006, 30, 2, 149.00),
    (1007, 10, 1, 799.00),
    (1008, 40, 5,  59.90),
    (1009, 50, 1, 1199.00),
    (1009, 20, 4,  29.90);
