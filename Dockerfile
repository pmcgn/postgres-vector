FROM postgres:18.7-bookworm

ARG VCHORD_VERSION=1.1.1
# Set automatically by BuildKit (amd64 / arm64)
ARG TARGETARCH

# pgvector comes from the PGDG apt repo that the official image already has configured;
# VectorChord is installed from its official .deb release.
RUN set -eux; \
    arch="${TARGETARCH:-$(dpkg --print-architecture)}"; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    curl -fsSL -o /tmp/vchord.deb \
        "https://github.com/tensorchord/VectorChord/releases/download/${VCHORD_VERSION}/postgresql-${PG_MAJOR}-vchord_${VCHORD_VERSION}-1_${arch}.deb"; \
    apt-get install -y --no-install-recommends \
        "postgresql-${PG_MAJOR}-pgvector" \
        /tmp/vchord.deb; \
    rm -f /tmp/vchord.deb; \
    apt-get purge -y --auto-remove curl; \
    rm -rf /var/lib/apt/lists/*

# Enable both extensions when a fresh data directory is initialised.
# (CASCADE also creates the "vector" extension, which vchord depends on.)
RUN printf '%s\n' \
        'CREATE EXTENSION IF NOT EXISTS vector;' \
        'CREATE EXTENSION IF NOT EXISTS vchord CASCADE;' \
        > /docker-entrypoint-initdb.d/00-extensions.sql

# VectorChord must be preloaded.
CMD ["postgres", "-c", "shared_preload_libraries=vchord"]
