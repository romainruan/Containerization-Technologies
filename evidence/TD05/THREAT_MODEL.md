# TD05 threat model

## Docker daemon

An attacker with daemon socket or host access can replace containers and read
host data. The deployment uses Docker Compose on the trusted host and exposes
neither the daemon socket nor host namespaces to application containers.
Disproof test: inspect mounts and reject a service mounting
`/var/run/docker.sock`.

## PostgreSQL network

The database is reachable only on the internal `data` network and has no host
port publication. The API is allowed on `data`; the proxy is limited to `edge`.
Disproof test: inspect port bindings and require empty bindings for PostgreSQL
and the API.

## Password file

The password is stored in `docker-delivery_course-secret`, mounted read-only in
the API and PostgreSQL containers as
`/run/secrets/postgres_password.txt`. The file is excluded from Git and evidence.
Disproof test: the API can read it; evidence contains no matching secret value.

## API and proxy filesystems

Their roots are read-only, capabilities are dropped, and privilege gain is
disabled. Narrow tmpfs mounts support runtime temporary data. The tradeoff is
more complex container startup and no general-purpose writable application
filesystem. Disproof test: UID 10001/101 operations are still available and a
root write under `/app` fails with `Read-only file system`.

## Image identity

A mutable tag could deploy a different image. The running API is checked against
the immutable GHCR `@sha256` coordinate and `/version.git_sha`.
Disproof test: mismatch the registry coordinate or OCI revision and reject it.

## Python runtime dependency

The image includes Python packages and OS packages. Trivy records an exact
SBOM and an unfiltered vulnerability report for the exported image tar.
Disproof test: a fixed package finding would still be considered if a new
rebuild changes the digest.
