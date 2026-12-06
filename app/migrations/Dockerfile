# Base image: PostgreSQL 17 (provides the psql client)
FROM public.ecr.aws/docker/library/postgres:17

LABEL org.opencontainers.image.title="cirp-migrations" \
      org.opencontainers.image.description="CIRP one-off database migrations (PostGIS + schema)" \
      org.opencontainers.image.authors="Manzi Mupende"

# Amazon RDS certificate bundle, so psql can verify it is really talking to RDS
ADD --chmod=644 https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem /certs/rds-global-bundle.pem
COPY --chmod=644 sql/ /migrations/

# Run as the unprivileged postgres user, not root
USER postgres

# Replace the image's server start-up script: this image only runs the client
ENTRYPOINT []
CMD ["sh", "-c", "psql \"host=$DB_HOST port=$DB_PORT dbname=$DB_NAME user=$DB_USER sslmode=verify-full sslrootcert=/certs/rds-global-bundle.pem\" -f /migrations/001_init.sql"]
