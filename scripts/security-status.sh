#!/bin/sh
# OS-anything security status. Wraps debsecan to report unpatched CVEs
# in installed packages, sorted by severity. Designed to be invoked
# from the Control Centre Security panel.
set -u

if ! command -v debsecan >/dev/null 2>&1; then
    echo "debsecan is not installed; install it with:"
    echo "  sudo apt install debsecan"
    exit 1
fi

REPORT=$(mktemp)
trap 'rm -f "$REPORT"' EXIT

# debsecan --report returns 0 if there are no vulnerabilities, non-zero
# otherwise. We always capture the output.
debsecan --suite bookworm --report > "$REPORT" 2>&1 || true

echo "OS-anything — security status"
echo "=============================="
echo

if [ ! -s "$REPORT" ]; then
    echo "No known unpatched CVEs in installed packages."
    echo "This is a snapshot of the Debian security tracker at $(date -u +%FT%TZ)."
    exit 0
fi

echo "Unpatched CVEs in installed packages:"
echo
cat "$REPORT" | sed 's/^/  /'

echo
echo "Severity counts:"
remote=$(grep -c 'remotely exploitable' "$REPORT" 2>/dev/null || echo 0)
highly=$(grep -c 'high urgency' "$REPORT" 2>/dev/null || echo 0)
echo "  remotely exploitable: $remote"
echo "  high urgency:         $highly"

echo
echo "To fix the issues above, run:"
echo "  sudo sh /usr/share/os-anything/scripts/safe-upgrade.sh"
echo
echo "For security-only automatic updates, enable unattended-upgrades in"
echo "the Control Centre Security panel."
