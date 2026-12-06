#!/bin/sh
# OS-anything high-contrast theme preset. Maximum readability for users
# with visual impairments. Black on white with thick borders.
USER_CONFIG=${1:-"${HOME:-}/.config"}
mkdir -p "$USER_CONFIG/openbox" "$USER_CONFIG/tint2" "$HOME/.themes/OSA-HighContrast/openbox-3"

cat > "$HOME/.themes/OSA-HighContrast/openbox-3/themerc" <<'EOF'
window.active.title.bg: Solid Flat
window.active.title.bg.color: #000000
window.active.label.text.color: #ffffff
window.active.border.color: #ffffff
window.active.border.width: 3
window.inactive.title.bg: Solid Flat
window.inactive.title.bg.color: #444444
window.inactive.label.text.color: #ffffff
menu.items.bg: Solid Flat
menu.items.bg.color: #000000
menu.items.text.color: #ffffff
menu.items.active.bg: Solid Flat
menu.items.active.bg.color: #ffffff
menu.items.active.text.color: #000000
EOF

cat > "$HOME/.gtkrc-2.0" <<'EOF'
gtk-theme-name="HighContrast"
gtk-icon-theme-name="HighContrast"
gtk-font-name="Sans 12"
EOF

cat > "$USER_CONFIG/tint2/tint2rc" <<'EOF'
background_color = #000000 100
border_color = #ffffff 100
border_width = 2
taskbar_active_background_color = #ffffff 100
taskbar_active_font_color = #000000 100
EOF

echo "High contrast theme applied."
