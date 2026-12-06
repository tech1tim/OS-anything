#!/bin/sh
# First-boot hardware probe. Runs once on the first user login from
# the autostart desktop entry. Detects common old Wi-Fi chipsets,
# missing PAE support, low RAM, and suggests which optional profile
# the user might want to enable. Output is shown in a small terminal
# window via lxterminal.
set -u

STATE_DIR="${HOME:-/root}/.config/os-anything"
STATE_FILE="$STATE_DIR/first-boot-probe.done"
mkdir -p "$STATE_DIR"

if [ -f "$STATE_FILE" ]; then
    exit 0
fi

OUT=$(mktemp)
trap 'rm -f "$OUT"' EXIT

{
    echo "OS-anything — first-boot hardware probe"
    echo "========================================"
    echo

    echo "== Memory =="
    ram_mib=$(awk '/^MemTotal:/ {printf "%.0f", $2 / 1024; exit}' /proc/meminfo 2>/dev/null || echo 0)
    echo "Installed memory: ${ram_mib} MiB"
    if [ "$ram_mib" -gt 0 ] && [ "$ram_mib" -lt 512 ]; then
        echo "Suggestion: enable the low-RAM profile to free memory."
        echo "  Run: sudo sh /usr/share/os-anything/scripts/lowram-profile.sh enable"
    fi
    echo

    echo "== PAE support =="
    if grep -Eq '(^|[[:space:]])pae([[:space:]]|$)' /proc/cpuinfo 2>/dev/null; then
        echo "PAE flag detected — 686-pae kernel is supported."
    else
        echo "WARNING: no PAE flag detected. The 686-pae kernel may not boot here."
        echo "See: docs/non-pae-exclusion.md"
    fi
    echo

    echo "== CPU =="
    awk -F: '/^model name[[:space:]]*:/ {sub(/^[[:space:]]+/, "", $2); print "CPU: " $2; exit}' /proc/cpuinfo 2>/dev/null || echo "CPU information unavailable."
    echo

    echo "== Wi-Fi adapters and suggested firmware =="
    if command -v lspci >/dev/null 2>&1; then
        wifi_line=$(lspci -nn 2>/dev/null | grep -iE 'network controller|wireless')
        if [ -n "$wifi_line" ]; then
            echo "Detected:"
            echo "$wifi_line" | sed 's/^/  /'
            echo
            echo "Common old chipsets and matching Debian firmware packages:"
            echo "$wifi_line" | grep -qiE '2200BG|IPW2200|PRO/Wireless 2200' && echo "  - Intel 2200BG: enable the legacy-firmware profile."
            echo "$wifi_line" | grep -qiE 'RT73|RT2500|RT61|RT2561' && echo "  - Ralink RT73/RT2500: enable the legacy-firmware profile."
            echo "$wifi_line" | grep -qiE 'BCM43|Broadcom.*802\.11' && echo "  - Broadcom BCM43xx: enable the legacy-firmware profile."
            echo "$wifi_line" | grep -qiE 'AR242|AR5001|AR928' && echo "  - Atheros AR2xxx: usually works with ath5k/ath9k (free driver)."
            echo
            echo "To enable a profile:"
            echo "  sudo apt install firmware-linux-nonfree"
            echo "  Or rebuild the image with: sh scripts/enable-profile.sh legacy-firmware"
        else
            echo "No PCI Wi-Fi adapter detected."
        fi
    else
        echo "lspci not available; install pciutils for adapter detection."
    fi
    echo

    echo "== Disk health =="
    if command -v smartctl >/dev/null 2>&1; then
        for disk in /dev/sda /dev/sdb /dev/hda; do
            [ -b "$disk" ] || continue
            echo "Checking $disk ..."
            smartctl -H "$disk" 2>/dev/null | grep -i 'overall health' | sed 's/^/  /' || echo "  (no SMART data)"
        done
    else
        echo "smartmontools not installed; install for disk health checks."
    fi
    echo

    echo "== Done =="
    echo "This probe runs only once. To run it again:"
    echo "  rm -f \"$STATE_FILE\" && /usr/share/os-anything/scripts/first-boot-probe.sh"
} > "$OUT" 2>&1

# Display in a terminal window if we're in X, otherwise just print.
if [ -n "${DISPLAY:-}" ] && command -v lxterminal >/dev/null 2>&1; then
    lxterminal --command "sh -c 'cat \"$OUT\"; echo; printf "Press Enter to close. "; IFS= read -r _'" >/dev/null 2>&1 &
else
    cat "$OUT"
fi

touch "$STATE_FILE"
