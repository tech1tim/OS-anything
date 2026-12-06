# OS-anything Control Centre

The Control Centre is the central settings and maintenance menu for the Openbox desktop. It is a small shell program rather than a large desktop environment. Open it from the application menu, the OS-anything Control Centre application entry, or **Super + I**.

The menu has **41 entries** organized into seven groups: Desktop, System, Settings, Security, BIOS, Sharing, and Maintenance. Optional tools are checked before launch so missing packages produce a clear message rather than a broken menu.

## Menu interface
The default image includes the small Debian dialog package for a keyboard-navigable text interface. If dialog is unavailable, the program falls back to a plain numbered terminal menu. This keeps the Control Centre usable without an additional menu library.

## Desktop group
- **Appearance and GTK themes:** opens LXAppearance when installed.
- **Window manager:** opens Obconf for Openbox themes and behavior.
- **Display and resolution:** opens arandr for multi-monitor layout (replaces the previous LXRandR entry).
- **Keyboard and mouse:** opens optional LXInput.
- **Desktop and wallpaper:** opens PCManFM desktop preferences.
- **Panel appearance:** opens the current user's Tint2 configuration in Mousepad.
- **Keyboard shortcuts:** opens the current user's Openbox rc.xml configuration.
- **Startup applications:** opens the current user's Openbox autostart file.
- **Theme picker:** applies one of four curated desktop presets: Classic (black/white/Debian-red), Soft gray, High contrast, or Realme UI 7 inspired (light, vibrant violet-pink-orange accents). Each preset writes a coordinated Openbox theme, GTK rc, and Tint2 panel config.
- **Compositor toggle:** starts or stops picom (the lightweight X compositor) and remembers the choice for next login. Off by default per project goals; enable for drop shadows and transparency when the GPU supports it.

Configuration editors operate on the current user's files under ~/.config. Make a backup before manual edits. Invalid Openbox XML or Tint2 syntax can affect the next desktop session.

## System group
- **Network connections:** opens NetworkManager's connection editor.
- **Audio mixer:** opens Pavucontrol when the optional audio profile is installed; otherwise it falls back to ALSA's terminal mixer.
- **System information:** runs the read-only system report.
- **Hardware compatibility:** runs the read-only architecture, PAE, memory and root-space check.
- **Software manager:** opens GNOME Software or Synaptic only when the optional profile is installed.
- **System updates:** requests administrator authentication and starts the existing interactive APT update helper.
- **Safe upgrade:** wraps apt upgrade with a btrfs snapshot (if available) and a post-boot smoke test that verifies systemd, LightDM, networking and dpkg consistency. If the smoke test fails, boot the pre-upgrade snapshot from GRUB.
- **Home backup:** runs the home-directory archive helper as the logged-in user. Archives are not encrypted.
- **Recovery diagnostics:** prints read-only filesystem, block-device, systemd, journal and network information.

## Settings group
- **Users and groups:** add/list/delete users, change passwords, promote/demote sudo group membership. Wraps adduser, passwd and gpasswd.
- **Date, time and NTP:** toggle NTP, set timezone, set manual date/time via timedatectl.
- **Locale and keyboard layout:** set system locale, virtual console keymap, X11 keyboard layout and variant via localectl.
- **Power management (laptops):** open XFCE power manager settings, set lid close action and idle sleep timeouts via systemd-logind config.
- **Display brightness (laptops):** set display brightness using /sys/class/backlight (preferred) or xbacklight (fallback).
- **Default applications:** pick default browser, terminal, file manager, image viewer, text editor, PDF viewer via xdg-mime.

## Security group
- **Security status:** runs debsecan and reports unpatched CVEs in installed packages, sorted by severity, with remotely-exploitable and high-urgency counts.
- **Firewall:** ufw wrapper with sane defaults (deny incoming, allow outgoing) and toggles for SSH, Samba and VNC.
- **USB device guard:** USBGuard wrapper that blocks new USB devices by default until approved. Lists pending devices, allows or blocks them, and toggles the daemon.

Unattended security upgrades are off by default. Enable them by editing `/etc/apt/apt.conf.d/50osanything-security` and starting the `unattended-upgrades` service. See [the security hardening guide](security-hardening.md).

