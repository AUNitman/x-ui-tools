#!/bin/bash
set -u
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

mkdir -p "$BACKUP_DIR"
ts=$(date +%F_%H%M%S)

if [[ -f "$XUI_DB" ]]; then
  cp "$XUI_DB" "$BACKUP_DIR/x-ui_${ts}.db" && echo "[Backup] БД: $BACKUP_DIR/x-ui_${ts}.db"
fi
if [[ -f "$XRAY_CONFIG" ]]; then
  cp "$XRAY_CONFIG" "$BACKUP_DIR/xray_${ts}.json" && echo "[Backup] Конфиг: $BACKUP_DIR/xray_${ts}.json"
fi

# Чистим старше 14 дней
find "$BACKUP_DIR" -name 'x-ui_*.db' -mtime +14 -delete 2>/dev/null || true
find "$BACKUP_DIR" -name 'xray_*.json' -mtime +14 -delete 2>/dev/null || true