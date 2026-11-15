# postgres-vector

| Component   | Version | Upstream build date | Source                                   |
| ----------- | ------- | ------------------- | ---------------------------------------- |
| PostgreSQL  | 18.7    | 2026-11-12          | `postgres:18.7-bookworm` (Docker Hub)    |
| pgvector    | 0.8.7   | 2026-10-01          | PGDG apt repo (`postgresql-18-pgvector`) |
| VectorChord | 1.1.1   | 2026-02-28          | GitHub release `.deb`                    |

Verified on 2026-11-15. All three versions are pinned in the Dockerfile.

## What it does

A Docker image for PostgreSQL with vector search: the official Postgres image plus the
[pgvector](https://github.com/pgvector/pgvector) and
[VectorChord](https://github.com/tensorchord/VectorChord) extensions.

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
