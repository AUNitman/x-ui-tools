#!/bin/bash
# lib.sh — общие функции для скриптов xui-tools

CONFIG_FILE="${XUI_CONFIG:-}"
if [[ -z "$CONFIG_FILE" ]]; then
  if [[ -f "$HOME/.config/xui/env" ]]; then
    CONFIG_FILE="$HOME/.config/xui/env"
  elif [[ -f "$(dirname "${BASH_SOURCE[0]}")/env" ]]; then
    CONFIG_FILE="$(dirname "${BASH_SOURCE[0]}")/env"
  fi
fi

if [[ -n "$CONFIG_FILE" && -f "$CONFIG_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
else
  echo "Конфиг не найден. Создайте ~/.config/xui/env или env рядом со скриптами." >&2
  exit 1
fi

PANEL_SCHEME="${PANEL_SCHEME:-http}"
XUI_DB="${XUI_DB:-/etc/x-ui/x-ui.db}"
XRAY_CONFIG="${XRAY_CONFIG:-/usr/local/x-ui/bin/config.json}"
STATE_FILE="${STATE_FILE:-$HOME/.xui-last-ip}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/xui-backups}"
IP_SERVICES_STR="${IP_SERVICES:-https://api4.ipify.org https://ifconfig.me/ip https://4.ident.me}"
read -r -a IP_SERVICES <<< "$IP_SERVICES_STR"

get_ip() {
  local ip="" url
  for url in "${IP_SERVICES[@]}"; do
    ip=$(curl -s --max-time 5 "$url" 2>/dev/null | tr -d '[:space:]')
    if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
      echo "$ip"
      return 0
    fi
  done
  return 1
}

_panel_settings_cli() {
  x-ui settings 2>/dev/null || true
}

get_panel_port() {
  local port=""
  if command -v sqlite3 >/dev/null 2>&1 && [[ -f "$XUI_DB" ]]; then
    port=$(sqlite3 "$XUI_DB" "SELECT value FROM settings WHERE key='webPort';" 2>/dev/null)
  fi
  if [[ -z "$port" ]]; then
    port=$( _panel_settings_cli | grep -iEo 'port:[[:space:]]*[0-9]+' | awk -F: '{print $2}' | tr -d '[:space:]' | head -n1 )
  fi
  echo "${port:-2053}"
}

get_panel_webpath() {
  local path=""
  if command -v sqlite3 >/dev/null 2>&1 && [[ -f "$XUI_DB" ]]; then
    path=$(sqlite3 "$XUI_DB" "SELECT value FROM settings WHERE key='webBasePath';" 2>/dev/null)
  fi
  if [[ -z "$path" ]]; then
    path=$( _panel_settings_cli | grep -iEo 'webBasePath:[[:space:]]*[^[:space:]]+' | awk '{print $2}' | head -n1 )
  fi
  path="${path:-/}"
  path=$(echo "$path" | sed 's#^/*##; s#/*$##')
  if [[ -n "$path" ]]; then
    echo "/${path}/"
  else
    echo "/"
  fi
}

panel_url() {
  local host="$1"
  local port webpath
  port=$(get_panel_port)
  webpath=$(get_panel_webpath)
  echo "${PANEL_SCHEME}://${host}:${port}${webpath}"
}

require_config() {
  : "${DUCKDNS_DOMAIN:?DUCKDNS_DOMAIN не задан (см. env.example)}"
  : "${DUCKDNS_TOKEN:?DUCKDNS_TOKEN не задан (см. env.example)}"
}