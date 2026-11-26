#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh

mkdir -p backups evidence/TD03
backup="backups/td03.dump"
temporary="$(mktemp backups/.td03.dump.XXXXXX)"
trap 'rm -f "$temporary"' EXIT

postgres_container="${POSTGRES_CONTAINER:-postgres}"
if ! docker inspect "$postgres_container" >/dev/null 2>&1; then
  postgres_container="docker-delivery-postgres-1"
fi
docker inspect "$postgres_container" >/dev/null

docker exec "$postgres_container" pg_dump --format=custom --dbname=delivery --username=delivery \
  >"$temporary"
test -s "$temporary"

docker exec -i --user postgres "$postgres_container" pg_restore --list <"$temporary" >/dev/null
mv "$temporary" "$backup"
trap - EXIT

sha256sum "$backup" >evidence/TD03/backup.sha256
echo "PASS: backup created, archive-listed and checksummed"
