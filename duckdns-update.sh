#!/bin/bash
set -u
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"
require_config

IP=$(get_ip) || { echo "Не удалось определить IP" >&2; exit 1; }

RESP=$(curl -s "https://www.duckdns.org/update?domains=${DUCKDNS_DOMAIN}&token=${DUCKDNS_TOKEN}&ip=${IP}")
if [[ "$RESP" == "OK" ]]; then
  echo "[DuckDNS] OK: ${DUCKDNS_DOMAIN}.duckdns.org -> ${IP}"
else
  echo "[DuckDNS] Ошибка: ${RESP}" >&2
  exit 1
fi