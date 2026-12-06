#!/bin/sh
# Safe upgrade wrapper. Before running `apt upgrade`, this script:
#   1. Snapshots the root filesystem if it is btrfs.
#   2. Runs `apt update` then `apt upgrade`.
#   3. Writes a 'pending-smoke-test' marker.
#   4. On next boot, the os-anything-smoke-test.service runs a 10-second
#      systemd-is-ok check. If it fails, the boot menu can boot the
#      pre-upgrade snapshot instead.
#
# Usage: sudo sh scripts/safe-upgrade.sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

MARKER_DIR="/var/lib/os-anything"
mkdir -p "$MARKER_DIR"

# Step 1: snapshot if btrfs is available.
if command -v btrfs >/dev/null 2>&1 && findmnt -no FSTYPE / 2>/dev/null | grep -q btrfs; then
    echo "== Creating pre-upgrade snapshot =="
    sh /usr/share/os-anything/scripts/snapshot-helper.sh create pre-upgrade || \
        echo "WARNING: snapshot failed; continuing without one."
else
    echo "== btrfs not in use; skipping snapshot =="
fi

# Step 2: run the upgrade.
echo "== Refreshing package lists =="
apt-get update

echo "== Upgrading packages =="
DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::="--force-confold" upgrade

echo "== Cleaning up =="
apt-get -y autoremove --purge

# Step 3: write smoke-test marker.
cat > "$MARKER_DIR/pending-smoke-test" <<EOF
upgraded_at=$(date -u +%s)
upgraded_from_kernel=$(uname -r)
EOF

echo
echo "Upgrade complete. A smoke test will run on next boot."
echo "If the smoke test fails, boot the 'Last known good' GRUB entry."
