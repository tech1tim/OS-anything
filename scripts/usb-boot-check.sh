#!/bin/sh
# OS-anything USB bootability checker. Examines the BIOS/DMI strings to
# guess whether the machine supports booting from USB. The check is
# heuristic: old BIOSes do not always report their boot capabilities in
# a consistent way.
set -u

section() { printf '\n== %s ==\n' "$1"; }

section "USB boot support check"

# Heuristic 1: BIOS date. Machines made after ~2002 usually support USB boot.
bios_date=$(dmidecode -s bios-release-date 2>/dev/null || echo "")
if [ -n "$bios_date" ]; then
    echo "BIOS date: $bios_date"
    # dmidecode date format is typically MM/DD/YYYY.
    year=$(echo "$bios_date" | awk -F/ '{print $3}')
    if [ -n "$year" ] && [ "$year" -ge 2005 ] 2>/dev/null; then
        echo "  Likely supports USB boot (BIOS date $year)."
    elif [ -n "$year" ] && [ "$year" -ge 2002 ] 2>/dev/null; then
        echo "  May support USB boot (BIOS date $year). Test with a USB stick."
    elif [ -n "$year" ]; then
        echo "  Probably does NOT support USB boot (BIOS date $year)."
        echo "  Use the CD ISO path, or PLOP Boot Manager from CD to chainload USB."
    fi
else
    echo "  BIOS date not available (run as root)."
fi

# Heuristic 2: BIOS vendor string. Some vendors added USB boot earlier than others.
bios_vendor=$(dmidecode -s bios-vendor 2>/dev/null || echo "")
if [ -n "$bios_vendor" ]; then
    echo "BIOS vendor: $bios_vendor"
    case "$bios_vendor" in
        *Award*) echo "  Award BIOSes from 2001+ usually support USB boot. Check BIOS settings." ;;
        *AMI*)   echo "  AMI BIOSes from 2002+ usually support USB boot." ;;
        *Phoenix*) echo "  Phoenix BIOSes vary; check the Boot menu in BIOS setup." ;;
    esac
fi

# Heuristic 3: USB controller presence.
if command -v lspci >/dev/null 2>&1; then
    usb_controllers=$(lspci 2>/dev/null | grep -ci 'usb controller' || echo 0)
    echo "USB controllers detected: $usb_controllers"
    if [ "$usb_controllers" -eq 0 ]; then
        echo "  No USB controller detected; this machine predates USB."
        echo "  Use the CD ISO path only."
    fi
fi

section "Connected USB devices"
if command -v lsusb >/dev/null 2>&1; then
    lsusb 2>/dev/null | sed 's/^/  /' || echo "  lsusb produced no output."
else
    echo "  lsusb not available; install usbutils."
fi

section "How to test"
echo "1. Write the OS-anything ISO to a USB stick:"
echo "   sudo cp os-anything.iso /dev/sdX; sync"
echo "2. Plug the USB into the target machine."
echo "3. Power on, immediately press the BIOS Boot Menu key."
echo "   (See docs/bios-boot-cheatsheet.md for the right key per vendor.)"
echo "4. If the USB stick appears in the boot menu, USB boot works."
echo "   If not, enter BIOS Setup and enable 'USB Boot' / 'Legacy USB Support'."
echo "5. If neither works, use the CD ISO, or PLOP Boot Manager on CD to chainload USB."
