#!/bin/sh
# offline-update-bundle.sh — runs on a modern machine (any architecture)
# to download Debian Bookworm i386 packages for an OS-anything machine
# that has no working internet connection. Produces a USB-stick-friendly
# .tar.gz bundle.
#
# Usage:
#   sudo sh scripts/offline-update-bundle.sh /path/to/usb-stick
#
# Requires: apt, dpkg-dev, wget.
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

DEST=${1:-}
if [ -z "$DEST" ] || [ ! -d "$DEST" ]; then
    echo "Usage: sudo sh scripts/offline-update-bundle.sh /path/to/usb-stick" >&2
    exit 2
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Add the i386 architecture to the local apt configuration.
dpkg --add-architecture i386 2>/dev/null || true
apt-get update >/dev/null 2>&1 || true

# Download all packages that the target OS-anything image would need.
# This is a minimal package set; the bundle file on the USB stick can be
# edited to add more packages.
PACKAGES="
linux-image-686-pae
firmware-linux
firmware-linux-nonfree
firmware-iwlwifi
firmware-ralink
firmware-realtek
firefox-esr
openbox
tint2
pcmanfm
lxterminal
mousepad
lightdm
network-manager
wpasupplicant
sudo
apt-utils
ca-certificates
"

echo "Downloading i386 packages for offline update ..."
mkdir -p "$WORK/packages"
cd "$WORK/packages"
apt-get download -o APT::Architecture=i386 -o APT::Architectures::=i386 $PACKAGES 2>/dev/null || true

# Also pull all dependency .debs (this is the slow part).
apt-get install --reinstall --download-only -o APT::Architecture=i386 -o APT::Architectures::=i386 -y $PACKAGES >/dev/null 2>&1 || true
cp /var/cache/apt/archives/*.deb "$WORK/packages/" 2>/dev/null || true

echo "Building bundle ..."
TS=$(date +%Y%m%d)
TARBALL="$DEST/os-anything-offline-update-$TS.tar.gz"
tar -czf "$TARBALL" -C "$WORK" packages

echo
echo "Bundle written to: $TARBALL"
echo "Plug the USB stick into the OS-anything machine and run:"
echo "  sudo sh /usr/share/os-anything/scripts/offline-update-apply.sh /media/usb0/os-anything-offline-update-$TS.tar.gz"
