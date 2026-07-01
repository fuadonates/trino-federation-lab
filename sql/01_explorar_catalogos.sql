-- ============================================================
-- 01 · Explorar el mundo federado
-- Ejecuta estas líneas una a una desde el Trino CLI o DBeaver.
-- ============================================================

-- ¿Qué fuentes (catálogos) ve Trino?
SHOW CATALOGS;

-- Esquemas y tablas dentro de cada fuente
SHOW SCHEMAS FROM postgresql;
SHOW TABLES  FROM postgresql.shop;
SHOW TABLES  FROM mysql.omnishop;
SHOW TABLES  FROM sqlserver.dbo;
SHOW TABLES  FROM mongodb.omnishop;

-- Un vistazo a cada fuente
SELECT * FROM postgresql.shop.customers   LIMIT 5;
SELECT * FROM mysql.omnishop.orders       LIMIT 5;
SELECT * FROM sqlserver.dbo.products      LIMIT 5;
SELECT * FROM mongodb.omnishop.reviews    LIMIT 5;
