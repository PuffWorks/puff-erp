#!/usr/bin/env bash
DB_NAME="${DB_NAME:-hardware_erp_mvp}"
DB_USER="${DB_USER:-root}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
[[ "$DB_NAME" =~ ^[a-zA-Z0-9_]+$ ]] || { echo 'Invalid DB_NAME' >&2; exit 1; }
command -v mysql >/dev/null
if [[ ! -v DB_PASSWORD ]]; then
  read -rsp 'Database password: ' DB_PASSWORD
  echo
fi
export MYSQL_PWD="$DB_PASSWORD"
MYSQL_ARGS=(--default-character-set=utf8mb4 -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER")
