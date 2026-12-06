#!/bin/sh
# OS-anything Control Centre panel: Locale and keyboard layout.
# Wraps localectl and setxkbmap.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

menu() {
    cat <<MENU
OS-anything — Locale and keyboard
---------------------------------
Current locale:   $(localectl status | awk '/System Locale/ {print $3}')
Current keymap:   $(localectl status | awk '/VC Keymap/ {print $3}')
Current X layout: $(localectl status | awk '/X11 Layout/ {print $3}')

1) List available locales
2) Set system locale
3) Set virtual console keymap
4) Set X11 keyboard layout
5) Set X11 keyboard variant
6) Quit
MENU
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) localectl list-locales ;;
        2)
            printf 'Locale (e.g. en_US.UTF-8): '
            IFS= read -r loc || exit 0
            localectl set-locale LANG="$loc"
            echo "Locale set. Reboot or re-login for changes to take effect."
            ;;
        3)
            echo "Common keymaps: us, ru, de, fr, es, uk"
            localectl list-keymaps | head -n 30
            printf 'Keymap: '
            IFS= read -r km || exit 0
            localectl set-keymap "$km"
            ;;
        4)
            echo "Common layouts: us, ru, de, fr, es, uk"
            printf 'Layout: '
            IFS= read -r lay || exit 0
            localectl set-x11-keymap "$lay"
            ;;
        5)
            printf 'Variant (e.g. intl, nodeadkeys): '
            IFS= read -r var || exit 0
            lay=$(localectl status | awk '/X11 Layout/ {print $3}')
            localectl set-x11-keymap "$lay" "" "$var"
            ;;
        6) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
