#!/usr/bin/env bash

set -euo pipefail
umask 077

source "$HOME/.local/bin/gentle-runtime"

version="${1:?Version required}"

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "ERROR: Invalid version."
    exit 1
fi

destination="$HOME/apps/gentle-shell-$version"

if [ -e "$destination" ] || [ -L "$destination" ]; then
    echo "ERROR: Destination already exists."
    exit 1
fi

if pgrep -f '[/]gentle-shell-server|[/]gentle-shell-gpui|node .*[/]gentle-shell' >/dev/null; then
    echo "ERROR: Close all Gentle Shell sessions first."
    exit 1
else
    result=$?
    if [ "$result" -ne 1 ]; then
        echo "ERROR: Unable to verify process state."
        exit 1
    fi
fi

mkdir -m 700 "$destination"

cd "$destination"

# Keep existing runtime unchanged.
# Install the new package in its own directory.

echo "=== INSTALLING GENTLE SHELL $version ==="

"$NODE_DIR/bin/node" \
    "$NODE_DIR/lib/node_modules/npm/bin/npm-cli.js" \
    install --save-exact --engine-strict \
    "gentle-pi@$version"

package="$destination/node_modules/gentle-pi"

actual=$("$NODE_DIR/bin/node" -p \
    "require(process.argv[1]).version" \
    "$package/package.json")

if [ "$actual" != "$version" ]; then
    echo "ERROR: Installed version mismatch."
    exit 1
fi

test -x "$destination/node_modules/.bin/gentle-shell"

echo
echo "=== INSTALLED PACKAGE ==="
echo "Gentle Shell: $actual"

echo
echo "=== BUNDLED GENTLE AI ==="

find "$package/.gentle-ai" \
    -type f -name gentle-ai -print

echo
echo "[OK] Candidate installation completed."
echo "Destination: $destination"
echo "Previous installation retained."
echo "Runtime configuration not switched."
