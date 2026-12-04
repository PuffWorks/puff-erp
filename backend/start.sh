#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="${APP_DIR:-$SCRIPT_DIR}"
UPLOAD_ROOT="${UPLOAD_ROOT:-/www/wwwdata/hardware-erp/uploads}"
LICENSE_ROOT="${LICENSE_ROOT:-/www/wwwdata/hardware-erp/license}"

cd "$APP_DIR"
mkdir -p "$APP_DIR/logs" "$UPLOAD_ROOT" "$LICENSE_ROOT"
chmod +x ./hardware-erp

echo "Starting PUFF·AIM·ERP backend service..."
exec ./hardware-erp -config ./config.yaml
