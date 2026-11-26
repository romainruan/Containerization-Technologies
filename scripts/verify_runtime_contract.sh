#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh

api_id="$(docker compose -p docker-delivery ps -q delivery-api)"
proxy_id="$(docker compose -p docker-delivery ps -q proxy)"
postgres_id="$(docker compose -p docker-delivery ps -q postgres)"
test -n "$api_id"
test -n "$proxy_id"
test -n "$postgres_id"

for id in "$api_id" "$proxy_id"; do
  [[ "$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' "$id")" == true ]]
  docker inspect --format '{{json .HostConfig.CapDrop}}' "$id" | grep -q ALL
  docker inspect --format '{{json .HostConfig.SecurityOpt}}' "$id" | grep -q no-new-privileges
done

[[ "$(docker inspect --format '{{.Config.User}}' "$api_id")" == "10001:10001" ]]
docker exec "$api_id" test -r /run/secrets/postgres_password.txt
[[ "$(docker inspect --format '{{json .HostConfig.PortBindings}}' "$api_id")" == *"{}"* ]]
[[ "$(docker inspect --format '{{json .HostConfig.PortBindings}}' "$postgres_id")" == *"{}"* ]]
[[ "$(docker compose -p docker-delivery port proxy 8080)" == 127.0.0.1:* ]]

for id in "$api_id" "$proxy_id" "$postgres_id"; do
  docker inspect --format '{{.HostConfig.Memory}} {{.HostConfig.NanoCpus}} {{.HostConfig.PidsLimit}}' "$id" \
    | grep -E '[1-9][0-9]*'
done

echo "PASS: runtime isolation and least-privilege contract"
