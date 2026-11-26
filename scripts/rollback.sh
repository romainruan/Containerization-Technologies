#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh

state_dir="deploy/state"
test -f "$state_dir/previous-image" || { echo "ERROR: no recorded P" >&2; exit 1; }
previous="$(cat "$state_dir/previous-image")"
[[ "$previous" =~ ^ghcr\.io/[a-z0-9][a-z0-9._/-]*@sha256:[a-f0-9]{64}$ ]] ||
  { echo "ERROR: P is not an immutable GHCR digest" >&2; exit 1; }

printf 'rollback_to=%s\nstarted_at_utc=%s\n' "$previous" "$(date -u +%FT%TZ)" \
  >"$state_dir/pending-operation"

docker pull "$previous"
DELIVERY_API_IMAGE="$previous" docker compose -p docker-delivery \
  up --detach --no-build --force-recreate --wait --wait-timeout 120 delivery-api

revision="$(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$previous")"
[[ "$revision" =~ ^[a-f0-9]{40}$ ]] || { echo "ERROR: P lacks full OCI revision" >&2; exit 1; }
EXPECTED_GIT_SHA="$revision" DELIVERY_API_IMAGE="$previous" bash scripts/smoke.sh
EXPECTED_GIT_SHA="$revision" DELIVERY_API_IMAGE="$previous" bash scripts/regression.sh

printf '%s\n' "$previous" >"$state_dir/current-image"
rm -f "$state_dir/pending-operation"
echo "PASS: rollback activated $previous"
