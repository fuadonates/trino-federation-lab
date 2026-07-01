FROM apache/superset:latest

USER root
# Driver SQLAlchemy para conectar Superset a Trino
RUN pip install --no-cache-dir "trino[sqlalchemy]"

COPY bootstrap.sh /app/bootstrap.sh
RUN chmod +x /app/bootstrap.sh

USER superset
ENTRYPOINT ["/app/bootstrap.sh"]
