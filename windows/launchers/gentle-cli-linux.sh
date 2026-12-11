#!/usr/bin/env bash

set -euo pipefail

source "$HOME/.local/bin/gentle-runtime"

CLI="$SHELL_DIR/node_modules/.bin/gentle-shell"

if [ ! -x "$CLI" ]; then
    echo "ERROR: Linux Gentle Shell not found."
    exit 1
fi

exec "$CLI" "$@"
