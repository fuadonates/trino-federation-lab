# Presto (PrestoDB) en el lab — rama `feat/presto`

Esta rama agrega **PrestoDB** como motor **hermano de Trino**, federando **las
mismas fuentes** (PostgreSQL, MySQL, SQL Server, MongoDB) + TPC-H. Sirve para
correr el mismo SQL en ambos motores y ver lo parecidos —y distintos— que son.

> No incluye DuckDB ni Iceberg: el connector DuckDB es específico de Trino aquí,
> y el Iceberg de Presto requiere otra configuración (metastore aparte). Esas dos
> capas siguen viviendo solo en Trino.

## Trino vs Presto en dos líneas

Ambos vienen del Presto original de Facebook; en 2019 se bifurcaron (Trino = el
fork de los creadores; PrestoDB = el original, hoy en la Linux Foundation).
Comparten ~90% de SQL y arquitectura (coordinator + workers + connectors), pero
divergieron. Ninguno es superconjunto del otro.

## Levantarlo

```bash
# solo Presto (las fuentes ya deben estar arriba)
docker compose up -d presto

# o todo el stack
docker compose up -d --build
```

| Servicio | UI de monitoreo | Puerto host |
|---|---|---|
| Trino  | http://localhost:8080 | 8080 |
| Presto | http://localhost:8090 | 8090 |

Presto escucha en 8080 **dentro** del contenedor; se publica como **8090** en el
host para no chocar con Trino.

## Consultar Presto (CLI)

El binario dentro del contenedor es `presto-cli`. CLI interactivo:

```bash
docker compose exec presto presto-cli --catalog postgresql --schema shop
```

Una consulta suelta:

```bash
docker compose exec -T presto presto-cli --execute "SHOW CATALOGS"
```

Correr un archivo `.sql` del repo (desde la raíz del proyecto):

```bash
docker compose exec -T presto presto-cli --execute "$(cat sql/02_join_federado.sql)"
```

## Ejemplo: el MISMO SQL en los dos motores

```sql
SELECT c.country, SUM(oi.quantity*oi.unit_price) AS ingresos
FROM postgresql.shop.customers c
JOIN mysql.omnishop.orders o       ON o.customer_id = c.customer_id
JOIN mysql.omnishop.order_items oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.country ORDER BY ingresos DESC;
```

Corre esto en Trino (`localhost:8080`) y en Presto (`localhost:8090`): mismo
resultado, misma sintaxis. Esa es la gracia del ejercicio comparativo.

## Diferencias de configuración que hubo que hacer (Presto vs Trino)

Aunque el SQL es casi igual, la **config del servidor** difiere. Lo que cambió
respecto a `trino/etc/`:

| Tema | Trino (`trino/etc`) | Presto (`presto/etc`) |
|---|---|---|
| Conexión Mongo | `mongodb.connection-url=mongodb://mongo:27017` | `mongodb.seeds=mongo:27017` |
| ID de nodo | autogenerado | `node.id=...` obligatorio en `node.properties` |
| Discovery | implícito | `discovery-server.enabled=true` en `config.properties` |
| Ruta de config en la imagen | `/etc/trino` | `/opt/presto-server/etc` |

Los catálogos de las bases relacionales (postgresql, mysql, sqlserver) usan la
misma sintaxis en ambos.

## Estructura

```
presto/
├── README.md              (este archivo)
└── etc/
    ├── config.properties
    ├── jvm.config
    ├── node.properties
    └── catalog/
        ├── postgresql.properties
        ├── mysql.properties
        ├── sqlserver.properties
        ├── mongodb.properties
        └── tpch.properties
```
