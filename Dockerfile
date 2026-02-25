FROM postgis/postgis:15-3.3

# Install additional extensions
RUN apt-get update && apt-get install -y \
    postgresql-15-cron \
    && rm -rf /var/lib/apt/lists/*

# Copy init scripts
COPY init-scripts/ /docker-entrypoint-initdb.d/

# Create schemas directory
RUN mkdir -p /schemas

# Set ownership
RUN chown -R postgres:postgres /docker-entrypoint-initdb.d /schemas

# Expose PostgreSQL port
EXPOSE 5432

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD pg_isready -U ${POSTGRES_USER:-smokeshop} || exit 1
