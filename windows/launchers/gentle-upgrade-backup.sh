#!/usr/bin/env bash

set -euo pipefail
umask 077

source "$HOME/.local/bin/gentle-runtime"

if pgrep -f '[/]gentle-shell-server|[/]gentle-shell-gpui|node .*[/]gentle-shell' >/dev/null; then
    echo "ERROR: Close Gentle Shell and Desktop first."
    exit 1
fi

stamp="$(date +%Y%m%d-%H%M%S)"
backup="$HOME/.local/share/gentle-backups/upgrade-$stamp"

mkdir -p "$HOME/.local/share/gentle-backups"
mkdir -m 700 "$backup"

echo "=== BACKING UP GENTLE CONFIGURATION ==="

tar -C "$HOME" -czf "$backup/gentle-shell.tar.gz" .gentle-shell

chmod 600 "$backup/gentle-shell.tar.gz"

(
    cd "$backup"
    sha256sum gentle-shell.tar.gz > SHA256SUMS
    sha256sum -c SHA256SUMS
)

tar -tzf "$backup/gentle-shell.tar.gz" >/dev/null

echo
echo "=== BACKUP SIZE ==="

du -sh "$backup"

echo
echo "=== CURRENT BUNDLED GENTLE AI ==="

find "$SHELL_DIR/node_modules/gentle-pi" \
    -type f -name gentle-ai -print

echo
echo "[OK] Private configuration backup verified."
echo "Backup: $backup"
echo "Engram database was not copied or modified."
