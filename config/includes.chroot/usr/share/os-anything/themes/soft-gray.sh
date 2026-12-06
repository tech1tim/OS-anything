#!/bin/sh
# OS-anything soft gray theme preset. Lighter than Classic, less stark.
USER_CONFIG=${1:-"${HOME:-}/.config"}
mkdir -p "$USER_CONFIG/openbox" "$USER_CONFIG/tint2" "$HOME/.themes/OSA-SoftGray/openbox-3"

cat > "$HOME/.themes/OSA-SoftGray/openbox-3/themerc" <<'EOF'
window.active.title.bg: Solid Flat
window.active.title.bg.color: #d0d0d0
window.active.label.text.color: #1a1a1a
window.active.border.color: #555555
window.inactive.title.bg: Solid Flat
window.inactive.title.bg.color: #e0e0e0
window.inactive.label.text.color: #888888
menu.items.bg: Solid Flat
menu.items.bg.color: #f0f0f0
menu.items.text.color: #1a1a1a
menu.items.active.bg: Solid Flat
menu.items.active.bg.color: #cccccc
EOF

cat > "$HOME/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita"
gtk-icon-theme-name="Papirus"
gtk-font-name="Sans 10"
EOF

cat > "$USER_CONFIG/tint2/tint2rc" <<'EOF'
background_color = #e8e8e8 90
border_color = #555555 30
taskbar_active_background_color = #555555 25
EOF

echo "Soft gray theme applied."
