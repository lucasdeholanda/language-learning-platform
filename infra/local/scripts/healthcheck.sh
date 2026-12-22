#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$LOCAL_DIR"
[[ -f .env ]] || { echo "MISSING_ENV" >&2; exit 2; }
set -a; . ./.env; set +a
port="${LOCAL_HTTP_PORT:-8080}"
docker compose --env-file .env -f compose.yaml ps
curl --resolve "api.localhost:$port:127.0.0.1" --fail --silent --show-error "http://api.localhost:$port/health"
printf '\n'
curl --resolve "sync.localhost:$port:127.0.0.1" --fail --silent --show-error "http://sync.localhost:$port/probes/liveness"
printf '\nLOCAL_HEALTHCHECK_PASS\n'
