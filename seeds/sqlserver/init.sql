-- Fuente SQL Server: CATÁLOGO de productos + INVENTARIO
IF DB_ID('omnishop') IS NULL
    CREATE DATABASE omnishop;
GO

USE omnishop;
GO

IF OBJECT_ID('dbo.products', 'U') IS NOT NULL DROP TABLE dbo.products;
IF OBJECT_ID('dbo.inventory', 'U') IS NOT NULL DROP TABLE dbo.inventory;
GO

CREATE TABLE dbo.products (
    product_id   INT PRIMARY KEY,
    name         NVARCHAR(100) NOT NULL,
    category     NVARCHAR(40)  NOT NULL,
    brand        NVARCHAR(40)  NOT NULL,
    list_price   DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.inventory (
    product_id   INT NOT NULL,
    warehouse    NVARCHAR(20) NOT NULL,
    stock_units  INT NOT NULL,
    PRIMARY KEY (product_id, warehouse)
);
GO

INSERT INTO dbo.products (product_id, name, category, brand, list_price) VALUES
    (10, N'Notebook Pro 14',   N'Computers',   N'Acme',   799.00),
    (20, N'Mouse Inalambrico',  N'Accessories', N'Acme',    29.90),
    (30, N'Monitor 27 4K',      N'Displays',    N'Vision',  149.00),
    (40, N'Teclado Mecanico',   N'Accessories', N'KeyCo',    59.90),
    (50, N'Workstation X',      N'Computers',   N'Vision', 1199.00);

INSERT INTO dbo.inventory (product_id, warehouse, stock_units) VALUES
    (10, N'Santiago', 12), (10, N'Lima', 5),
    (20, N'Santiago', 200),(20, N'Bogota', 80),
    (30, N'Santiago', 30), (30, N'Lima', 15),
    (40, N'Santiago', 150),(40, N'Bogota', 60),
    (50, N'Santiago', 4);
GO
