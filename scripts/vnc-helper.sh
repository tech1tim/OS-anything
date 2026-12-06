#!/bin/sh
# OS-anything remote help helper. Starts a one-time VNC server with a
# random password, prints the IP address and password so the user can
# read them to a remote helper over the phone, and stops after the
# session ends.
#
# Usage:
#   sudo sh scripts/vnc-helper.sh start [port]
#   sudo sh scripts/vnc-helper.sh stop
#   sudo sh scripts/vnc-helper.sh status
set -u

if ! command -v x11vnc >/dev/null 2>&1; then
    echo "x11vnc is not installed; install it with:"
    echo "  sudo apt install x11vnc"
    exit 1
fi

STATE=/var/lib/os-anything/vnc-state

cmd=${1:-}
case "$cmd" in
    start)
        if [ "$(id -u)" -ne 0 ]; then
            # Need to run as the logged-in user to share their X session.
            echo "Run as the user who needs help, not as root." >&2
            echo "Just run: sh /usr/share/os-anything/scripts/vnc-helper.sh start" >&2
            exit 1
        fi
        port=${2:-5900}
        # Generate a 6-digit one-time password.
        pass=$(awk 'BEGIN{srand(); print int(rand()*900000)+100000}')
        # Pick the display of the current user.
        display=${DISPLAY:-:0}
        x11vnc -display "$display" -rfbauth /dev/null -passwd "$pass" \
            -forever -shared -bg -o /tmp/os-anything-vnc.log \
            -rfbport "$port" 2>/dev/null
        sleep 1
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
        echo "=================================================="
        echo " OS-anything remote help is running"
        echo "--------------------------------------------------"
        echo " IP address : $ip"
        echo " Port       : $port"
        echo " Password   : $pass"
        echo "--------------------------------------------------"
        echo " Read these three values to your remote helper."
        echo " They should connect with any VNC viewer to:"
        echo "   $ip:$port"
        echo "=================================================="
        echo " To stop the VNC server when done:"
        echo "   sh /usr/share/os-anything/scripts/vnc-helper.sh stop"
        mkdir -p "$(dirname "$STATE")"
        echo "port=$port pid=$(pgrep -n x11vnc)" > "$STATE"
        ;;
    stop)
        pkill x11vnc 2>/dev/null && echo "VNC server stopped." || echo "VNC server was not running."
        rm -f "$STATE"
        ;;
    status)
        if pidof x11vnc >/dev/null 2>&1; then
            echo "VNC server is running (pid $(pidof x11vnc))."
            [ -f "$STATE" ] && cat "$STATE"
        else
            echo "VNC server is not running."
        fi
        ;;
    *)
        echo "Usage: $0 {start [port]|stop|status}" >&2
        exit 2
        ;;
esac
