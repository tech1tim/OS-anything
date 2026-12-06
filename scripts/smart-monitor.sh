#!/bin/sh
# OS-anything disk health monitor. Wraps smartmontools to run a short
# SMART test on each disk and report any attributes that have crossed
# their threshold. Designed to be invoked from the Control Centre or
# from the smartd daily run.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v smartctl >/dev/null 2>&1; then
    echo "smartmontools is not installed; install it with:"
    echo "  sudo apt install smartmontools"
    exit 1
fi

echo "OS-anything — disk health monitor"
echo "=================================="
echo

# Find disks.
disks=$(lsblk -drno NAME 2>/dev/null | grep -E '^sd|^hd|^nvme|^mmcblk' || true)
if [ -z "$disks" ]; then
    echo "No disks detected."
    exit 0
fi

failures=0

for disk in $disks; do
    dev=/dev/$disk
    [ -b "$dev" ] || continue
    echo "-- $dev --"
    if ! smartctl -i "$dev" 2>/dev/null | grep -q 'SMART support'; then
        echo "  SMART not supported on this device."
        echo
        continue
    fi
    # Overall health.
    health=$(smartctl -H "$dev" 2>/dev/null | awk -F: '/overall health/ {gsub(/^[ \t]+/, "", $2); print $2}')
    echo "  Overall health: ${health:-unknown}"
    # Show attributes that have failed or are warning.
    echo "  Attribute status:"
    smartctl -A "$dev" 2>/dev/null | awk '
        /^ID#/ { header=1; next }
        header && /^[ ]*[0-9]/ {
            id=$1; name=$2; flag=$4; value=$4; worst=$5; thresh=$6; when_failed=$9
            if (when_failed != "-" && when_failed != "") {
                print "    FAILED: " name " (id " id ") at " when_failed
            }
        }
    '
    # Run a short test if the user wants.
    printf '  Run a short SMART test now? [y/N] '
    IFS= read -r ans || ans=""
    if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
        smartctl -t short "$dev" 2>&1 | grep -E 'recommended|will complete' | sed 's/^/    /'
        echo "  (test runs in background; re-run this script to see results)"
    fi
    echo
    [ "$health" = "PASSED" ] || failures=$((failures + 1))
done

if [ "$failures" -gt 0 ]; then
    echo "WARNING: $failures disk(s) failed the overall health check."
    echo "Back up important data immediately and consider replacing the disk."
    exit 1
fi

echo "All disks passed the overall SMART health check."
