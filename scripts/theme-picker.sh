#!/bin/sh
# OS-anything theme picker. Lists available desktop theme presets and
# applies the chosen one by writing GTK, Openbox, Tint2 and wallpaper
# configuration directly (no dependency on gsettings or xfconf-query).
set -u

PRESETS_DIR="/usr/share/os-anything/themes"
USER_CONFIG="${HOME:-}/.config"

list_presets() {
    if [ ! -d "$PRESETS_DIR" ]; then
        echo "(no presets directory at $PRESETS_DIR)" >&2
        return 1
    fi
    ls -1 "$PRESETS_DIR"/*.sh 2>/dev/null | while IFS= read -r f; do
        name=$(basename "$f" .sh)
        desc=$(head -n 3 "$f" | grep '^# Description:' | sed 's/^# Description: //')
        printf '%s|%s\n' "$name" "$desc"
    done
}

apply_preset() {
    preset=$1
    script="$PRESETS_DIR/$preset.sh"
    if [ ! -x "$script" ] && [ ! -f "$script" ]; then
        echo "Preset not found: $preset" >&2
        return 1
    fi
    sh "$script" "$USER_CONFIG"
    echo "Applied preset: $preset"
    echo "Restart Openbox for the changes to take full effect:"
    echo "  openbox --reconfigure"
}

if [ "${1:-}" = "--list" ]; then
    list_presets
    exit 0
fi

# Interactive menu.
if command -v dialog >/dev/null 2>&1; then
    items=$(list_presets | awk -F'|' '{printf "%s \"%s\" ", $1, $2}')
    choice=$(eval "dialog --clear --backtitle 'OS-anything' --title 'Theme picker' \
        --menu 'Choose a desktop theme preset:' 18 70 12 $items exit \"Close without changing\" 3>&1 1>&2 2>&3") || exit 0
else
    echo "Available presets:"
    list_presets | awk -F'|' '{printf "  %2d) %-18s %s\n", NR, $1, $2}'
    printf 'Choose number (or name): '
    IFS= read -r choice_num || exit 0
    case "$choice_num" in
        ''|*[!0-9]*) choice=$choice_num ;;
        *) choice=$(list_presets | awk -F'|' -v n="$choice_num" 'NR==n {print $1; exit}') ;;
    esac
fi

if [ -z "$choice" ] || [ "$choice" = "exit" ]; then
    echo "No theme applied."
    exit 0
fi

apply_preset "$choice"
