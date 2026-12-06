#!/bin/sh
# OS-anything Control Centre panel: Date, time and NTP.
# Wraps timedatectl with a small interactive menu.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v timedatectl >/dev/null 2>&1; then
    echo "timedatectl is not available; install systemd." >&2
    exit 1
fi

menu() {
    cat <<MENU
OS-anything — Date, time and NTP
--------------------------------
Current status:
$(timedatectl status | sed 's/^/  /')

1) Enable NTP (automatic time sync)
2) Disable NTP
3) Set timezone (interactive)
4) Set date and time manually
5) Quit
MENU
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) timedatectl set-ntp true; echo "NTP enabled." ;;
        2) timedatectl set-ntp false; echo "NTP disabled." ;;
        3)
            echo "Common timezones:"
            timedatectl list-timezones | head -n 30
            printf 'Enter a timezone (e.g. Europe/Moscow): '
            IFS= read -r tz || exit 0
            timedatectl set-timezone "$tz"
            echo "Timezone set to $tz."
            ;;
        4)
            timedatectl set-ntp false
            printf 'Date and time (YYYY-MM-DD HH:MM:SS): '
            IFS= read -r dt || exit 0
            timedatectl set-time "$dt"
            echo "Time set to $dt."
            ;;
        5) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
