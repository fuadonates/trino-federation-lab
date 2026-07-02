FROM apache/superset:latest

USER root
# Driver SQLAlchemy para conectar Superset a Trino.
# La imagen usa un virtualenv en /app/.venv gestionado por uv; hay que instalar
# AHÍ (un 'pip install' normal iría al Python del sistema y Superset no lo vería).
RUN uv pip install --python /app/.venv/bin/python --link-mode=copy --no-cache "trino[sqlalchemy]"

COPY bootstrap.sh /app/bootstrap.sh
RUN chmod +x /app/bootstrap.sh

USER superset
ENTRYPOINT ["/app/bootstrap.sh"]
