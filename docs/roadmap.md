# OS-anything Roadmap

This is a plan, not a claim that features already work.

A feature is complete only when implemented, tested and documented accurately. The comprehensive features update (Stage 13) is **implemented and documented** but not yet **tested** in a booted i386 desktop.

## Stage 1 — Foundation
- [x] Define Debian-based 32-bit x86 target and Debian support constraint.
- [x] Establish classic black/white/Debian-red visual direction.
- [x] Add architecture, website and guide manuscript.
- [x] Define C/Rust/shell performance policy.
- [ ] Confirm reproducible build environment.

## Stage 2 — Minimal Debian base
- [x] Add Debian 12 Bookworm i386 live-build configuration and package lists.
- [x] Build the first Debian Bookworm i386 live image.
- [ ] Verify legacy BIOS boot from the ISO bootloader.
- [ ] Test installer, partitioning, GRUB and recovery.
- [ ] Measure idle RAM, boot time and disk footprint.

## Stage 3 — Performance-first desktop
- [x] Define the lightweight X.Org/Openbox/Tint2/PCManFM/LXTerminal package list.
- [x] Configure no compositor, disable GTK animations, and set lightweight desktop autostart defaults.
- [x] Add a minimal Openbox autostart, Tint2 panel, desktop menu and LightDM session defaults.
- [x] Add Obconf and LXAppearance for basic user customization.
- [x] Apply near-black panel styling with Debian-red active-task accents.
- [x] Add GVfs and UDisks integration for removable-drive management in the file manager.
- [ ] Audit startup services and duplicate daemons.
- [ ] Test on low-RAM physical hardware.

## Stage 4 — Native utilities
- [x] Add initial C hardware information utility source.
- [x] Add Rust architecture/report utility source.
- [x] Add shell-based read-only performance snapshot.
- [x] Add read-only system/hardware report and interactive administrator-only update helper.
- [x] Add optional Synaptic software manager launcher and separate optional package profile.
- [x] Add desktop launchers for software manager, system report and package updates.
- [x] Start NetworkManager tray and lightweight PolicyKit authentication agent.
- [x] Add a read-only PAE and hardware suitability check.
- [ ] Cross-build all binaries for supported i386.
- [ ] Add compilation and runtime tests.

## Stage 5 — Applications and OS utilities
- [x] Add opt-in web, office, media, development and audio package profiles.
- [x] Add a settings centre, home-directory backup helper and read-only recovery diagnostics.
- [x] Add a helper to enable optional profiles without editing package lists manually.
- [ ] Resolve all complete profiles in live-build and test the installed applications.
- [x] Resolve the default image and all optional package profiles against Bookworm i386 repositories (runtime installation remains untested).

## Stage 6 — Installer and release
- [x] Document the Debian Installer live integration request and safe installation procedure.
- [x] Add release prerequisite checks and static project tests.
- [x] Add checksum, release metadata and package-input manifest generator.
- [x] Add release notes template and hardware compatibility matrix.
- [x] Add GitHub Actions static quality workflow.
- [x] Build the ISO and verify the Debian Installer launcher package is present in the live filesystem.
- [x] Add an explicit Install OS-anything entry to the Openbox menu and extend ISO inspection to check its executable and desktop entry.
- [ ] Launch the installer and verify a complete installation to a disposable virtual disk.
- [ ] Test legacy BIOS boot, installed-system boot and GRUB on physical hardware.
- [ ] Complete reproducible build, package resolution and release smoke tests.
- [ ] Publish verified hardware compatibility results.

## Stage 7 — Website and manual
- [x] Expand the user manual into 62 practical chapters across four parts.
- [x] Add a dedicated documentation page and companion technical references.
- [x] Add conceptual system, installation-safety and profile-flow diagrams.
- [x] Expand website explanations of desktop, utilities, hardware limits and release status.
- [x] Typeset the 62-chapter manual as a PDF and verify the actual page count (63 A4 pages in the latest successful CI export).
- [ ] Capture genuine screenshots from a built and tested ISO; do not use mock screenshots.
- [x] Publish documentation and support links; publish download pages only after a real release exists.

## Stage 8 — Integration and quality
- [x] Synchronize the main and mirrored desktop package lists.
- [x] Add a hardware suitability report that clearly identifies the PAE requirement.
- [x] Align website, documentation and desktop accent colours with the black/white/Debian-red identity.
- [x] Expand automated integration tests and run them successfully in CI.
- [x] Build the first complete i386 ISO and structurally inspect its contents.
- [ ] Boot-test the ISO and graphical desktop.

