#!/usr/bin/env bash
# Corre el mismo .sql en Trino y en Presto y muestra ambos resultados lado a lado.
# Uso:  scripts/compare.sh [ruta_al_sql]
#       (por defecto: sql/06_trino_vs_presto.sql)
set -euo pipefail

SQL_FILE="${1:-sql/06_trino_vs_presto.sql}"
[ -f "$SQL_FILE" ] || { echo "No existe: $SQL_FILE" >&2; exit 1; }
QUERY="$(cat "$SQL_FILE")"

echo "======================= TRINO  (localhost:8080) ======================="
docker compose exec -T trino trino --execute "$QUERY"

echo "======================= PRESTO (localhost:8090) ======================="
docker compose exec -T presto presto-cli --execute "$QUERY"
