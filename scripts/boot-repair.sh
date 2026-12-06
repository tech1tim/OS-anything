#!/bin/sh
# OS-anything boot repair. Reinstalls GRUB to the master boot record
# (MBR) of the specified disk. Useful when Windows or another distro
# has clobbered the bootloader and OS-anything no longer boots.
#
# Usage: sudo sh scripts/boot-repair.sh /dev/sda
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

DEV=${1:-}
if [ -z "$DEV" ]; then
    echo "Usage: sudo sh scripts/boot-repair.sh /dev/sdX" >&2
    echo
echo "Detected disks:"
    lsblk -dpno NAME,SIZE,MODEL 2>/dev/null | sed 's/^/  /' || true
    exit 2
fi

case "$DEV" in
    /dev/sd?|/dev/nvme?n?) ;;
    *) echo "Unexpected device path: $DEV" >&2; exit 2 ;;
esac

if [ ! -b "$DEV" ]; then
    echo "Block device not found: $DEV" >&2
    exit 1
fi

if ! command -v grub-install >/dev/null 2>&1; then
    echo "grub-install is not available; install grub-pc." >&2
    exit 1
fi

echo "This will reinstall GRUB to the MBR of $DEV."
echo "Existing bootloader on that device will be overwritten."
printf "Type YES to continue: "
read -r answer
[ "$answer" = "YES" ] || { echo "Aborted."; exit 1; }

# Detect the boot partition (the one mounted at /boot, or / if no separate /boot).
boot_part=$(findmnt -nvo SOURCE /boot 2>/dev/null || findmnt -nvo SOURCE /)
root_part=$(findmnt -nvo SOURCE /)

# Mount /boot if not already mounted.
if ! findmnt /boot >/dev/null 2>&1 && [ "$boot_part" != "$root_part" ]; then
    mount "$boot_part" /boot || { echo "Failed to mount $boot_part on /boot" >&2; exit 1; }
fi

# Reinstall GRUB.
if [ -d /sys/firmware/efi ]; then
    echo "UEFI mode detected; installing grub-efi."
    grub-install --target=x86_64-efi --efi-directory=/boot/efi --recheck "$DEV"
else
    echo "BIOS mode detected; installing grub-pc to MBR."
    grub-install --target=i386-pc --boot-directory=/boot "$DEV"
fi

# Regenerate the config.
grub-mkconfig -o /boot/grub/grub.cfg

echo
echo "Boot repair complete. Reboot to test."
echo "If the machine still does not boot, you may need to:"
echo "  1. Update BIOS settings to boot from $DEV"
echo "  2. Or run the BIOS inventory tool: sudo sh /usr/share/os-anything/scripts/bios-inventory.sh"
