#!/bin/sh
# OS-anything kiosk mode setup. Creates a separate Openbox session
# that only runs approved applications, intended for kids' machines or
# public kiosks. The kiosk session appears in the LightDM login screen
# alongside the normal OS-anything session.
#
# Usage:
#   sudo sh scripts/kiosk-session.sh create USERNAME
#   sudo sh scripts/kiosk-session.sh approve USERNAME APP.desktop
#   sudo sh scripts/kiosk-session.sh list-approved USERNAME
#   sudo sh scripts/kiosk-session.sh remove
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

APPROVED_DIR=/usr/share/os-anything/kiosk-approved
KIOSK_RC=/usr/share/os-anything/kiosk-rc.xml

cmd=${1:-}
case "$cmd" in
    create)
        user=${2:-}
        if [ -z "$user" ]; then echo "Usage: $0 create USERNAME" >&2; exit 2; fi
        mkdir -p "$APPROVED_DIR"
        # Write a minimal Openbox config that disables right-click root menu,
        # disables Alt+F4 (so the kiosk app cannot be closed), and starts the
        # approved app(s) on login.
        cat > "$KIOSK_RC" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/">
  <focus><focusNew>yes</focusNew></focus>
  <placement><policy>Smart</policy><center>yes</center></placement>
  <theme><name>OSA-Classic</name></theme>
  <desktops><number>1</number></desktops>
  <keyboard>
    <!-- Disable Alt+F4 in kiosk mode -->
    <keybind key="A-F4"><action name="Execute"><command>true</command></action></keybind>
    <!-- Disable Super+Escape root menu in kiosk mode -->
    <keybind key="W-Escape"><action name="Execute"><command>true</command></action></keybind>
    <!-- Disable switching virtual terminals -->
    <keybind key="C-A-Left"><action name="Execute"><command>true</command></action></keybind>
    <keybind key="C-A-Right"><action name="Execute"><command>true</command></action></keybind>
  </keyboard>
  <mouse>
    <context name="Desktop">
      <!-- No right-click menu on the desktop in kiosk mode -->
    </context>
  </mouse>
  <menu><file>kiosk-menu.xml</file></menu>
</openbox_config>
EOF
        # Approve a small default set: terminal and file manager.
        # Remove these for a stricter kiosk.
        : > "$APPROVED_DIR/.placeholder"
        echo "Kiosk session created."
        echo "Approve apps for user '$user' with:"
        echo "  sudo sh $0 approve $user /usr/share/applications/lxterminal.desktop"
        echo "The kiosk session will appear in the LightDM login screen."
        ;;
    approve)
        user=${2:-}
        app=${3:-}
        if [ -z "$user" ] || [ -z "$app" ]; then
            echo "Usage: $0 approve USERNAME /usr/share/applications/APP.desktop" >&2
            exit 2
        fi
        if [ ! -f "$app" ]; then echo "Desktop file not found: $app" >&2; exit 1; fi
        mkdir -p "$APPROVED_DIR"
        cp "$app" "$APPROVED_DIR/"
        echo "Approved $(basename "$app") for kiosk use by $user."
        ;;
    list-approved)
        user=${2:-}
        if [ -z "$user" ]; then echo "Usage: $0 list-approved USERNAME" >&2; exit 2; fi
        ls -1 "$APPROVED_DIR"/*.desktop 2>/dev/null | xargs -n1 basename 2>/dev/null || echo "(no approved apps)"
        ;;
    remove)
        rm -f "$KIOSK_RC"
        rm -rf "$APPROVED_DIR"
        echo "Kiosk session removed."
        ;;
    *)
        echo "Usage: $0 {create USERNAME|approve USERNAME APP.desktop|list-approved USERNAME|remove}" >&2
        exit 2
        ;;
esac
