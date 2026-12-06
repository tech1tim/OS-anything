#!/bin/sh
# OS-anything USBGuard helper. Wraps usbguard with a small interactive
# menu. By default USBGuard blocks new USB devices until approved; this
# script lets the user list pending devices, allow or reject them, and
# view the policy.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v usbguard >/dev/null 2>&1; then
    echo "usbguard is not installed; install it with:"
    echo "  sudo apt install usbguard"
    exit 1
fi

menu() {
    cat <<MENU
OS-anything USB device guard
----------------------------
1) List connected USB devices
2) List pending (blocked) devices
3) Allow a pending device
4) Block a connected device
5) Show current policy
6) Enable USBGuard daemon (block new devices by default)
7) Disable USBGuard daemon (allow all devices)
8) Quit
MENU
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) usbguard list-devices ;;
        2) usbguard list-devices --blocked ;;
        3)
            printf 'Device ID to allow: '
            IFS= read -r id || exit 0
            usbguard allow-device "$id"
            ;;
        4)
            printf 'Device ID to block: '
            IFS= read -r id || exit 0
            usbguard block-device "$id"
            ;;
        5) cat /etc/usbguard/rules.conf 2>/dev/null || echo "Policy file not found." ;;
        6) systemctl enable --now usbguard ;;
        7) systemctl disable --now usbguard ;;
        8) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
