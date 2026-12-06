#!/bin/sh
# offline-update-apply.sh — runs on the OS-anything machine. Extracts a
# bundle produced by offline-update-bundle.sh and installs all .deb
# files from it without contacting the network.
#
# Usage: sudo sh scripts/offline-update-apply.sh /path/to/bundle.tar.gz
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

BUNDLE=${1:-}
if [ -z "$BUNDLE" ] || [ ! -f "$BUNDLE" ]; then
    echo "Usage: sudo sh scripts/offline-update-apply.sh /path/to/bundle.tar.gz" >&2
    exit 2
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

echo "Extracting bundle ..."
tar -xzf "$BUNDLE" -C "$WORK"

if [ ! -d "$WORK/packages" ]; then
    echo "Bundle is malformed: no packages/ directory found." >&2
    exit 1
fi

count=$(ls -1 "$WORK/packages"/*.deb 2>/dev/null | wc -l)
if [ "$count" -eq 0 ]; then
    echo "Bundle contains no .deb files; nothing to install." >&2
    exit 1
fi

echo "Installing $count packages ..."
dpkg -i "$WORK/packages"/*.deb || true

echo "Resolving any remaining dependencies ..."
apt-get -f install -y --no-download \
    -o Dir::Cache::archives="$WORK/packages" \
    >/dev/null 2>&1 || echo "Some dependencies could not be satisfied."

echo
echo "Offline update complete."
echo "Run `os-anything-info` to verify the new kernel version after reboot."
