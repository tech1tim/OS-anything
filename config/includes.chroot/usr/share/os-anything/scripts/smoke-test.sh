#!/bin/sh
# Post-upgrade smoke test. Runs once on the first boot after an APT
# upgrade. Verifies that the system came up cleanly; if it did, removes
# the pending-smoke-test marker. If it didn't, logs the failure so the
# user can boot the pre-upgrade snapshot.
set -eu

MARKER="/var/lib/os-anything/pending-smoke-test"
LOG="/var/log/os-anything-smoke-test.log"

if [ ! -f "$MARKER" ]; then
    exit 0
fi

{
    echo "== OS-anything post-upgrade smoke test $(date -u +%FT%TZ) =="
    echo "Kernel: $(uname -r)"
    echo "Uptime: $(awk '{printf "%.1f minutes", $1 / 60}' /proc/uptime 2>/dev/null)"
} > "$LOG"

failures=0

# Check 1: systemd default target reached.
if systemctl is-system-running 2>/dev/null | grep -qE 'running|degraded'; then
    echo "systemd state: OK" >> "$LOG"
else
    echo "systemd state: FAILED ($(systemctl is-system-running 2>/dev/null))" >> "$LOG"
    failures=$((failures + 1))
fi

# Check 2: X / LightDM is active.
if systemctl is-active lightdm >/dev/null 2>&1; then
    echo "lightdm: OK" >> "$LOG"
else
    echo "lightdm: not active (this is OK on a server install)" >> "$LOG"
fi

# Check 3: networking is up.
if ip route show default >/dev/null 2>&1; then
    echo "network: OK" >> "$LOG"
else
    echo "network: no default route" >> "$LOG"
fi

# Check 4: package consistency.
if command -v dpkg >/dev/null 2>&1; then
    if dpkg --audit 2>/dev/null | grep -q .; then
        echo "dpkg --audit: FAILED (broken packages)" >> "$LOG"
        failures=$((failures + 1))
    else
        echo "dpkg --audit: OK" >> "$LOG"
    fi
fi

if [ "$failures" -eq 0 ]; then
    echo "RESULT: PASS" >> "$LOG"
    rm -f "$MARKER"
else
    echo "RESULT: FAIL ($failures checks failed)" >> "$LOG"
    echo "Boot the pre-upgrade snapshot from the GRUB menu to roll back." >> "$LOG"
fi

exit 0
