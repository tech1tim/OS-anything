#!/bin/sh
# Set up a persistence partition on a USB stick that already has the
# OS-anything live ISO written to it. Creates a casper-rw partition in
# the remaining free space so changes survive reboots.
#
# Usage: sudo sh scripts/live-usb-persistence-setup.sh /dev/sdX
# where /dev/sdX is the USB device (NOT a partition like /dev/sdX1).
set -eu

usage() {
    cat <<USAGE
Usage: sudo sh scripts/live-usb-persistence-setup.sh /dev/sdX

This script will:
  1. Shrink the existing partition table on /dev/sdX
  2. Create a new 'casper-rw' partition in the remaining space
  3. Format it as ext4 labelled 'casper-rw'

WARNING: back up any data on the USB stick first.
USAGE
}

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if [ "$#" -ne 1 ]; then
    usage >&2
    exit 2
fi

DEV=$1
case "$DEV" in
    /dev/sd?|/dev/mmcblk?|/dev/nvme?n?) ;;
    *) echo "Unexpected device path: $DEV" >&2; usage >&2; exit 2 ;;
esac

if [ ! -b "$DEV" ]; then
    echo "Block device not found: $DEV" >&2
    exit 1
fi

if ! command -v parted >/dev/null 2>&1; then
    echo "parted is required. Install it with: apt install parted" >&2
    exit 1
fi
if ! command -v mkfs.ext4 >/dev/null 2>&1; then
    echo "mkfs.ext4 is required. Install it with: apt install e2fsprogs" >&2
    exit 1
fi

echo "This will repartition $DEV. All existing data will be lost."
printf "Type YES to continue: "
read -r answer
[ "$answer" = "YES" ] || { echo "Aborted."; exit 1; }

# Create a new partition in the remaining free space.
parted -s "$DEV" mkpart primary ext4 2GiB 100%
partprobe "$DEV" 2>/dev/null || true

# Pick the partition we just created. /dev/sdX -> /dev/sdX2 (or 3, etc).
PART=${DEV}
if [ -b "${DEV}2" ]; then
    PART="${DEV}2"
elif [ -b "${DEV}3" ]; then
    PART="${DEV}3"
elif [ -b "${DEV}p2" ]; then
    PART="${DEV}p2"
else
    echo "Could not determine the new partition device path on $DEV." >&2
    exit 1
fi

mkfs.ext4 -L casper-rw -F "$PART"

echo
echo "Persistence partition ready on $PART (labelled casper-rw)."
echo "Boot the USB with the persistence boot menu entry to use it."
echo "Note: the boot menu entry is configured automatically in the ISO bootloader."
