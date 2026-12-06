#!/bin/sh
# OS-anything classic theme preset (black / white / Debian-red).
# This is the default project desktop direction.
USER_CONFIG=${1:-"${HOME:-}/.config"}
mkdir -p "$USER_CONFIG/openbox" "$USER_CONFIG/tint2" "$HOME/.themes/OSA-Classic/openbox-3"

cat > "$HOME/.themes/OSA-Classic/openbox-3/themerc" <<'EOF'
# OS-anything Classic theme
# Black background, white text, Debian-red accents.
window.active.title.bg: Solid Flat
window.active.title.bg.color: #1a1a1a
window.active.label.text.color: #ffffff
window.active.border.color: #d70a53
window.inactive.title.bg: Solid Flat
window.inactive.title.bg.color: #0d0d0d
window.inactive.label.text.color: #888888
menu.title.bg: Solid Flat
menu.title.bg.color: #1a1a1a
menu.title.text.color: #ffffff
menu.items.bg: Solid Flat
menu.items.bg.color: #1a1a1a
menu.items.text.color: #cccccc
menu.items.active.bg: Solid Flat
menu.items.active.bg.color: #d70a53
menu.items.active.text.color: #ffffff
EOF

cat > "$HOME/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Sans 10"
gtk-application-prefer-dark-theme=1
EOF

cat > "$USER_CONFIG/tint2/tint2rc" <<'EOF'
# OS-anything Classic tint2 panel
background_color = #0a0a0a 90
border_color = #d70a53 50
taskbar_active_background_color = #d70a53 30
EOF

echo "Classic theme applied."
