#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ./mysql_env.sh
count="$(mysql "${MYSQL_ARGS[@]}" -Nse "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME'")"
[[ "$count" == 0 ]] || { echo 'Full import requires an empty database; use migrations for upgrades.' >&2; exit 1; }
mysql "${MYSQL_ARGS[@]}" -e "CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql "${MYSQL_ARGS[@]}" "$DB_NAME" < PUFF_AIM_ERPV1.6.1_full.sql
mysql "${MYSQL_ARGS[@]}" "$DB_NAME" < verify_admin.sql
