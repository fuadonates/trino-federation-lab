# Trino Federation Lab — rama `feat/presto` (Trino **+ Presto**)

> **Esta rama** agrega **PrestoDB** como segundo motor, junto a Trino, sobre las
> **mismas fuentes**. Así corres el mismo SQL federado en los dos motores y los
> comparas. La guía específica de Presto está en **[presto/README.md](presto/README.md)**.
> (En `main` el lab es solo Trino.)

Mini-proyecto para practicar **Trino** y **Presto** ejecutando **un solo SQL
federado** sobre 4 motores distintos. Con Trino además se escribe en un **data
lake Iceberg** (sobre SeaweedFS) y en un **data warehouse DuckDB**, y hay **BI en
Superset** — todo open source y en Docker.

```
                         ┌──────────────────────────┐
   PostgreSQL (clientes) │        TRINO  :8080      │◄── Superset / dbt / CLI
   MySQL      (pedidos)  │   ───────────────────    │
   SQL Server (catálogo) │        PRESTO :8090      │◄── presto-cli
   MongoDB    (reseñas)  │  (dos motores, un lab)   │
                         └──────┬────────────┬──────┘
                     CTAS / dbt │            │ CTAS / INSERT   (solo Trino)
                                ▼            ▼
             Iceberg REST + SeaweedFS      DuckDB (archivo .duckdb)
                 ← DATA LAKE →             ← DATA WAREHOUSE →
```

## Stack

| Pieza | Servicio | Rol | Puerto |
|---|---|---|---|
| **Trino** | `trino` | Motor de consultas federadas | 8080 |
| **Presto** | `presto` | Motor hermano (mismas fuentes) — ver [presto/](presto/README.md) | 8090 |
| PostgreSQL | `postgres` | Fuente: clientes | 5432 |
| MySQL | `mysql` | Fuente: pedidos + detalle | 3307 → 3306 |
| SQL Server | `sqlserver` | Fuente: productos + inventario | 1433 |
| MongoDB | `mongo` | Fuente: reseñas (documentos) | 27017 |
| SeaweedFS | `seaweedfs` | Object storage S3 del lake | 8333 / 8888 / 9333 |
| Iceberg REST | `iceberg-rest` | Catálogo Iceberg | 8181 |
| **DuckDB** | *(embebido en Trino)* | Data warehouse donde Trino escribe | — |
| Superset | `superset` | Dashboards sobre Trino | 8088 |
| dbt-trino | *(local, uv)* | Transformaciones versionadas | — |

> **Lake vs. Warehouse en este lab:** el catálogo `iceberg` escribe archivos en el
> object storage (SeaweedFS) → *data lake*. El catálogo `duckdb` escribe en un
> motor columnar embebido en un solo archivo → *data warehouse*. Trino escribe en
> ambos con el mismo SQL; solo cambia el catálogo destino.

## Trino + Presto (lo propio de esta rama)

Presto y Trino vienen del mismo Presto original de Facebook (se bifurcaron en
2019). Aquí ambos federan **las mismas 4 fuentes**, así corres el mismo SQL en
los dos y compruebas que son casi idénticos:

```bash
docker compose exec -T trino  trino     --execute "$(cat sql/02_join_federado.sql)"
docker compose exec -T presto presto-cli --execute "$(cat sql/02_join_federado.sql)"
```

Mismo resultado, misma sintaxis. Presto **no** trae los catálogos `duckdb` ni
`iceberg` (son específicos de Trino en este lab). Detalles, diferencias de
configuración y ejemplos: **[presto/README.md](presto/README.md)**.

## Requisitos

- Docker + Docker Compose v2 (ya instalados en este entorno).
- ~6 GB de RAM libres para los contenedores (SQL Server es el más pesado).
- Para dbt: `uv` (ya instalado).

## Arranque rápido

```bash
cd ~/Documents/trino-federation-lab
cp .env.example .env
docker compose up -d --build
```

La primera vez tarda unos minutos (descarga imágenes + build de Superset + los
seeds). Verifica que todo está sano:

```bash
docker compose ps
docker compose logs -f trino
```

### 1. Consultas federadas (lo esencial)

Abre el Trino CLI y lanza las consultas de ejemplo:

```bash
docker compose exec trino trino
```

```sql
SHOW CATALOGS;                            -- deberías ver los 7 catálogos
```

Luego copia/pega desde los scripts (o pásalos enteros):

```bash
docker compose exec -T trino trino < sql/01_explorar_catalogos.sql
docker compose exec -T trino trino < sql/02_join_federado.sql     # ← el JOIN sobre 4 RDBMS
docker compose exec -T trino trino < sql/03_iceberg_lakehouse.sql # ← escribe en el data lake
docker compose exec -T trino trino < sql/04_duckdb_warehouse.sql  # ← escribe en el warehouse
```

- **`sql/02_join_federado.sql`** es el momento clave: un `JOIN` entre PostgreSQL,
  MySQL, SQL Server y MongoDB en una sola sentencia.
- **`sql/03_iceberg_lakehouse.sql`** hace un `CREATE TABLE AS` que persiste el
  resultado federado como tabla Iceberg (data lake sobre SeaweedFS, con time travel).
- **`sql/04_duckdb_warehouse.sql`** hace `CREATE TABLE AS` + `INSERT` escribiendo
  en DuckDB (data warehouse embebido). Misma idea, distinto destino.

### 2. UI web de Trino

<http://localhost:8080> (usuario cualquiera, sin contraseña) — verás las queries,
su plan de ejecución y las etapas distribuidas.

### 3. dbt (transformaciones)

```bash
cd dbt
uv sync                                   # instala dbt-trino
DBT_PROFILES_DIR=. uv run dbt debug       # verifica conexión a Trino
DBT_PROFILES_DIR=. uv run dbt run         # construye el mart en Iceberg
```

