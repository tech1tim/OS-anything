#!/bin/sh
# OS-anything Control Centre panel: Power management (laptops).
# Wraps xfce4-power-manager-settings and systemd logind config.
set -u

menu() {
    cat <<MENU
OS-anything — Power management
------------------------------
1) Open XFCE power manager settings (GUI)
2) Show current power state
3) Set lid close action (AC)
4) Set lid close action (battery)
5) Set idle sleep timeout (AC)
6) Set idle sleep timeout (battery)
7) Quit
MENU
}

if [ "${1:-}" = "--gui" ]; then
    if command -v xfce4-power-manager-settings >/dev/null 2>&1; then
        xfce4-power-manager-settings &
    else
        echo "xfce4-power-manager is not installed; install it with:"
        echo "  sudo apt install xfce4-power-manager"
    fi
    exit 0
fi

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) sh "$0" --gui ;;
        2)
            upower -d 2>/dev/null | head -n 30 || echo "upower not available."
            ;;
        3|4|5|6)
            if [ "$(id -u)" -ne 0 ]; then
                echo "Run as root to change logind settings." >&2
                continue
            fi
            conf=/etc/systemd/logind.conf
            case "$choice" in
                3) key=HandleLidSwitchExternalPower; vals="ignore suspend poweroff" ;;
                4) key=HandleLidSwitch; vals="ignore suspend poweroff" ;;
                5) key=IdleActionSecAC; echo "Not yet implemented; edit $conf."; continue ;;
                6) key=IdleActionSecBattery; echo "Not yet implemented; edit $conf."; continue ;;
            esac
            printf 'Value (%s): ' "$vals"
            IFS= read -r val || exit 0
            if grep -q "^$key=" "$conf" 2>/dev/null; then
                sed -i "s/^$key=.*/$key=$val/" "$conf"
            else
                echo "$key=$val" >> "$conf"
            fi
            echo "Set $key=$val in $conf"
            echo "Reboot or: systemctl restart systemd-logind"
            ;;
        7) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
