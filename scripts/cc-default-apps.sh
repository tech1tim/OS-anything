#!/bin/sh
# OS-anything Control Centre panel: Default applications.
# Wraps xdg-mime so the user can pick the default browser, terminal,
# file manager, image viewer, etc.
set -u

menu() {
    cat <<MENU
OS-anything — Default applications
---------------------------------
1) Show current defaults
2) Set default web browser
3) Set default terminal emulator
4) Set default file manager
5) Set default image viewer
6) Set default text editor
7) Set default PDF viewer
8) Quit
MENU
}

show_defaults() {
    for kind in x-scheme-handler/http text/html x-scheme-handler/terminal inode/directory image/jpeg text/plain application/pdf; do
        app=$(xdg-mime query default "$kind" 2>/dev/null || echo "(none)")
        printf '  %-30s %s\n' "$kind" "$app"
    done
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) show_defaults ;;
        2)
            printf 'Browser .desktop file (e.g. firefox-esr.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" x-scheme-handler/http x-scheme-handler/https text/html
            echo "Default browser set to $app."
            ;;
        3)
            printf 'Terminal .desktop file (e.g. lxterminal.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" x-scheme-handler/terminal
            echo "Default terminal set to $app."
            ;;
        4)
            printf 'File manager .desktop file (e.g. pcmanfm.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" inode/directory
            echo "Default file manager set to $app."
            ;;
        5)
            printf 'Image viewer .desktop file (e.g. eog.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" image/jpeg image/png
            echo "Default image viewer set to $app."
            ;;
        6)
            printf 'Text editor .desktop file (e.g. mousepad.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" text/plain
            echo "Default text editor set to $app."
            ;;
        7)
            printf 'PDF viewer .desktop file (e.g. evince.desktop): '
            IFS= read -r app || exit 0
            xdg-mime default "$app" application/pdf
            echo "Default PDF viewer set to $app."
            ;;
        8) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
