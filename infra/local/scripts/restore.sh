#!/usr/bin/env bash
set -Eeuo pipefail
if [[ $# -ne 2 || "$1" != "--replace-existing" ]]; then echo "Usage: $0 --replace-existing <backup-directory>" >&2; exit 2; fi
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$LOCAL_DIR"
backup_dir="$2"
[[ "$backup_dir" = /* ]] || backup_dir="$LOCAL_DIR/$backup_dir"
[[ -f "$backup_dir/COMPLETE" ]] || { echo "REFUSED: backup not marked COMPLETE" >&2; exit 3; }
[[ -s "$backup_dir/llp_app.dump" && -s "$backup_dir/llp_powersync.dump" ]] || { echo "REFUSED: dump missing/empty" >&2; exit 4; }
[[ -f .env ]] || { echo "MISSING_ENV" >&2; exit 5; }
set -a; . ./.env; set +a
echo "This overwrites objects in $APP_DB_NAME and $PS_STORAGE_DB."
read -r -p 'Type RESTORE to continue: ' confirmation
[[ "$confirmation" == "RESTORE" ]] || { echo "CANCELLED"; exit 6; }
compose=(docker compose --env-file .env -f compose.yaml)
"\${compose[@]}" stop powersync api
"\${compose[@]}" exec -T postgres pg_restore --clean --if-exists --no-owner --exit-on-error --role "$APP_DB_USER" --dbname "$APP_DB_NAME" - < "$backup_dir/llp_app.dump"
"\${compose[@]}" exec -T postgres pg_restore --clean --if-exists --no-owner --exit-on-error --role "$PS_STORAGE_USER" --dbname "$PS_STORAGE_DB" - < "$backup_dir/llp_powersync.dump"
"\${compose[@]}" start api powersync
echo "RESTORE_COMPLETE: $backup_dir"
