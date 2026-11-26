#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh
if [[ -z "${DELIVERY_API_IMAGE:-}" ]]; then
  . ./release.env
fi

docker compose -p docker-delivery config --quiet

api_id="$(docker compose -p docker-delivery ps -q delivery-api)"
postgres_id="$(docker compose -p docker-delivery ps -q postgres)"
api_image="$(docker inspect --format '{{index .Config.Image}}' "$api_id")"
[[ "$api_image" == *"@sha256:"* ]]
[[ "$api_image" == "$DELIVERY_API_IMAGE" ]]

postgres_network="$(docker inspect --format '{{json .NetworkSettings.Networks}}' "$postgres_id")"
api_network="$(docker inspect --format '{{json .NetworkSettings.Networks}}' "$api_id")"
[[ "$postgres_network" == *'docker-delivery_data'* ]]
[[ "$api_network" == *'docker-delivery_edge'* && "$api_network" == *'docker-delivery_data'* ]]
[[ "$(docker inspect --format '{{json .HostConfig.PortBindings}}' "$postgres_id")" == *"{}"* ]]
[[ "$(docker inspect --format '{{json .HostConfig.PortBindings}}' "$api_id")" == *"{}"* ]]
[[ "$(docker compose -p docker-delivery port proxy 8080)" == 127.0.0.1:* ]]

bash scripts/smoke.sh
item_name="td05-regression-$(date -u +%Y%m%dT%H%M%SZ)"
item_json="$(curl --fail --silent --show-error --max-time 5 \
  -H 'Content-Type: application/json' \
  -d "{\"name\":\"$item_name\"}" \
  "http://127.0.0.1:${COURSE_HTTP_PORT:-8080}/api/items")"
item_id="$(python3 - "$item_json" <<'PY'
import json
import sys
print(json.loads(sys.argv[1])["id"])
PY
)"

docker compose -p docker-delivery up --detach --no-build --force-recreate \
  --wait --wait-timeout 120 delivery-api >/dev/null

readback="$(curl --fail --silent --show-error --max-time 5 \
  "http://127.0.0.1:${COURSE_HTTP_PORT:-8080}/api/items/$item_id")"
python3 - "$item_name" "$readback" <<'PY'
import json
import sys
expected, payload = sys.argv[1], json.loads(sys.argv[2])
if payload.get("name") != expected:
    raise SystemExit(f"persistence mismatch: expected {expected!r}, observed {payload!r}")
PY

docker exec -i "$postgres_id" psql -U delivery -d delivery \
  -v item_id="$item_id" -v item_name="$item_name" <<'SQL'
DELETE FROM items WHERE id = :'item_id'::bigint AND name = :'item_name';
SQL
status="$(curl --silent --show-error --max-time 5 --output /dev/null --write-out '%{http_code}' \
  "http://127.0.0.1:${COURSE_HTTP_PORT:-8080}/api/items/$item_id")"
[[ "$status" == 404 ]]

bash scripts/smoke.sh

echo "PASS: regression succeeded for isolation, proxy, health, CRUD persistence, and immutable release"