## Stage 9 — Build preparation and compatibility
- [x] Add removable-drive integration packages for PCManFM.
- [x] Include WPA supplicant and rfkill for basic Wi-Fi support and radio diagnostics (firmware-dependent).
- [x] Add an opt-in PipeWire audio profile.
- [x] Document the Debian 12 build-host and i386 cross-build caveats.
- [x] Strengthen preflight checks for debootstrap, xorriso, squashfs-tools and i386 host configuration.
- [x] Add package-list validation and required base/desktop package checks.
- [x] Resolve the default image and every optional profile against signed Bookworm i386 repositories in CI.
- [x] Build the first Debian Bookworm i386 hybrid ISO in GitHub Actions.
- [x] Structurally inspect ISO9660, El Torito metadata, live kernel/initramfs/squashfs, installer launcher package and Stage 11 Control Centre files.
- [ ] Boot-test the ISO bootloader, live desktop and installer.
- [ ] Record tested RAM requirements and physical hardware results.

## Stage 10 — First complete OS integration
- [x] Add the Debian Installer desktop launcher package alongside the existing live-installer configuration.
- [x] Expose the installer launcher in the Openbox application menu with privilege elevation.
- [x] Add an isolated APT resolver for the default package set and every optional profile, targeting Bookworm i386.
- [x] Keep package-resolution checks isolated from the build host's APT sources, package database and installed packages.
- [x] Run package-resolution validation as part of GitHub Actions and before a local ISO build.
- [x] Add a dedicated ISO inspection script and a one-time Debian 12 build workflow.
- [x] Confirm the isolated resolver succeeds in CI with Debian archive signature verification enabled.
- [x] Inspect the generated ISO for live-system and installer launcher components after a real build.
- [x] Verify the installer initrd exists at `install/gtk/initrd.gz` or `install/initrd.gz`, as required by Debian's live installer launcher.
- [x] Boot the live kernel/initramfs in QEMU TCG and verify LightDM starts (105 seconds in the latest run).
- [ ] Boot-test the ISO bootloader and installer in a BIOS virtual machine.
- [ ] Test installation to a disposable virtual disk and boot the installed system.

## Stage 11 — Control Centre and Settings
- [x] Replace the small settings menu with a central Control Centre covering desktop, display, input, network, audio and maintenance tools.
- [x] Add a dialog-based menu with a plain terminal fallback.
- [x] Add settings for appearance, Openbox, wallpaper, Tint2, shortcuts and startup applications.
- [x] Detect optional display, input and software-management tools before launching them.
- [x] Add a Super+I keyboard shortcut and a named desktop application entry.
- [x] Document every Control Centre category and its safety boundaries.
- [x] Add static tests for menu entries, launchers, audio fallback, keyboard shortcuts and package-list synchronization (latest CI: 70 checks passed, 0 failures; 22 package-list checks passed).
- [x] Verify the Control Centre launcher, script, desktop entry, Openbox menu and Super+I shortcut are included in the built ISO.
- [ ] Test Control Centre interactively in the booted i386 live desktop.

## Stage 12 — Virtual boot and installer validation
- [x] Add a QEMU TCG live-kernel/initramfs smoke-test script.
- [x] Add a QEMU legacy-BIOS boot-menu screenshot and OCR smoke-test script.
- [x] Integrate the QEMU test into the ISO build workflow after structural inspection.
- [x] Confirm the QEMU TCG test passes against the latest ISO and LightDM starts (run 47111880589; approximately 105 seconds).
- [ ] Exercise the actual ISO bootloader and BIOS menu in a VM.
- [ ] Test the Debian Installer on a disposable virtual disk and boot the installed system.
- [ ] Capture genuine screenshots and test the graphical Control Centre.

## Stage 13 — Comprehensive features update (implemented, not yet tested)

All 48 features below are **implemented** (code and documentation in the repository) and **indexed** in the README, user-guide and Control Centre. They are NOT yet **tested** in a booted i386 desktop. A feature is marked [x] only when the code exists and is documented; the testing items remain [ ].

### Core OS features
- [x] zram compressed swap (default-on systemd service, 50% of RAM capped at 2 GiB, LZ4).
- [x] Live USB persistence helper (casper-rw partition setup script + documentation).
- [x] Low-RAM boot profile (masks non-essential systemd services below 512 MiB).
- [x] btrfs snapshot helper (rotating 5-snapshot history, pre-upgrade snapshots).
- [x] First-boot hardware probe (autostart .desktop entry, suggests the right optional profile).
- [x] Non-PAE CPU exclusion documentation (full list of excluded and supported processors).

### Update features
- [x] Unattended security-only upgrades config (off by default, Debian Bookworm security only).
- [x] Update notifier (daily timer, writes status file for Tint2 tray icon).
- [x] Safe-upgrade wrapper (btrfs snapshot + post-boot smoke test).
- [x] Offline update workflow (bundle script on modern machine, apply script on old machine).
- [x] APT hold list (pins kernel, firmware, X stack, desktop packages to known-good versions).

