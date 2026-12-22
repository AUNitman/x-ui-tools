#!/bin/bash
set -u
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
require_config

IP=$(get_ip) || { echo "Не удалось определить IP" >&2; exit 1; }

# Обновляем DuckDNS
RESP=$(curl -s "https://www.duckdns.org/update?domains=${DUCKDNS_DOMAIN}&token=${DUCKDNS_TOKEN}&ip=${IP}")
[[ "$RESP" == "OK" ]] || echo "[DuckDNS] Ошибка: ${RESP}" >&2

LAST_IP=$(cat "$STATE_FILE" 2>/dev/null || true)
if [[ "$IP" != "$LAST_IP" ]]; then
  echo "$IP" > "$STATE_FILE"
  echo "[IP изменился] ${LAST_IP:-?} -> ${IP}"
  echo "URL панели: $(panel_url "${DUCKDNS_DOMAIN}.duckdns.org")"
fi