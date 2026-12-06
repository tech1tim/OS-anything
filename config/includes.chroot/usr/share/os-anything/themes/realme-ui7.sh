#!/bin/sh
# OS-anything Realme UI 7 inspired theme preset. Light, vibrant gradient
# accents (violet -> pink -> orange), pill-shaped geometry. This preset
# mirrors the website redesign so the desktop and the documentation portal
# feel connected.
USER_CONFIG=${1:-"${HOME:-}/.config"}
mkdir -p "$USER_CONFIG/openbox" "$USER_CONFIG/tint2" "$HOME/.themes/OSA-RealmeUI7/openbox-3"

cat > "$HOME/.themes/OSA-RealmeUI7/openbox-3/themerc" <<'EOF'
# OS-anything Realme UI 7 inspired theme
# Light surface with vibrant violet-pink-orange accents.
window.active.title.bg: Solid Flat
window.active.title.bg.color: #f4f6fb
window.active.label.text.color: #15151f
window.active.border.color: #7c4dff
window.active.border.width: 2
window.inactive.title.bg: Solid Flat
window.inactive.title.bg.color: #eef1f8
window.inactive.label.text.color: #6b7185
menu.items.bg: Solid Flat
menu.items.bg.color: #ffffff
menu.items.text.color: #15151f
menu.items.active.bg: Solid Flat
menu.items.active.bg.color: #7c4dff
menu.items.active.text.color: #ffffff
EOF

cat > "$HOME/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita"
gtk-icon-theme-name="Papirus-Light"
gtk-font-name="Roboto Flex 10"
gtk-application-prefer-dark-theme=0
EOF

cat > "$USER_CONFIG/tint2/tint2rc" <<'EOF'
# Realme UI 7 inspired panel: translucent white with violet active accent.
background_color = #ffffff 70
border_color = #7c4dff 30
border_width = 1
rounded = 12
taskbar_active_background_color = #7c4dff 18
taskbar_active_font_color = #15151f 100
EOF

echo "Realme UI 7 inspired theme applied."
