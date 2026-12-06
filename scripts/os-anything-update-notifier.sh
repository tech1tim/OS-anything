#!/bin/sh
# OS-anything update notifier. Checks the local APT cache for pending
# upgrades and writes a status file that the Tint2 panel tray icon can
# poll. Designed to be invoked by a systemd timer once per day.
set -eu

STATE_DIR="/var/lib/os-anything"
STATE_FILE="$STATE_DIR/updates-available"
mkdir -p "$STATE_DIR"

# Refresh package lists non-interactively.
apt-get -q update >/dev/null 2>&1 || true

# Count upgradable packages.
count=$(apt list --upgradable 2>/dev/null | grep -c '/bookworm' || true)

# Security-only count.
security=$(apt list --upgradable 2>/dev/null | grep -c 'bookworm-security' || true)

now=$(date -u +%s)
cat > "$STATE_FILE" <<EOF
checked_at=$now
total=$count
security=$security
EOF

echo "Checked at $now: $count upgrades ($count total, $security security)."
