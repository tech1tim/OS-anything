#!/bin/sh
# OS-anything BIOS inventory. Wraps dmidecode to report BIOS vendor,
# version, date, BIOS-vs-UEFI mode, Secure Boot status, and whether
# the machine will boot from USB. Output is appended to the system
# report on first boot.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo) to read SMBIOS tables." >&2
    echo "Showing what is available without root ..."
fi

section() { printf '\n== %s ==\n' "$1"; }

section "BIOS / UEFI mode"
if [ -d /sys/firmware/efi ]; then
    echo "Mode: UEFI"
else
    echo "Mode: Legacy BIOS (CSM)"
fi

section "Secure Boot"
if [ -f /sys/firmware/efi/efivars/SecureBoot-*/ ]; then
    sb=$(od -An -tu1 /sys/firmware/efi/efivars/SecureBoot-* 2>/dev/null | tr -d ' ' | tail -c 1)
    [ "$sb" = "1" ] && echo "Secure Boot: enabled" || echo "Secure Boot: disabled"
else
    echo "Secure Boot: not applicable (BIOS mode)"
fi

section "SMBIOS / DMI tables"
if command -v dmidecode >/dev/null 2>&1 && [ "$(id -u)" -eq 0 ]; then
    echo "BIOS vendor:    $(dmidecode -s bios-vendor 2>/dev/null || echo 'unavailable')"
    echo "BIOS version:   $(dmidecode -s bios-version 2>/dev/null || echo 'unavailable')"
    echo "BIOS date:      $(dmidecode -s bios-release-date 2>/dev/null || echo 'unavailable')"
    echo "BIOS revision:  $(dmidecode -s bios-revision 2>/dev/null || echo 'unavailable')"
    echo
    echo "Motherboard vendor: $(dmidecode -s baseboard-manufacturer 2>/dev/null || echo 'unavailable')"
    echo "Motherboard product: $(dmidecode -s baseboard-product-name 2>/dev/null || echo 'unavailable')"
    echo "Motherboard version: $(dmidecode -s baseboard-version 2>/dev/null || echo 'unavailable')"
else
    echo "dmidecode is not installed or not running as root."
    echo "Install with: sudo apt install dmidecode"
    echo "Then run with: sudo sh $0"
fi

section "Boot order (current)"
if command -v efibootmgr >/dev/null 2>&1; then
    efibootmgr 2>/dev/null | sed 's/^/  /' || echo "  efibootmgr produced no output."
else
    echo "  efibootmgr not available (BIOS-mode machine)."
    echo "  To change boot order, enter BIOS setup at POST (see docs/bios-boot-cheatsheet.md)."
fi

section "USB boot support"
sh /usr/share/os-anything/scripts/usb-boot-check.sh 2>/dev/null || \
    echo "  usb-boot-check.sh is not installed."

section "fwupd updatable firmware"
if command -v fwupdmgr >/dev/null 2>&1; then
    fwupdmgr get-devices 2>/dev/null | grep -A 2 -i 'BIOS\|UEFI\|firmware' | head -n 20 || \
        echo "  fwupd reports no updatable firmware."
else
    echo "  fwupd is not installed."
fi

printf '\nThis report is informational. It does not flash firmware or modify BIOS settings.\n'
