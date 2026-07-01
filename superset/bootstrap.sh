#!/usr/bin/env bash
# Inicializa la metadata de Superset (SQLite interno) y arranca el servidor.
set -e

superset db upgrade

superset fab create-admin \
  --username "${SUPERSET_ADMIN_USER:-admin}" \
  --firstname Admin \
  --lastname Lab \
  --email admin@lab.local \
  --password "${SUPERSET_ADMIN_PASSWORD:-admin}" || true

superset init

exec gunicorn \
  --bind 0.0.0.0:8088 \
  --workers 3 \
  --timeout 120 \
  "superset.app:create_app()"
