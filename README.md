# OS-anything

A lightweight, free and open-source Debian-based Linux distribution project for older computers.

**Status: early development. The i386 ISO has been built and structurally inspected, and its live kernel/initramfs reached LightDM in QEMU. The ISO bootloader, installer, visible desktop and physical hardware remain unverified.**

## Goals
- Target legacy 32-bit x86 (i386) computers first, while documenting CPU and hardware limits.
- Use Debian packages and familiar Linux tools rather than reinventing the kernel.
- Keep the default installation small; offer heavier applications as opt-in profiles.
- Use a classic **black, white and Debian-red** visual identity, with optional theme presets including a Realme UI 7 inspired light variant.
- Prefer a simple Openbox desktop, few background services and no default compositor (picom available as an opt-in toggle).
- Provide useful maintenance tools for system information, settings, backup, read-only recovery diagnostics, BIOS inventory, boot repair, disk health, battery health, and firmware loading.
- Ship security defaults (AppArmor, ufw, USBGuard, auditd, debsecan) that protect old machines in shared spaces without adding measurable RAM cost.
- Support old hardware pragmatically: zram compressed swap, low-RAM boot profile, live USB persistence, btrfs snapshot rollback, offline updates, and non-free Wi-Fi firmware as an opt-in profile.
- Publish source code, a website, a beginner manual and transparent test results.

## Desktop and appearance
The planned desktop uses X.Org, Openbox, Tint2, PCManFM, LXTerminal and Mousepad. The panel uses a near-black background with Debian-red active-window accents. GTK applications use the dark Adwaita theme by default; Openbox and GTK settings can be customized with the included settings tools. GVfs and UDisks are included to support removable-drive access in PCManFM. WPA supplicant and rfkill are included for Wi-Fi authentication and radio-block diagnostics; some adapters still need non-free firmware, which is not bundled in the default image but is available as an opt-in profile and a one-click loader script.

A **theme picker** in the Control Centre applies one of four curated desktop presets: Classic (black/white/Debian-red), Soft gray, High contrast, and Realme UI 7 inspired (light, vibrant violet-pink-orange accents matching the website redesign). A **Papirus icon theme** is bundled for consistent app icons. A **rofi keyboard launcher** is bound to Super+Space. A **picom compositor toggle** lets users enable drop shadows and transparency when the GPU supports it (off by default). **arandr** provides multi-monitor layout.

Default keyboard shortcuts:
- **Super + Enter** — terminal
- **Super + E** — file manager
- **Super + I** — OS-anything Control Centre
- **Super + Escape** — Openbox root menu
- **Super + Space** — rofi application launcher
- **Super + L** — lock screen
- **Super + D** — toggle show desktop
- **Alt + F4** — close the focused window
- **Alt + Tab / Alt + Shift + Tab** — next / previous window
- **Ctrl + Alt + Left / Right** — switch workspace
- Right-click on the desktop background opens the root menu.

The desktop configuration is present in the source tree, but the actual desktop still needs to be tested from a built ISO. See [the desktop customization guide](docs/desktop-customization.md).

## OS-anything Control Centre
The Control Centre is a lightweight terminal-based settings hub. It uses Debian's small dialog menu when available and includes a plain-text fallback. The menu has **41 entries** grouped into:

- **Desktop**: appearance, window manager, display, keyboard/mouse, desktop wallpaper, panel, shortcuts, startup, theme picker, compositor toggle.
- **System**: network, audio, system information, hardware compatibility, software manager, system updates, safe upgrade with snapshot, backup, recovery diagnostics.
- **Settings**: users and groups, date/time/NTP, locale and keyboard layout, power management (laptops), display brightness (laptops), default applications.
- **Security**: security status (debsecan), firewall (ufw), USB device guard (USBGuard).
- **BIOS**: BIOS inventory, boot repair (GRUB reinstall), USB bootability check.
- **Sharing**: Samba file sharing, remote help (VNC).
- **Maintenance**: offline update via USB, ISO signature verification, old Wi-Fi firmware loader, disk health (SMART), battery health, migration assistant, kiosk mode setup, btrfs snapshot helper, low-RAM profile toggle.

Optional tools are checked before launch so missing packages produce a clear message rather than a broken menu. See [the Control Centre guide](docs/control-centre.md).

