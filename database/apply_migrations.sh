#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ./mysql_env.sh
: "${MIGRATION_FROM:?Set MIGRATION_FROM to the first unapplied migration (e.g. 105)}"
MIGRATION_TO="${MIGRATION_TO:-111}"
[[ "$MIGRATION_FROM" =~ ^[0-9]{3}$ && "$MIGRATION_TO" =~ ^[0-9]{3}$ ]] || exit 1
[[ "$MIGRATION_FROM" > 001 && ! "$MIGRATION_FROM" > "$MIGRATION_TO" && ! "$MIGRATION_TO" > 111 ]] || { echo 'Invalid upgrade range' >&2; exit 1; }
selected=()
for f in migrations/*.sql; do
  prefix="$(basename "$f")"; prefix="${prefix%%_*}"
  if [[ ! "$prefix" < "$MIGRATION_FROM" && ! "$prefix" > "$MIGRATION_TO" ]]; then selected+=("$f"); fi
done
[[ ${#selected[@]} -gt 0 ]] || exit 1
BACKUP_ROOT="${BACKUP_ROOT:-/www/backup/hardware-erp}"
mkdir -p "$BACKUP_ROOT"
umask 077
backup="$BACKUP_ROOT/${DB_NAME}-before-${MIGRATION_FROM}-${MIGRATION_TO}-$(date +%Y%m%d-%H%M%S)-$$.sql"
mysqldump "${MYSQL_ARGS[@]}" --single-transaction --routines --triggers --no-tablespaces --set-gtid-purged=OFF "$DB_NAME" > "$backup"
echo "Database backup: $backup"
for f in "${selected[@]}"; do
  echo "Applying $f"
  mysql "${MYSQL_ARGS[@]}" "$DB_NAME" < "$f"
done
