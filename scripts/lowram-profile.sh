#!/bin/sh
# Apply or remove the OS-anything low-RAM service mask. When enabled,
# a curated set of non-essential systemd services is masked so the
# system boots into a minimal Openbox + Tint2 + terminal environment.
# Useful on machines with less than 512 MiB RAM.
#
# Usage:
#   sudo sh scripts/lowram-profile.sh enable
#   sudo sh scripts/lowram-profile.sh disable
#   sh scripts/lowram-profile.sh status
set -eu

MASK_LIST="/usr/share/os-anything/lowram-mask.list"

if [ "$(id -u)" -eq 0 ] && [ "$1" = "enable" ] || [ "$1" = "disable" ]; then
    if [ ! -f "$MASK_LIST" ]; then
        echo "Mask list not found: $MASK_LIST" >&2
        exit 1
    fi
    while IFS= read -r unit; do
        case "$unit" in
            ""|\#*) continue ;;
        esac
        if [ "$1" = "enable" ]; then
            systemctl mask "$unit" 2>/dev/null || true
        else
            systemctl unmask "$unit" 2>/dev/null || true
        fi
    done < "$MASK_LIST"
    echo "Low-RAM profile $1d. Reboot for the change to take full effect."
    exit 0
fi

if [ "$1" = "status" ]; then
    masked=0
    unmasked=0
    while IFS= read -r unit; do
        case "$unit" in
            ""|\#*) continue ;;
        esac
        if systemctl is-masked "$unit" >/dev/null 2>&1; then
            echo "masked:   $unit"
            masked=$((masked + 1))
        else
            echo "active:   $unit"
            unmasked=$((unmasked + 1))
        fi
    done < "$MASK_LIST" 2>/dev/null || true
    echo "$masked masked, $unmasked active"
    exit 0
fi

echo "Usage: $0 {enable|disable|status}" >&2
exit 2