## Included project utilities
- **System report** — read-only CPU, memory, kernel, uptime and system information.
- **Hardware check** — reports CPU architecture, PAE capability, memory and filesystem space; it does not change hardware or partitions.
- **First-boot hardware probe** — runs once on first login, reports PAE, RAM, Wi-Fi chipset, and suggests the right optional profile.
- **Package resolver** — uses temporary APT state to simulate the default and each optional profile against signed Debian Bookworm i386 repositories without changing the build host.
- **ISO inspector** — checks ISO9660, BIOS boot metadata, live boot files and the installer launcher package inside a built image.
- **ISO signature verifier** — confirms a downloaded ISO matches a known SHA-256 checksum and (if available) the project's GPG signature.
- **Control Centre** — 41-entry central settings hub covering desktop, system, settings, security, BIOS, sharing and maintenance.
- **Install OS-anything** — Openbox menu entry for Debian's live installer launcher.
- **Home backup** — creates and verifies a compressed archive of the user's home directory.
- **Recovery diagnostics** — read-only filesystem, block-device, systemd, journal and network information.
- **Update helper** — runs APT metadata refresh and interactive package upgrades.
- **Safe upgrade** — wraps apt upgrade with a btrfs snapshot and a post-boot smoke test.
- **Update notifier** — daily check for pending upgrades, writes a status file for the Tint2 tray icon.
- **Offline update** — bundle script runs on a modern machine to download i386 packages; apply script installs them on the old machine without network.
- **zram swap** — default-on systemd service, 50% of RAM capped at 2 GiB, LZ4 compression.
- **Low-RAM profile** — masks non-essential systemd services below 512 MiB.
- **btrfs snapshot helper** — rotating 5-snapshot history for rollback before risky actions.
- **Live USB persistence** — adds a casper-rw partition to a USB stick so changes survive reboot.
- **Security status** — debsecan wrapper reporting unpatched CVEs by severity.
- **Firewall helper** — ufw wrapper with sane defaults and SSH/Samba/VNC toggles.
- **USBGuard helper** — blocks new USB devices by default until approved.
- **BIOS inventory** — dmidecode wrapper reporting BIOS vendor, version, mode, boot order.
- **Boot repair** — reinstalls GRUB to the MBR when Windows or another distro clobbered it.
- **USB bootability checker** — heuristic check using BIOS date, vendor and USB controller count.
- **Samba share** — one-click LAN file sharing with read-only/read-write and guest options.
- **VNC remote help** — one-time-password VNC server for phone support.
- **Kiosk session** — separate Openbox session with only approved apps, for kids and public kiosks.
- **Migration assistant** — copies Documents/Pictures/Music/Videos from an existing Windows or Linux partition.
- **Battery health** — upower wrapper with a plain-language Good/Fair/Poor/Bad verdict.
- **SMART monitor** — daily short test, weekly long test, desktop notification on failure.
- **Firmware loader** — detects old Wi-Fi chipsets and installs the matching non-free firmware package.
- **Theme picker** — applies one of four desktop presets (Classic, Soft gray, High contrast, Realme UI 7).
- **Compositor toggle** — starts/stops picom and remembers the choice.
- **Users and groups** — add/list/delete users, change passwords, promote/demote sudo.
- **Date/time/NTP** — toggle NTP, set timezone, set manual time.
- **Locale and keyboard** — set system locale, console keymap, X11 layout and variant.
- **Power management** — lid close action, idle sleep timeouts for laptops.
- **Display brightness** — uses /sys/class/backlight or xbacklight.
- **Default applications** — pick default browser, terminal, file manager, etc.

## Optional profiles

Profiles under `profiles/` are opt-in package bundles. Enable one before building:

    sh scripts/enable-profile.sh audio

Remove the copied `config/package-lists/audio.list.chroot` file to disable it again.

| Profile | Contents |
| --- | --- |
| `optional-tools` | Extra administration utilities |
| `web` | Firefox ESR |
| `office` | LibreOffice |
| `media` | Media playback (mpv, vlc) |
| `development` | gcc, make, git |
| `audio` | PipeWire, Pavucontrol |
| `education` | GCompris, TuxPaint, Stellarium, GeoGebra |
| `accessibility` | Orca, Onboard, high-contrast themes |
| `print-scan` | CUPS, Simple-scan, HPLIP |
| `dialup` | wvdial, pppconfig, minicom |
| `flatpak` | Flatpak + Flathub + GNOME Software |
| `legacy-firmware` | Non-free Wi-Fi firmware for old chipsets |

See [the optional profiles reference](docs/optional-profiles.md) for suggested combinations and the Flatpak post-install step.

## Security defaults

The default image ships a small set of security tools that protect old machines in shared spaces (libraries, schools, repair shops) without adding measurable RAM cost:

