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

# 1 worker + hilos: la metadata de Superset es SQLite y no tolera escrituras
# concurrentes de varios workers (causa el error "Unable to migrate query editor
# state to backend"). Con gthread hay concurrencia sin múltiples procesos.
exec gunicorn \
  --bind 0.0.0.0:8088 \
  --workers 1 \
  --worker-class gthread \
  --threads 8 \
  --timeout 120 \
  "superset.app:create_app()"
