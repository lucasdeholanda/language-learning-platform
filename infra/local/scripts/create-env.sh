#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$LOCAL_DIR"
if [[ -e .env ]]; then echo "REFUSED: .env already exists; preserve it." >&2; exit 2; fi
for command in od tr; do command -v "$command" >/dev/null 2>&1 || { echo "MISSING_COMMAND: $command" >&2; exit 3; }; done
random_hex() { od -An -N32 -tx1 /dev/urandom | tr -d ' \n'; }
umask 077
tmp_file="$(mktemp .env.tmp.XXXXXX)"
trap 'rm -f "$tmp_file"' EXIT
{
  printf 'POSTGRES_USER=llp_bootstrap\n'
  printf 'POSTGRES_PASSWORD=%s\n' "$(random_hex)"
  printf 'APP_DB_NAME=llp_app\n'
  printf 'APP_DB_USER=llp_app\n'
  printf 'APP_DB_PASSWORD=%s\n' "$(random_hex)"
  printf 'PS_STORAGE_DB=llp_powersync\n'
  printf 'PS_STORAGE_USER=powersync_storage\n'
  printf 'PS_STORAGE_PASSWORD=%s\n' "$(random_hex)"
  printf 'PS_SOURCE_USER=powersync_source\n'
  printf 'PS_SOURCE_PASSWORD=%s\n' "$(random_hex)"
  printf 'LOCAL_HTTP_PORT=8080\n'
} > "$tmp_file"
chmod 600 "$tmp_file"
mv -- "$tmp_file" .env
trap - EXIT
echo "LOCAL_ENV_CREATED: infra/local/.env (secret values not displayed)"