- **AppArmor** enabled at boot with curated profiles for OS-anything utilities.
- **ufw** firewall with deny-incoming / allow-outgoing defaults.
- **USBGuard** blocks new USB devices by default until approved.
- **auditd** logs sudo/su and AppArmor denials.
- **debsecan** reports unpatched CVEs in installed packages.
- **APT hold list** pins kernel, firmware, X stack and desktop packages to known-good versions.
- **smartmontools** runs daily SMART disk health checks.

Unattended security upgrades are **off** by default; enable them via the Control Centre. Disk encryption is available via the LUKS installer preseed snippet. See [the security hardening guide](docs/security-hardening.md).

## Debian and i386 constraint
Debian 13 no longer provides the regular kernel and installer path needed for 32-bit-only i386 PCs. The initial legacy edition is configured for Debian 12 Bookworm i386 with the `686-pae` kernel flavour. **A PAE-capable CPU is required.** Some very old 32-bit processors are therefore not supported by this configuration. See [the non-PAE exclusion guide](docs/non-pae-exclusion.md) for the full list of excluded and supported CPUs.

The project still needs a security-maintenance and migration plan for its Debian 12 base. No OS can guarantee perfect operation on every computer; graphics, wireless, sound and other hardware require testing.

## Repository layout
- `src/` — small C utilities
- `rust/` — optional standalone Rust tools
- `scripts/` — POSIX shell build, test and maintenance helpers (40+ scripts)
- `profiles/` — opt-in package bundles (12 profiles)
- `config/` — live-build package lists and desktop configuration
- `config/includes.chroot/` — systemd units, AppArmor profiles, Openbox/Tint2 config, USBGuard config, smartd config, kiosk session
- `config/includes.installer/` — Debian Installer preseed snippets (LUKS encryption)
- `docs/` — architecture, roadmap, compatibility, security, BIOS, desktop customization, release notes
- `docs/manual/` — four parts of the 62-chapter user manual
- `website/` — project website and documentation portal

## Testing and release status
The Debian Bookworm i386 hybrid ISO was built successfully and passed structural inspection. Its extracted live kernel/initramfs then passed a QEMU TCG smoke test: systemd reached LightDM after approximately 105 seconds with 2 GiB virtual RAM and a PAE-capable virtual CPU. [Download the temporary ISO artifact and view its build evidence](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589/artifacts/15723127861); artifact retention is 14 days. SHA-256: `773ed998b1d89121665f37b504cb9b44665b7cab2659dbd03ebdaaebe197e847`. This does not verify the ISO bootloader, visible graphical session, installer, installed-system boot or physical hardware.

Static checks validate shell syntax, XML, desktop-entry metadata, launcher paths, package-list syntax, Control Centre menu entries and selected read-only utilities. Package resolution checks the default image and optional profiles against signed Debian Bookworm i386 repositories. They cannot prove graphics, networking, installer operation or physical hardware compatibility.

Do not install this development image on a computer containing important data. A release requires BIOS and live-session boot tests, installer and installed-system tests, package manifest, checksum and documented hardware results.

## Documentation and links

### User manual
- [User manual index](docs/user-guide.md)
- [Download the 60+ page manual PDF (latest workflow artifact)](https://github.com/idealnoerazvitie-star/OS-anything/actions/workflows/manual-pdf.yml)
- [Control Centre guide](docs/control-centre.md)
- [Build environment and package validation](docs/build-environment.md)

### New feature guides
- [Optional profiles reference](docs/optional-profiles.md)
- [Desktop customization (theme picker, rofi, picom, arandr)](docs/desktop-customization.md)
- [Security hardening (AppArmor, ufw, USBGuard, debsecan)](docs/security-hardening.md)
- [Live USB persistence](docs/live-usb-persistence.md)
- [Offline updates via USB](docs/offline-updates.md)
- [Non-PAE CPU exclusion list](docs/non-pae-exclusion.md)
- [BIOS boot menu cheat sheet](docs/bios-boot-cheatsheet.md)
- [CMOS reset guide](docs/cmos-reset-guide.md)
- [Legacy Wi-Fi firmware loader](docs/firmware-loader.md)

### Project references
- [Architecture](docs/architecture.md)
- [Development roadmap](docs/roadmap.md)
- [Performance policy](docs/performance.md)
- [Hardware compatibility](docs/hardware-compatibility.md)
- [Release checklist](docs/release-checklist.md)
- [Development ISO build record](docs/releases/2026-12-03-development-build.md)

### Online
- [Website](https://idealnoerazvitie-star.github.io/OS-anything/)
- [Documentation portal](website/docs.html)

Project-created code and documentation are intended for GPL-3.0-or-later unless stated otherwise. Third-party packages retain their own licences.
