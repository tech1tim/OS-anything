#!/bin/sh
# OS-anything Control Centre panel: Display brightness (laptops).
# Uses /sys/class/backlight when available, falls back to xbacklight.
set -u

# Discover the backlight device.
BACKLIGHT_SYS=""
if [ -d /sys/class/backlight ]; then
    BACKLIGHT_SYS=$(ls -1 /sys/class/backlight 2>/dev/null | head -n 1)
fi

current_brightness() {
    if [ -n "$BACKLIGHT_SYS" ]; then
        cur=$(cat /sys/class/backlight/$BACKLIGHT_SYS/brightness 2>/dev/null || echo 0)
        max=$(cat /sys/class/backlight/$BACKLIGHT_SYS/max_brightness 2>/dev/null || echo 1)
        if [ "$max" -gt 0 ]; then
            echo $((cur * 100 / max))
        else
            echo 0
        fi
    elif command -v xbacklight >/dev/null 2>&1; then
        xbacklight -get 2>/dev/null | awk '{printf "%d", $1}'
    else
        echo "?"
    fi
}

set_brightness() {
    val=$1
    if [ -n "$BACKLIGHT_SYS" ]; then
        max=$(cat /sys/class/backlight/$BACKLIGHT_SYS/max_brightness 2>/dev/null || echo 1)
        new=$((val * max / 100))
        [ "$new" -gt "$max" ] && new=$max
        [ "$new" -lt 1 ] && new=1
        if [ -w /sys/class/backlight/$BACKLIGHT_SYS/brightness ]; then
            echo "$new" > /sys/class/backlight/$BACKLIGHT_SYS/brightness
            echo "Brightness set to $val%."
        else
            echo "Cannot write to backlight sysfs; try with sudo."
        fi
    elif command -v xbacklight >/dev/null 2>&1; then
        xbacklight -set "$val"
        echo "Brightness set to $val% via xbacklight."
    else
        echo "No brightness control method available."
        echo "Install xbacklight: sudo apt install xbacklight"
    fi
}

cur=$(current_brightness)
echo "OS-anything — Display brightness"
echo "Current brightness: ${cur}%"
echo
printf 'New brightness (0-100, or +N / -N): '
IFS= read -r input || exit 0

case "$input" in
    ''|*[!0-9+-]*) echo "Invalid input."; exit 1 ;;
esac

case "$input" in
    +*) target=$((cur + ${input#+})); [ "$target" -gt 100 ] && target=100 ;;
    -*) target=$((cur - ${input#-})); [ "$target" -lt 0 ] && target=0 ;;
    *) target=$input ;;
esac

set_brightness "$target"
