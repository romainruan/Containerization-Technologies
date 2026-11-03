#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/course-env.sh
. ./release.env

SQL_FILE="$PWD/db/init/001-schema.sql" 

docker rm -f postgres delivery-api 2>/dev/null || true

docker run -d --name postgres --network td03-private \
  --label course.lab=TD03 --label course.environment=course-lab \
  --memory 512m --cpus 1 --pids-limit 200 \
  --volume td03-postgres-data:/var/lib/postgresql/data \
  --volume "$SQL_FILE:/docker-entrypoint-initdb.d/01-init.sql:ro" \
  --volume td03-db-secret:/run/secrets:ro \
  --env POSTGRES_DB=delivery --env POSTGRES_USER=delivery \
  --env POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password \
  "$POSTGRES_IMAGE"

until docker exec postgres pg_isready -h 127.0.0.1 -U delivery -d delivery >/dev/null 2>&1; do
  echo "attente de PostgreSQL..."
  sleep 2
done

docker run -d --name delivery-api --network td03-private \
  --label course.lab=TD03 --label course.environment=course-lab \
  --memory 256m --cpus 0.5 --pids-limit 100 \
  --volume td03-db-secret:/run/secrets:ro \
  --env DATABASE_HOST=postgres --env DATABASE_PORT=5432 \
  --env POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password \
  "$DELIVERY_API_IMAGE"

echo "Services lancés"
