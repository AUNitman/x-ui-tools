#!/bin/bash
set -u
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

MODE="domain"
JSON=0
for arg in "$@"; do
  case "$arg" in
    --ip) MODE="ip" ;;
    --domain) MODE="domain" ;;
    --json) JSON=1 ;;
    -h|--help)
      cat <<'USAGE'
Usage: panel-url.sh [--ip|--domain] [--json]

  --domain   использовать DuckDNS-домен (по умолчанию; если DUCKDNS_DOMAIN не задан — упадёт на IP)
  --ip       использовать текущий внешний IP
  --json     вывести JSON: {"url": "...", "host": "...", "scheme": "...", "port": ..., "path": "..."}
USAGE
      exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

if [[ "$MODE" == "ip" ]]; then
  HOST=$(get_ip) || { echo "Не удалось определить IP" >&2; exit 1; }
else
  if [[ -n "${DUCKDNS_DOMAIN:-}" ]]; then
    HOST="${DUCKDNS_DOMAIN}.duckdns.org"
  else
    HOST=$(get_ip) || { echo "Не удалось определить IP" >&2; exit 1; }
  fi
fi

if [[ "$JSON" == "1" ]]; then
  PORT=$(get_panel_port)
  WEBPATH=$(get_panel_webpath)
  printf '{"url":"%s","host":"%s","scheme":"%s","port":%s,"path":"%s"}\n' \
    "${PANEL_SCHEME}://${HOST}:${PORT}${WEBPATH}" "$HOST" "$PANEL_SCHEME" "$PORT" "$WEBPATH"
else
  panel_url "$HOST"
fi