## BIOS group
- **BIOS inventory:** dmidecode wrapper reporting BIOS vendor, version, date, BIOS-vs-UEFI mode, Secure Boot status, current boot order, and USB boot support.
- **Boot repair:** reinstalls GRUB to the MBR of a specified disk. Critical for dual-boot machines where Windows or another distro clobbered the bootloader.

The BIOS group also includes the USB bootability checker and the fwupd device check, accessible via the BIOS inventory script. See [the BIOS boot menu cheat sheet](bios-boot-cheatsheet.md) and [the CMOS reset guide](cmos-reset-guide.md).

## Sharing group
- **Samba file sharing:** one-click LAN file sharing. Share a folder read-only or read-write, with optional guest access. Lists existing shares and removes them.
- **Remote help (VNC):** starts a one-time-password VNC server with x11vnc. Generates a 6-digit pass, prints IP+port+pass for phone support, stops cleanly when done.

## Maintenance group
- **Offline update via USB:** applies a bundle of .deb files downloaded on another machine. Critical for old machines with no working internet.
- **ISO signature verification:** confirms a downloaded ISO matches a known SHA-256 checksum and (if available) the project's GPG signature.
- **Old Wi-Fi firmware loader:** detects common old Wi-Fi chipsets (Intel 2200BG/3945/4965, Ralink, Realtek, Broadcom, Atheros) and installs the matching non-free firmware package.
- **Disk health (SMART):** runs smartctl on each disk, reports overall health and failed attributes, offers to run a short test. Daily short test and weekly long test run automatically via smartd.
- **Battery health:** upower wrapper comparing current capacity to design capacity with a plain-language Good/Fair/Poor/Bad verdict.
- **Migration assistant:** scans for existing Windows or Linux partitions on other disks and copies Documents, Pictures, Music, Videos, Desktop and Downloads into the new user's home.
- **Kiosk mode setup:** creates a separate Openbox session with right-click menu disabled, Alt+F4 disabled, and only approved apps launchable. For kids' machines and public kiosks.
- **btrfs snapshot helper:** creates, lists, rolls back to, and purges rotating 5-snapshot history.
- **Low-RAM profile toggle:** masks non-essential systemd services (avahi, cups, fwupd, ModemManager, etc.) below 512 MiB RAM.

## Installer launcher
The Openbox application menu also contains **Install OS-anything**. It invokes Debian's `debian-installer-launcher` through `su-to-root` so the installer can request administrator privileges. The Debian package is intended for Debian Live systems. The ISO inspection checks the launcher files and verifies that an installer initrd exists at `install/gtk/initrd.gz` or `install/initrd.gz`, the paths used by Debian's live launcher. The live kernel and installer kernel must also be compatible. Launching the installer and completing an installation are still unverified. Do not proceed with partitioning unless you have a verified backup and have identified a disposable target disk.

## Keyboard shortcuts reference

| Shortcut | Action |
| --- | --- |
| Super + Enter | Terminal |
| Super + E | File manager |
| Super + I | OS-anything Control Centre |
| Super + Escape | Openbox root menu |
| Super + Space | rofi application launcher |
| Super + L | Lock screen |
| Super + D | Toggle show desktop |
| Alt + F4 | Close focused window |
| Alt + Tab | Next window |
| Alt + Shift + Tab | Previous window |
| Ctrl + Alt + Left / Right | Switch workspace |
| Right-click desktop | Openbox root menu |

## Optional components
LXInput is in the optional administration package profile. Pavucontrol is in the optional audio profile. GNOME Software or Synaptic is in the optional administration or flatpak profile. Picom, rofi, arandr and Papirus icons are in the default image. The Control Centre checks for each command before starting it and displays an explanation if it is missing.

## Troubleshooting
- If the menu does not open, start os-anything-settings from LXTerminal to see terminal output.
- If a menu option reports that a command is missing, install the corresponding Debian package or enable the relevant optional profile in a custom image build.
- If a graphical utility does not appear, check that the desktop session is running and that the command exists.
- If you edit Openbox configuration, validate the XML before restarting the session. Keep a backup of the original file.
- If a setting requires root and sudo is not installed, the Control Centre displays a clear message instead of failing silently.
- If the safe-upgrade smoke test fails on next boot, boot the pre-upgrade btrfs snapshot from the GRUB menu.

The Control Centre is included in the project source and image configuration. Its static structure is tested by CI; interactive operation still needs testing in a booted i386 desktop.
