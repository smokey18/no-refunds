#!/bin/sh
set -eu

app="/Applications/No Refunds.app"
url="https://github.com/smokey18/no-refunds/releases/latest/download/No-Refunds.zip"

if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ] || [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 14 ]; then
    echo "No Refunds needs a Mac with Apple silicon and macOS 14 or later." >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading No Refunds"
curl -fsSL -o "$tmp/app.zip" "$url"
ditto -x -k "$tmp/app.zip" "$tmp/new"
codesign --verify "$tmp/new/No Refunds.app"

if pgrep -xq NoRefunds; then
    osascript -e 'quit app "No Refunds"'
    sleep 1
fi
if [ -e "$app" ]; then mv "$app" "$tmp/old.app"; fi
if ! mv "$tmp/new/No Refunds.app" "$app"; then
    if [ -e "$tmp/old.app" ]; then mv "$tmp/old.app" "$app"; fi
    exit 1
fi

open "$app"
echo "Installed. Look for the tired receipt in your menu bar."
