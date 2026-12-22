FROM postgres:19.0-trixie

ARG PGVECTOR_VERSION=1.0.0
ARG VCHORD_VERSION=1.5.0
# Set automatically by BuildKit (amd64 / arm64)
ARG TARGETARCH

# pgvector comes from the PGDG apt repo that the official image already has configured,
# pinned to PGVECTOR_VERSION (any Debian package revision of that version).
# The PGDG archive repo is added so the pinned version stays installable after
# newer releases replace it in the main repo.
# VectorChord is installed from the .deb release of the pgsty/vchord fork (the only source with PG 19 builds).
RUN set -eux; \
    arch="${TARGETARCH:-$(dpkg --print-architecture)}"; \
    codename="$(. /etc/os-release && echo "$VERSION_CODENAME")"; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    echo "deb [ signed-by=/usr/local/share/keyrings/postgres.gpg.asc ] https://apt-archive.postgresql.org/pub/repos/apt ${codename}-pgdg-archive main" \
        > /etc/apt/sources.list.d/pgdg-archive.list; \
    apt-get update; \
    curl -fsSL -o /tmp/vchord.deb \
        "https://github.com/pgsty/vchord/releases/download/${VCHORD_VERSION}/postgresql-${PG_MAJOR}-vchord_${VCHORD_VERSION}-1_${arch}.deb"; \
    apt-get install -y --no-install-recommends \
        "postgresql-${PG_MAJOR}-pgvector=${PGVECTOR_VERSION}-*" \
        /tmp/vchord.deb; \
    rm -f /etc/apt/sources.list.d/pgdg-archive.list; \
    rm -f /tmp/vchord.deb; \
    apt-get purge -y --auto-remove curl; \
    rm -rf /var/lib/apt/lists/*

# Enable both extensions when a fresh data directory is initialised.
# (CASCADE also creates the "vector" extension, which vchord depends on.)
RUN printf '%s\n' \
        'CREATE EXTENSION IF NOT EXISTS vector;' \
        'CREATE EXTENSION IF NOT EXISTS vchord CASCADE;' \
        > /docker-entrypoint-initdb.d/00-extensions.sql

# VectorChord must be preloaded. Set it in the config template that initdb copies into
# every new cluster, so the entrypoint's temporary init server (which runs the
# /docker-entrypoint-initdb.d scripts) has it too, regardless of the command line.
RUN set -eux; \
    sample=/usr/share/postgresql/postgresql.conf.sample; \
    grep -qE "^#?shared_preload_libraries" "$sample"; \
    sed -ri "s/^#?(shared_preload_libraries)\s*=.*/\1 = 'vchord'/" "$sample"; \
    grep -E "^shared_preload_libraries = 'vchord'" "$sample"

CMD ["postgres", "-c", "shared_preload_libraries=vchord"]
