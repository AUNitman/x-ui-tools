#!/bin/bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$SCRIPT_DIR"

echo "[Setup] Выставляю права на исполнение..."
chmod +x *.sh 2>/dev/null || true

echo "[Setup] Проверяю зависимости..."
for cmd in curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[WARN] Не найден '$cmd'. Установите: apt-get install -y $cmd" >&2
  fi
done

if ! command -v sqlite3 >/dev/null 2>&1; then
  echo "[WARN] Не найден 'sqlite3' (желательно для чтения порта/пути панели). Установите: apt-get install -y sqlite3" >&2
fi

# Конфиг: ищем в ~/.config/xui/env или рядом со скриптами
if [[ ! -f "$HOME/.config/xui/env" && ! -f "$SCRIPT_DIR/env" ]]; then
  cp "$SCRIPT_DIR/env.example" "$SCRIPT_DIR/env"
  chmod 600 "$SCRIPT_DIR/env"
  echo "[Setup] Создан $SCRIPT_DIR/env — отредактируйте DUCKDNS_DOMAIN и DUCKDNS_TOKEN."
else
  echo "[Setup] Конфиг уже существует."
fi

echo "[Setup] Готово. Запуск: ./panel-url.sh или ./duckdns-update.sh"
