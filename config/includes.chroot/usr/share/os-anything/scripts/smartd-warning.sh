#!/bin/sh
# smartd warning script. Called by smartd when a SMART attribute
# crosses its threshold. Writes a marker file that the Control Centre
# SMART monitor entry can read, and shows a desktop notification if
# xfce4-notifyd is available.
set -u

MARKER=/var/lib/os-anything/smart-warning
mkdir -p "$(dirname "$MARKER")"
echo "$(date -u +%FT%TZ) smartd reported a failure on $SMARTD_DEVICESTRING" >> "$MARKER"

# Try a desktop notification (will only show if a user is logged in).
if command -v notify-send >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
    notify-send -u critical -i dialog-warning \
        "Disk health warning" \
        "SMART reported a problem with $SMARTD_DEVICESTRING. Back up your data now."
fi

exit 0