### Security features
- [x] Security status (debsecan wrapper reporting unpatched CVEs by severity).
- [x] AppArmor defaults (curated profiles for os-anything-info and os-anything-backup).
- [x] ufw firewall front-end (deny incoming, allow outgoing, SSH/Samba/VNC toggles).
- [x] USBGuard front-end (blocks new USB devices by default until approved).
- [x] LUKS-encrypted /home installer preseed snippet.
- [x] ISO signature verification tool (SHA-256 + GPG).

### Apps and profiles
- [x] Education profile (GCompris, TuxPaint, Stellarium, GeoGebra).
- [x] Accessibility profile (Orca, Onboard, high-contrast themes).
- [x] Print-scan profile (CUPS, Simple-scan, HPLIP).
- [x] Dial-up / modem profile (wvdial, pppconfig, minicom).
- [x] Flatpak + Flathub opt-in profile.
- [x] Legacy Wi-Fi firmware profile (Intel, Ralink, Realtek, Broadcom, Atheros).
- [x] Default image tidy-up (galculator, gnome-screenshot, file-roller, evince, xfce4-notifyd, xfce4-power-manager, xarchiver).

### Desktop design
- [x] Theme picker with 4 presets (Classic, Soft gray, High contrast, Realme UI 7 inspired).
- [x] Papirus icon theme bundled in the default image.
- [x] rofi keyboard launcher bound to Super+Space.
- [x] Right-click desktop root menu with favorite apps and Settings submenu.
- [x] picom compositor toggle (off by default).
- [x] arandr multi-monitor layout tool.

### Settings (Control Centre expansion)
- [x] Users and groups panel (add/list/delete, passwords, sudo membership).
- [x] Date/time/NTP panel.
- [x] Locale and keyboard layout panel.
- [x] Power management panel (lid close, idle sleep, laptops).
- [x] Display brightness panel (/sys/class/backlight or xbacklight).
- [x] Default applications chooser (xdg-mime wrapper).

### BIOS features
- [x] BIOS inventory tool (dmidecode wrapper).
- [x] Boot repair tool (grub-install wrapper for MBR reinstall).
- [x] USB bootability checker (heuristic based on BIOS date, vendor, USB controller count).
- [x] fwupd check (reports updatable firmware).
- [x] BIOS boot menu cheat sheet (printable reference for all major vendors).
- [x] CMOS reset guide (jumper, battery, password backdoor, software methods).

### Miscellaneous features
- [x] Samba share front-end (one-click LAN file sharing).
- [x] VNC remote help (one-time-password x11vnc server).
- [x] Kiosk session (separate Openbox session with only approved apps).
- [x] Migration assistant (copies user data from Windows/Linux partitions).
- [x] Battery health report (upower wrapper with Good/Fair/Poor/Bad verdict).
- [x] Disk health monitor (smartmontools with daily/weekly tests and notifications).
- [x] Old Wi-Fi firmware loader (detects chipset and installs matching non-free firmware).

### Control Centre menu expansion
- [x] Expand the Control Centre from 17 to 41 entries organized into 7 groups (Desktop, System, Settings, Security, BIOS, Sharing, Maintenance).
- [x] Update the fallback text menu and case dispatcher to match.
- [x] Update enable-profile.sh to recognize 6 new profile names.

### Documentation
- [x] README rewritten to document all 30+ utilities, 12 profiles, 41-entry Control Centre, security defaults, and 9 new feature guides.
- [x] User-guide index updated with links to all new feature guides.
- [x] Control Centre guide rewritten to describe the 41-entry menu.
- [x] 9 new feature guides added (optional-profiles, desktop-customization, security-hardening, live-usb-persistence, offline-updates, non-pae-exclusion, bios-boot-cheatsheet, cmos-reset-guide, firmware-loader).

### Remaining testing (not yet done)
- [ ] Boot the ISO with all new packages and verify the desktop starts.
- [ ] Test each new Control Centre entry interactively.
- [ ] Verify zram swap activates on boot.
- [ ] Verify the first-boot hardware probe runs and suggests the right profile.
- [ ] Verify AppArmor profiles load without breaking the utilities.
- [ ] Verify USBGuard does not block the keyboard and mouse at boot.
- [ ] Verify the offline update bundle workflow on a real i386 machine.
- [ ] Verify the firmware loader installs the right package for at least one old Wi-Fi chipset.
- [ ] Verify the theme picker applies all 4 presets correctly.
- [ ] Verify the kiosk session appears in LightDM and restricts the app set.
- [ ] Verify the migration assistant copies files from a real Windows partition.
- [ ] Verify the BIOS inventory tool reports correctly on at least one real old motherboard.

A feature is complete only when implemented, tested and documented accurately.
