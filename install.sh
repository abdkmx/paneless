#!/bin/bash
# Installs Paneless into /Applications.
# Usage: curl -fsSL https://abdkmx.github.io/paneless/install.sh | bash
#
# What it does: downloads Paneless.dmg from the Paneless website, copies Paneless.app
# into /Applications, and unmounts the disk image. Files downloaded with curl aren't
# flagged by macOS, so Paneless opens without the "unverified developer" warning.
# At the end it adds one to Paneless's install total. Nothing about you or your Mac is stored.
set -euo pipefail

URL="https://abdkmx.github.io/paneless/downloads/Paneless.dmg"

if [[ "$(uname -m)" != "arm64" ]]; then
  echo "Paneless needs a Mac with Apple Silicon (M1 or later)." >&2
  exit 1
fi

TMP="$(mktemp -d)"
trap 'hdiutil detach "$TMP/mnt" -quiet 2>/dev/null || true; rm -rf "$TMP"' EXIT

echo "Downloading Paneless…"
curl -fL --progress-bar "$URL" -o "$TMP/Paneless.dmg"

echo "Installing into /Applications…"
mkdir -p "$TMP/mnt"
hdiutil attach "$TMP/Paneless.dmg" -nobrowse -noautoopen -mountpoint "$TMP/mnt" -quiet
if [[ -d /Applications/Paneless.app ]]; then
  pkill -x Paneless 2>/dev/null || true
  rm -rf /Applications/Paneless.app
fi
cp -R "$TMP/mnt/Paneless.app" /Applications/

echo "Done. Opening Paneless…"
open /Applications/Paneless.app

curl -fsS -m 5 -X POST https://paneless-downloads.paneless-server.workers.dev/script >/dev/null 2>&1 || true
