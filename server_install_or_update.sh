#!/usr/bin/env bash
set -euo pipefail
umask 022
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_ROOT=/www/wwwroot/hardware-erp
BACKUP_ROOT="${BACKUP_ROOT:-/www/backup/hardware-erp}"
export BACKUP_ROOT
DB_MODE="${DB_MODE:?Set DB_MODE to full, migrate or skip}"
[[ "$EUID" == 0 ]] || { echo 'Run as root.' >&2; exit 1; }
[[ "$(uname -s)" == Linux && "$(uname -m)" == x86_64 ]] || { echo 'Requires Linux x86_64.' >&2; exit 1; }
[[ "$SCRIPT_DIR" != "$APP_ROOT" ]] || { echo 'Extract the package outside the install directory.' >&2; exit 1; }
case "$DB_MODE" in full|skip) ;; migrate) : "${MIGRATION_FROM:?Set first unapplied migration}" ;; *) echo 'DB_MODE must be full, migrate or skip'; exit 1 ;; esac
if [[ "$DB_MODE" != full ]]; then
  [[ -f "$APP_ROOT/backend/config.yaml" ]] || { echo "Existing standard install required at $APP_ROOT. See README_DEPLOY.md." >&2; exit 1; }
  [[ "${NUMBERGEN_HISTORY_VERIFIED:-}" == 1 ]] || { echo "Stop legacy writers and verify numbering history before upgrading. See README_DEPLOY.md." >&2; exit 1; }
elif [[ -f "$APP_ROOT/backend/config.yaml" ]]; then
  echo "Use migrate or skip for an existing application." >&2; exit 1
fi
for cmd in systemctl curl sha256sum openssl getent useradd; do command -v "$cmd" >/dev/null; done
if [[ "$DB_MODE" != skip ]]; then command -v mysql >/dev/null; fi
if [[ "$DB_MODE" == migrate ]]; then command -v mysqldump >/dev/null; fi
# Verify immutable files; config.yaml is intentionally editable before installation.
(cd "$SCRIPT_DIR" && sha256sum -c SHA256SUMS >/dev/null)
config="$SCRIPT_DIR/backend/config.yaml"
if [[ -f "$APP_ROOT/backend/config.yaml" ]]; then config="$APP_ROOT/backend/config.yaml"; fi
if grep -q 'CHANGE_ME' "$config"; then
  echo "Configure MySQL, Redis and JWT in $config before installing." >&2
  exit 1
fi
stamp="$(date +%Y%m%d-%H%M%S)-$$"
if ! getent passwd hardware-erp >/dev/null; then
  nologin="$(command -v nologin || echo /bin/false)"
  useradd --system --user-group --home-dir "$APP_ROOT/backend" --shell "$nologin" hardware-erp
fi
getent group hardware-erp >/dev/null
mkdir -p "$BACKUP_ROOT" "$APP_ROOT" /www/wwwdata/hardware-erp/uploads /www/wwwdata/hardware-erp/license
backup="$BACKUP_ROOT/files-$stamp"
mkdir -m 700 "$backup"
for dir in frontend backend database nginx; do
  if [[ -d "$APP_ROOT/$dir" ]]; then cp -a "$APP_ROOT/$dir" "$backup/"; fi
done
if [[ -f /etc/systemd/system/hardware-erp-api.service ]]; then cp -a /etc/systemd/system/hardware-erp-api.service "$backup/"; fi
echo "File backup: $backup"
if systemctl is-active --quiet hardware-erp-api; then
  systemctl stop hardware-erp-api
fi
trap 'echo "Deployment failed. Service remains stopped; inspect backups at $backup and README_DEPLOY.md before recovery." >&2' ERR
case "$DB_MODE" in
  full) bash "$SCRIPT_DIR/database/import_full.sh" ;;
  migrate) bash "$SCRIPT_DIR/database/apply_migrations.sh" ;;
esac
# Reconcile durable numbering before the new service can accept writes.
(cd "$(dirname "$config")" && "$SCRIPT_DIR/backend/numbergen-cutover" -config "$config" -apply -writers-stopped -unrecorded-accounted)
for dir in database nginx; do
  mkdir -p "$APP_ROOT/$dir"
  cp -a "$SCRIPT_DIR/$dir/." "$APP_ROOT/$dir/"
done
mkdir -p "$APP_ROOT/frontend"
for item in "$SCRIPT_DIR/frontend/"*; do
  case "$(basename "$item")" in index.html|index.html.gz|index.html.br|release.json) continue ;; esac
  cp -a "$item" "$APP_ROOT/frontend/"
done
for item in index.html index.html.gz index.html.br release.json; do
  if [[ -f "$SCRIPT_DIR/frontend/$item" ]]; then
    cp "$SCRIPT_DIR/frontend/$item" "$APP_ROOT/frontend/$item.new"
    mv -f "$APP_ROOT/frontend/$item.new" "$APP_ROOT/frontend/$item"
  else
    rm -f "$APP_ROOT/frontend/$item"
  fi
done
mkdir -p "$APP_ROOT/backend/configs" "$APP_ROOT/backend/logs"
# Replace executable by rename, preserving deployment-owned config, keys and license.
cp "$SCRIPT_DIR/backend/hardware-erp" "$APP_ROOT/backend/hardware-erp.new"
chmod 755 "$APP_ROOT/backend/hardware-erp.new"
mv -f "$APP_ROOT/backend/hardware-erp.new" "$APP_ROOT/backend/hardware-erp"
for item in docs systemd start.sh config.example.yaml numbergen-cutover; do cp -a "$SCRIPT_DIR/backend/$item" "$APP_ROOT/backend/"; done
if [[ ! -f "$APP_ROOT/backend/config.yaml" ]]; then cp "$SCRIPT_DIR/backend/config.yaml" "$APP_ROOT/backend/config.yaml"; fi
if [[ ! -f "$APP_ROOT/backend/license_public.key" ]]; then cp "$SCRIPT_DIR/backend/license_public.key" "$APP_ROOT/backend/"; fi
if [[ ! -f "$APP_ROOT/backend/configs/watermark.key" ]]; then
  (umask 077; openssl rand -hex 32 > "$APP_ROOT/backend/configs/watermark.key")
fi
chmod 600 "$APP_ROOT/backend/config.yaml" "$APP_ROOT/backend/configs/watermark.key"
chmod 755 "$APP_ROOT/backend/start.sh" "$APP_ROOT/backend/numbergen-cutover"
chown -R hardware-erp:hardware-erp "$APP_ROOT/backend" /www/wwwdata/hardware-erp/uploads /www/wwwdata/hardware-erp/license
cp "$APP_ROOT/backend/systemd/hardware-erp-api.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable hardware-erp-api
systemctl restart hardware-erp-api
healthy=0
for attempt in {1..30}; do
  if curl --fail --silent --max-time 2 http://127.0.0.1:8080/readyz >/dev/null; then healthy=1; break; fi
  sleep 1
done
[[ "$healthy" == 1 ]] || { systemctl stop hardware-erp-api; echo 'Health check failed; inspect journalctl -u hardware-erp-api' >&2; exit 1; }
echo 'Backend healthy. Configure nginx/puff-erp.conf for your domain, run nginx -t, then reload Nginx.'
