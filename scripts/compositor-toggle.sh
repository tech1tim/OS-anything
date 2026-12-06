#!/bin/sh
# OS-anything compositor toggle. Starts or stops picom (the lightweight
# X compositor) and remembers the choice so the user's setting is
# restored on next login.
set -u

STATE_FILE="${HOME:-}/.config/os-anything/compositor-enabled"
mkdir -p "$(dirname "$STATE_FILE")"

if ! command -v picom >/dev/null 2>&1; then
    echo "picom is not installed; install it with:"
    echo "  sudo apt install picom"
    exit 1
fi

cmd=${1:-status}

case "$cmd" in
    on|enable)
        if pidof picom >/dev/null 2>&1; then
            echo "picom is already running."
        else
            picom -b --config /dev/null 2>/dev/null || picom -b
            echo "picom started."
        fi
        touch "$STATE_FILE"
        echo "Compositor will start automatically on next login."
        ;;
    off|disable)
        if pidof picom >/dev/null 2>&1; then
            pkill picom
            echo "picom stopped."
        else
            echo "picom was not running."
        fi
        rm -f "$STATE_FILE"
        echo "Compositor will not start on next login."
        ;;
    status)
        if pidof picom >/dev/null 2>&1; then
            echo "picom is running."
        else
            echo "picom is not running."
        fi
        if [ -f "$STATE_FILE" ]; then
            echo "Auto-start on login: enabled"
        else
            echo "Auto-start on login: disabled"
        fi
        ;;
    *)
        echo "Usage: $0 {on|off|status}" >&2
        exit 2
        ;;
esac
