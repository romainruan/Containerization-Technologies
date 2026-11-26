#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/course-env.sh
. ./release.env

SQL_FILE="$PWD/db/init/001-schema.sql" 

for container in postgres delivery-api; do
  if docker inspect "$container" >/dev/null 2>&1; then
    lab="$(docker inspect --format '{{index .Config.Labels "course.lab"}}' "$container")"
    environment="$(docker inspect --format '{{index .Config.Labels "course.environment"}}' "$container")"
    if [[ "$lab" != TD03 || "$environment" != course-lab ]]; then
      echo "ERROR: refusing to replace unlabelled or foreign container: $container" >&2
      exit 1
    fi
    docker rm -f "$container" >/dev/null
  fi
done

if docker ps -q --filter volume=td03-postgres-data | grep -q .; then
  echo "ERROR: td03-postgres-data is mounted by another running container" >&2
  exit 1
fi

if ! docker network inspect td03-private >/dev/null 2>&1; then
  docker network create --driver bridge \
    --label course.lab=TD03 --label course.environment=course-lab td03-private >/dev/null
else
  lab="$(docker network inspect --format '{{index .Labels "course.lab"}}' td03-private)"
  environment="$(docker network inspect --format '{{index .Labels "course.environment"}}' td03-private)"
  if [[ "$lab" != TD03 || "$environment" != course-lab ]]; then
    echo "ERROR: refusing to use an unlabelled or foreign network: td03-private" >&2
    exit 1
  fi
fi

docker run -d --name postgres --network td03-private \
  --label course.lab=TD03 --label course.environment=course-lab \
  --memory 512m --cpus 1 --pids-limit 200 \
  --volume td03-postgres-data:/var/lib/postgresql/data \
  --volume "$SQL_FILE:/docker-entrypoint-initdb.d/01-init.sql:ro" \
  --volume docker-delivery_course-secret:/run/secrets:ro \
  --env POSTGRES_DB=delivery --env POSTGRES_USER=delivery \
  --env POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password.txt \
  "$POSTGRES_IMAGE"

until docker exec postgres pg_isready -h 127.0.0.1 -U delivery -d delivery >/dev/null 2>&1; do
  echo "attente de PostgreSQL..."
  sleep 2
done

docker run -d --name delivery-api --network td03-private \
  --label course.lab=TD03 --label course.environment=course-lab \
  --memory 256m --cpus 0.5 --pids-limit 100 \
  --group-add 20001 \
  --volume docker-delivery_course-secret:/run/secrets:ro \
  --env DATABASE_HOST=postgres --env DATABASE_PORT=5432 \
  --env POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password.txt \
  "$DELIVERY_API_IMAGE"

echo "Services lancés"
