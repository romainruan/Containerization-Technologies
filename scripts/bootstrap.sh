#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh

mkdir -p evidence/TD05
for volume in td03-postgres-data docker-delivery_course-secret; do
  if docker volume inspect "$volume" >/dev/null 2>&1; then
    continue
  fi
  docker volume create --label course.lab=TD03 \
    --label course.environment=course-lab "$volume" >/dev/null
done

test -s secrets/postgres_password
docker run --rm --network none --user 0:0 \
  --mount "type=volume,source=docker-delivery_course-secret,target=/run/secrets" \
  --mount "type=bind,source=$PWD/secrets,target=/source,readonly" \
  "$POSTGRES_IMAGE" \
  sh -c 'install -o 70 -g 20001 -m 0440 /source/postgres_password /run/secrets/postgres_password.txt'

echo "PASS: course data and protected secret volumes are prepared"
