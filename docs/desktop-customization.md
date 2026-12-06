# Desktop customization

OS-anything ships a small set of desktop customization tools that keep the
classic Openbox + Tint2 + PCManFM stack flexible without adding a heavy
control panel.

## Theme picker

The Control Centre **Appearance** entry now opens a theme picker that
applies a curated desktop preset. Four presets ship by default:

| Preset | Description |
| --- | --- |
| classic | Black / white / Debian-red. The default project desktop direction. |
| soft-gray | Lighter than Classic, less stark. Good for daytime work. |
| high-contrast | Maximum readability for users with visual impairments. |
| realme-ui7 | Light, vibrant violet-pink-orange accents matching the website redesign. |

Each preset writes a coordinated set of:

- An Openbox theme (`~/.themes/OSA-*/openbox-3/themerc`)
- A GTK 2.0 theme (`~/.gtkrc-2.0`)
- A Tint2 panel config (`~/.config/tint2/tint2rc`)

Run the picker from the Control Centre or directly:

    sh /usr/share/os-anything/scripts/theme-picker.sh

After applying a preset, run:

    openbox --reconfigure

to reload the Openbox theme immediately.

## Icon theme

Papirus is bundled in the default image so app icons look consistent.
To switch to a different icon theme, use **Appearance** in the Control
Centre (which opens LXAppearance).

## Keyboard launcher (rofi)

`Super + Space` opens the rofi application launcher. Type a few letters
to filter installed apps, then press Enter to launch the highlighted one.

This complements the existing `Super + Escape` shortcut, which opens the
Openbox root menu. Use whichever you prefer.

## Right-click desktop root menu

Right-clicking on the desktop background now opens the Openbox root menu.
The menu contains quick access to:

- Terminal, File manager, Web browser, App launcher
- Applications submenu (auto-generated from installed .desktop files)
- Settings submenu (Control Centre, Theme picker, Display layout,
  Compositor toggle, Openbox config, GTK appearance)
- System information, Hardware check
- Reconfigure / Restart Openbox

## Compositor toggle (picom)

By default OS-anything does **not** run a compositor, keeping memory use
low. If you want drop shadows, transparency, and smoother window
animations, enable picom from the Control Centre or directly:

    sh /usr/share/os-anything/scripts/compositor-toggle.sh on
    sh /usr/share/os-anything/scripts/compositor-toggle.sh status
    sh /usr/share/os-anything/scripts/compositor-toggle.sh off

The choice is remembered and applied automatically on next login.

Note: on very old graphics hardware, picom may not work or may slow the
desktop down. Disable it again if you see visual artifacts or slowness.

## Multi-monitor layout (arandr)

The Control Centre **Display** entry now opens arandr, a lightweight
graphical tool for arranging external monitors. Drag displays to match
your physical setup, click Apply, then Layout -> Save to make the
configuration persistent across reboots.

## Default keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Super + Enter | Terminal |
| Super + E | File manager |
| Super + I | OS-anything Control Centre |
| Super + Escape | Openbox root menu |
| Super + Space | rofi app launcher (new) |
| Super + L | Lock screen (new) |
| Super + D | Toggle show desktop |
| Alt + F4 | Close focused window |
| Alt + Tab | Next window |
| Alt + Shift + Tab | Previous window |
| Ctrl + Alt + Left/Right | Switch workspace |

## Editing the configuration directly

The Openbox configuration lives in `~/.config/openbox/rc.xml`.
The root menu lives in `~/.config/openbox/menu.xml`.
The Tint2 panel configuration lives in `~/.config/tint2/tint2rc`.

The Control Centre **Shortcuts** entry opens `rc.xml` in Mousepad for
direct editing. After editing, run:

    openbox --reconfigure

to apply the changes.
