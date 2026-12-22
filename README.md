# postgres-vector

| Component   | Version  | Source                                   |
| ----------- | -------  | ---------------------------------------- |
| PostgreSQL  | 19.0     | `19.0-trixie` (based on Debian 13)       |
| pgvector    | 1.0.0    | PGDG apt repo (`postgresql-19-pgvector`) |
| VectorChord | 1.5.0    | GitHub release `.deb` (`pgsty/vchord`)   |

Verified on 2026-12-22. All three versions are pinned in the Dockerfile.

## What it does

A Docker image for PostgreSQL with vector search: the official Postgres image plus the
[pgvector](https://github.com/pgvector/pgvector) and
[VectorChord](https://github.com/pgsty/vchord) extensions.

- Installs both extensions (amd64 and arm64).
- Starts Postgres with `shared_preload_libraries=vchord`, which VectorChord requires.
- Creates the `vector` and `vchord` extensions in the default database on first start.

## Usage

```sh
docker build -t postgres-vector .
docker run -d --name pg -e POSTGRES_PASSWORD=secret -p 5432:5432 \
  -v pgdata:/var/lib/postgresql postgres-vector
```

To build other extension versions, override the build args:
`docker build --build-arg PGVECTOR_VERSION=x.y.z --build-arg VCHORD_VERSION=x.y.z -t postgres-vector .`

## Releases

Publishing a GitHub release triggers [.github/workflows/release.yml](.github/workflows/release.yml),
which builds the image for amd64 and arm64 and pushes it to the GitHub Container Registry as
`ghcr.io/<owner>/<repo>:<release-tag>` (plus `latest` for non-prereleases).

## Notes

- The extensions are created only when the data directory is empty. On an existing volume, or in
  any additional database, run `CREATE EXTENSION IF NOT EXISTS vchord CASCADE;` yourself.
- If you override the container command, keep `-c shared_preload_libraries=vchord`.
