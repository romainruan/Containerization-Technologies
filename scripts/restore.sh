#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh
. ./release.env

backup="${1:-backups/td03.dump}"
test -s "$backup"

postgres_container="${POSTGRES_CONTAINER:-postgres}"
if ! docker inspect "$postgres_container" >/dev/null 2>&1; then
  postgres_container="docker-delivery-postgres-1"
fi
docker inspect "$postgres_container" >/dev/null

mkdir -p evidence/TD03
if [[ -s evidence/TD03/backup.sha256 ]]; then
  sha256sum --check evidence/TD03/backup.sha256
else
  sha256sum "$backup" >evidence/TD03/backup.sha256
fi
docker exec -i --user postgres "$postgres_container" pg_restore --list <"$backup" >/dev/null

suffix="$(date -u +%Y%m%dT%H%M%SZ)"
volume="td03-restore-$suffix"
container="td03-restore-$suffix"

cleanup() {
  docker rm -f "$container" >/dev/null 2>&1 || true
  docker volume rm "$volume" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker volume create "$volume" >/dev/null
docker run -d --name "$container" \
  --label course.lab=TD03 \
  --label course.environment=course-lab \
  --label course.purpose=disposable-restore \
  --network none \
  --memory 512m --cpus 1 --pids-limit 200 \
  --volume "$volume:/var/lib/postgresql/data" \
  --volume docker-delivery_course-secret:/run/secrets:ro \
  --env POSTGRES_DB=delivery \
  --env POSTGRES_USER=delivery \
  --env POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password.txt \
  "$POSTGRES_IMAGE" >/dev/null

until docker exec "$container" pg_isready -h 127.0.0.1 -U delivery -d delivery >/dev/null 2>&1; do
  sleep 1
done

started="$(date +%s)"
docker exec -i --user postgres "$container" pg_restore --clean --if-exists --no-owner --no-acl \
  --username=delivery --dbname=delivery <"$backup"
elapsed="$(( $(date +%s) - started ))"

docker exec "$container" psql -U delivery -d delivery \
  -c 'SELECT id, name, created_at FROM items WHERE name IN ('\''td03-synthetic-row'\'','\''td03-synthetic-item'\'') ORDER BY id;' \
  | tee evidence/TD03/restored-records.txt

docker exec "$postgres_container" psql -U delivery -d delivery \
  -c 'SELECT id, name FROM items ORDER BY id;' \
  | tee evidence/TD03/working-after-restore.txt

printf 'restore_elapsed_seconds=%s\n' "$elapsed" | tee evidence/TD03/restore-result.txt
echo "PASS: backup restored into a disposable container and volume"
