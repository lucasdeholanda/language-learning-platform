#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$LOCAL_DIR"
[[ -f .env ]] || { echo "MISSING_ENV" >&2; exit 2; }
set -a; . ./.env; set +a
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p -- "$LOCAL_DIR/backups"
chmod 700 "$LOCAL_DIR/backups"
backup_dir="$LOCAL_DIR/backups/$timestamp"
mkdir -m 700 -- "$backup_dir"
trap 'if [[ -d "$backup_dir" && ! -f "$backup_dir/COMPLETE" ]]; then echo "INCOMPLETE_BACKUP_RETAINED: $backup_dir" >&2; fi' EXIT
compose=(docker compose --env-file .env -f compose.yaml)
"${compose[@]}" exec -T -e PGPASSWORD="$APP_DB_PASSWORD" postgres pg_dump --username "$APP_DB_USER" --format=custom --no-owner --dbname "$APP_DB_NAME" > "$backup_dir/llp_app.dump"
"${compose[@]}" exec -T -e PGPASSWORD="$PS_STORAGE_PASSWORD" postgres pg_dump --username "$PS_STORAGE_USER" --format=custom --no-owner --dbname "$PS_STORAGE_DB" > "$backup_dir/llp_powersync.dump"
printf 'created_utc=%s\napp_database=%s\npowersync_database=%s\n' "$timestamp" "$APP_DB_NAME" "$PS_STORAGE_DB" > "$backup_dir/manifest.txt"
chmod 600 "$backup_dir/"*
touch "$backup_dir/COMPLETE"
chmod 600 "$backup_dir/COMPLETE"
echo "BACKUP_COMPLETE: $backup_dir"
