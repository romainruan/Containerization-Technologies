#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."
. scripts/course-env.sh

state_dir="deploy/state"

valid_digest() {
  [[ "$1" =~ ^ghcr\.io/[a-z0-9][a-z0-9._/-]*@sha256:[a-f0-9]{64}$ ]]
}

write_state() {
  local destination="$1" value="$2" temporary
  temporary="$(mktemp "$state_dir/.state.XXXXXX")"
  printf '%s\n' "$value" >"$temporary"
  mv -f "$temporary" "$destination"
}

recover() {
  local previous="${1:-}"
  if [[ -n "$previous" ]] && valid_digest "$previous"; then
    docker pull "$previous" >/dev/null
    DELIVERY_API_IMAGE="$previous" docker compose -p docker-delivery \
      up --detach --no-build --force-recreate --wait --wait-timeout 120 delivery-api >/dev/null
    active="$(docker inspect --format '{{.Config.Image}}' "$(docker compose -p docker-delivery ps -q delivery-api)")"
    if [[ "$active" != "$previous" ]]; then
      echo "ERROR: recovery did not activate P; pending marker retained" >&2
      return 1
    fi
    rm -f "$state_dir/pending-operation"
    return 0
  fi
  echo "ERROR: recovery target unavailable; pending marker retained" >&2
  return 1
}

if [[ "${1:-}" == "--initialize" ]]; then
  shift
  [[ "$#" -eq 1 ]] || { echo "ERROR: --initialize accepts exactly one immutable digest" >&2; exit 2; }
  previous="$1"
  valid_digest "$previous" || { echo "ERROR: initialize requires ghcr.io/*@sha256:<64 hex>" >&2; exit 2; }
  mkdir -p "$state_dir"
  test ! -e "$state_dir/current-image" || { echo "ERROR: release state already initialized" >&2; exit 1; }

  printf 'operation=initialize\nimage=%s\nstarted_at_utc=%s\n' \
    "$previous" "$(date -u +%FT%TZ)" >"$state_dir/pending-operation"
  docker pull "$previous"
  DELIVERY_API_IMAGE="$previous" docker compose -p docker-delivery \
    up --detach --no-build --force-recreate --wait --wait-timeout 120 delivery-api

  revision="$(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$previous")"
  [[ "$revision" =~ ^[a-f0-9]{40}$ ]] || { echo "ERROR: P lacks a full OCI revision" >&2; exit 1; }
  EXPECTED_GIT_SHA="$revision" DELIVERY_API_IMAGE="$previous" bash scripts/smoke.sh

  write_state "$state_dir/previous-image" "$previous"
  write_state "$state_dir/current-image" "$previous"
  rm -f "$state_dir/pending-operation"
  echo "PASS: initialized known-good release $previous"
  exit 0
fi

[[ "$#" -eq 1 ]] || { echo "ERROR: deploy accepts exactly one immutable digest" >&2; exit 2; }
candidate="$1"
valid_digest "$candidate" || { echo "ERROR: mutable tags and non-GHCR coordinates are rejected" >&2; exit 2; }

mkdir -p "$state_dir"
test -f "$state_dir/current-image" || { echo "ERROR: release state is not initialized" >&2; exit 1; }
previous="$(cat "$state_dir/current-image")"
valid_digest "$previous" || { echo "ERROR: recorded P is not immutable" >&2; exit 1; }

printf 'candidate=%s\nprevious=%s\nstarted_at_utc=%s\n' \
  "$candidate" "$previous" "$(date -u +%FT%TZ)" >"$state_dir/pending-operation"

if ! docker pull "$candidate"; then
  echo "ERROR: candidate pull failed" >&2
  recover "$previous"
  exit 1
fi

revision="$(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$candidate" 2>/dev/null || true)"
[[ "$revision" =~ ^[a-f0-9]{40}$ ]] || {
  echo "ERROR: candidate lacks a full OCI revision" >&2
  recover "$previous"
  exit 1
}

if ! DELIVERY_API_IMAGE="$candidate" docker compose -p docker-delivery \
  up --detach --no-build --force-recreate --wait --wait-timeout 120 delivery-api; then
  recover "$previous"
  exit 1
fi

running="$(docker inspect --format '{{.Config.Image}}' "$(docker compose -p docker-delivery ps -q delivery-api)")"
if [[ "$running" != "$candidate" ]] ||
   ! EXPECTED_GIT_SHA="$revision" DELIVERY_API_IMAGE="$candidate" bash scripts/smoke.sh ||
   ! DELIVERY_API_IMAGE="$candidate" EXPECTED_GIT_SHA="$revision" bash scripts/regression.sh; then
  echo "ERROR: candidate verification failed; recovering P" >&2
  recover "$previous"
  exit 1
fi

write_state "$state_dir/previous-image" "$previous"
write_state "$state_dir/current-image" "$candidate"
rm -f "$state_dir/pending-operation"
echo "PASS: deployed immutable candidate $candidate"
