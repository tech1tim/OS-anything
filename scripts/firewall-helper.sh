#!/bin/sh
# OS-anything firewall helper. Wraps ufw with a small interactive menu.
# Sane defaults: deny incoming, allow outgoing. Optional toggles for
# SSH, Samba, and VNC.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v ufw >/dev/null 2>&1; then
    echo "ufw is not installed; install it with:"
    echo "  sudo apt install ufw"
    exit 1
fi

menu() {
    cat <<MENU
OS-anything firewall (ufw)
--------------------------
1) Show status
2) Enable firewall (deny incoming, allow outgoing)
3) Disable firewall
4) Allow SSH (port 22)
5) Allow Samba (ports 137-139, 445)
6) Allow VNC (port 5900)
7) Reset to defaults
8) Quit
MENU
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) ufw status verbose ;;
        2) ufw default deny incoming; ufw default allow outgoing; ufw --force enable ;;
        3) ufw --force disable ;;
        4) ufw allow 22/tcp ;;
        5) ufw allow 137:139/udp; ufw allow 445/udp; ufw allow 445/tcp ;;
        6) ufw allow 5900/tcp ;;
        7) ufw --force reset; ufw default deny incoming; ufw default allow outgoing ;;
        8) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
