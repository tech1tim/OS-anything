#!/bin/sh
# OS-anything battery health report. Uses upower to show current
# capacity vs. design capacity, cycle count if available, and a
# plain-language verdict on battery health.
set -u

if ! command -v upower >/dev/null 2>&1; then
    echo "upower is not installed; install it with:"
    echo "  sudo apt install upower"
    exit 1
fi

echo "OS-anything — battery health report"
echo "===================================="
echo

# Find battery devices.
bats=$(upower -e 2>/dev/null | grep -i 'battery' || true)
if [ -z "$bats" ]; then
    echo "No battery devices detected."
    echo "This is normal on a desktop machine."
    exit 0
fi

for bat in $bats; do
    echo "-- $bat --"
    info=$(upower -i "$bat" 2>/dev/null)
    [ -z "$info" ] && { echo "  (no info)"; echo; continue; }

    echo "$info" | grep -E 'vendor|model|serial|technology|updated|state|energy|capacity|energy-full|energy-full-design|cycles' | sed 's/^/  /'

    # Extract numbers for the verdict.
    full=$(echo "$info" | awk -F: '/energy-full:/ {gsub(/[^0-9.]/, "", $2); print $2}')
    design=$(echo "$info" | awk -F: '/energy-full-design:/ {gsub(/[^0-9.]/, "", $2); print $2}')
    if [ -n "$full" ] && [ -n "$design" ] && [ "$(echo "$design > 0" | awk '{print ($1>0)}')" = "1" ]; then
        pct=$(awk -v f="$full" -v d="$design" 'BEGIN {printf "%.1f", f / d * 100}')
        echo
        echo "  Health verdict:"
        verdict=$(awk -v p="$pct" 'BEGIN {
            if (p >= 80) print "  Good — battery holds " p "% of original charge."
            else if (p >= 60) print "  Fair — battery holds " p "% of original charge. Consider replacement if runtime is short."
            else if (p >= 40) print "  Poor — battery holds " p "% of original charge. Replacement recommended."
            else print "  Bad — battery holds " p "% of original charge. Replace now."
        }')
        echo "$verdict"
    fi
    echo
done