Construye `iceberg.analytics.customer_order_summary` combinando las 4 fuentes.
Los modelos `staging/` son efímeros (CTEs); el `mart/` se materializa en Iceberg.

### 4. Superset (BI)

<http://localhost:8088> — login `admin` / `admin` (configurable en `.env`).

Para conectar Superset a Trino: **Settings → Database Connections → + Database**,
elige *Trino* y usa esta URI:

```
trino://trino@trino:8080/iceberg
```

(usa el nombre de red interno `trino`, no `localhost`). Cambia el catálogo final
por `postgresql`, `mysql`, etc. según lo que quieras explorar. Después crea un
dataset sobre `iceberg.analytics.customer_order_summary` y arma un dashboard.

### 5. DuckDB (el data warehouse)

Trino escribe en DuckDB con el catálogo `duckdb` (ver `sql/04`). El archivo vive
en el volumen `duckdbdata` dentro del contenedor de Trino
(`/data/duckdb/warehouse.duckdb`). Para inspeccionarlo con el CLI de DuckDB **sin
chocar con el lock de Trino**, ábrelo en modo solo-lectura:

```bash
docker compose exec trino sh -c \
  'duckdb -readonly /data/duckdb/warehouse.duckdb "SELECT * FROM main.ventas_por_cliente"' \
  2>/dev/null || echo "Si el CLI duckdb no está en la imagen, consúltalo vía Trino: SELECT * FROM duckdb.main.ventas_por_cliente"
```

> DuckDB es de **un solo escritor**: mientras Trino tiene el archivo abierto, otro
> proceso solo puede leerlo en modo `-readonly`. Lo normal en el lab es
> escribir y leer todo a través de Trino (`duckdb.main.<tabla>`).

### 6. SeaweedFS (ver los archivos del lake)

- **Filer UI:** <http://localhost:8888> — navega el bucket `warehouse` para ver los
  ficheros Parquet + metadata que escribe Iceberg.
- **Master UI:** <http://localhost:9333> — estado del clúster de almacenamiento.
- Credenciales S3 (para `mc`, DBeaver, etc.): `datalake` / `datalake12345` en el
  endpoint <http://localhost:8333>.

## Modelo de datos (escenario e-commerce "OmniShop")

| Fuente | Tabla | Clave que cruza |
|---|---|---|
| PostgreSQL `shop.customers` | clientes | `customer_id` |
| MySQL `omnishop.orders` / `order_items` | pedidos y líneas | `customer_id`, `product_id` |
| SQL Server `dbo.products` / `dbo.inventory` | catálogo y stock | `product_id` |
| MongoDB `omnishop.reviews` | reseñas | `product_id`, `customer_id` |

## Ideas para seguir practicando

- Añade el connector `tpch` (ya configurado) y compara un plan de query grande:
  `EXPLAIN SELECT ... FROM tpch.sf1.orders ...`.
- Usa `EXPLAIN (TYPE DISTRIBUTED)` para ver cómo Trino empuja predicados a cada
  fuente (*predicate pushdown*).
- Materializa incrementalmente en Iceberg con dbt (`+materialized: incremental`).
- Escribe la misma tabla en el lake (`iceberg`) y en el warehouse (`duckdb`) y
  compara: `EXPLAIN` de un `SELECT` sobre cada uno.
- Conecta DBeaver al `jdbc:trino://localhost:8080`.

## Comandos útiles

```bash
docker compose ps               # estado
docker compose logs -f trino    # logs de Trino
docker compose down             # parar
docker compose down -v          # parar + BORRAR datos
```

## Notas / troubleshooting

- **Credenciales**: los catálogos de Trino en `trino/etc/catalog/*.properties`
  tienen las contraseñas hardcodeadas iguales a los valores por defecto de
  `.env.example`. Las claves S3 viven además en `seaweedfs/s3.json`. Si cambias
  `.env`, actualiza también esos archivos.
- **Permisos de DuckDB**: el volumen lo crea Docker como `root` pero Trino corre
  como uid 1000; el servicio `duckdb-init` hace `chown` antes de arrancar Trino.
  Si vieras `Permission denied` sobre `/data/duckdb`, revisa que ese init corrió.
- **DuckDB (un solo escritor)**: Trino mantiene el archivo `.duckdb` bloqueado.
  Para leerlo desde fuera usa modo `-readonly`, o simplemente consúltalo vía Trino
  (`SELECT * FROM duckdb.main.<tabla>`). Si el connector de tu versión de Trino
  fuera de solo-lectura, usa el catálogo `iceberg` para las escrituras.
- **SeaweedFS**: si `iceberg-rest` no arranca, revisa que el bucket `warehouse`
  se creó (`docker compose logs seaweedfs-init`) y que las claves S3 coinciden en
  `seaweedfs/s3.json`, `.env` e `iceberg.properties`.
- **Puerto de MySQL**: se publica en el host como **3307** (no 3306) para no
  chocar con otros MySQL locales (p.ej. el de almanaq). Desde herramientas del
  host conéctate a `localhost:3307`; dentro de la red Docker sigue siendo
  `mysql:3306`, así que Trino no cambia.
- **SQL Server tarda** en aceptar conexiones (~30-40 s); el servicio
  `sqlserver-init` reintenta hasta 60 veces antes de cargar el esquema.
- **MongoDB + Trino**: el esquema se infiere muestreando. Si añades documentos con
  campos nuevos y no aparecen, elimina la colección `_schema` de esa base.
- **Imágenes `:latest`**: para reproducibilidad real, fija versiones (ej.
  `trinodb/trino:latest` → una release concreta) una vez que todo funcione.
