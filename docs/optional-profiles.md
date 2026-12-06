# Optional profiles

OS-anything keeps the default image small. Heavier application groups are
split into **optional profiles** that you enable before building the ISO.
Each profile is a single .list.chroot file in profiles/; enabling it
copies the file into config/package-lists/ so live-build picks it up.

## Available profiles

| Profile | Packages | When to enable |
| --- | --- | --- |
| optional-tools | Extra administration utilities | Always, on a maintenance USB |
| web | Firefox ESR | If you need a web browser |
| office | LibreOffice | If you need document editing |
| media | Media playback (mpv, vlc) | If you need video/audio playback |
| development | gcc, make, git, etc. | For developers |
| audio | PipeWire, Pavucontrol | For modern audio stack |
| education | GCompris, TuxPaint, Stellarium, GeoGebra | For schools and kids' machines |
| accessibility | Orca, Onboard, high-contrast themes | For users with visual or motor impairments |
| print-scan | CUPS, Simple-scan, HPLIP | If you have a USB or network printer |
| dialup | wvdial, pppconfig, minicom | For dial-up / modem connections |
| flatpak | Flatpak + Flathub + GNOME Software | To get modern app versions on old i386 Debian 12 |
| legacy-firmware | Non-free Wi-Fi firmware | If your Wi-Fi card needs non-free firmware |

## Enabling a profile

From a complete source checkout:

    sh scripts/enable-profile.sh education
    sh scripts/enable-profile.sh accessibility

You can enable multiple profiles; each one copies its .list.chroot file
into config/package-lists/. Then rebuild the ISO:

    sh scripts/build-live-iso.sh

## Disabling a profile

Remove the copied file:

    rm config/package-lists/education.list.chroot

Then rebuild.

## Overwriting an already-enabled profile

Use --force:

    sh scripts/enable-profile.sh audio --force

## Flatpak post-install step

The flatpak profile adds Flatpak but does not add the Flathub remote
automatically (it requires network access at build time). After installing
OS-anything with the flatpak profile enabled, run once:

    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

Then install apps with:

    flatpak install flathub org.mozilla.firefox

## Legacy firmware notes

The legacy-firmware profile adds non-free firmware for these chipsets:

- Intel PRO/Wireless 2200BG / 2915ABG (ipw2200)
- Intel PRO/Wireless 3945ABG (ipw3945)
- Ralink RT2500 / RT61 / RT73
- Realtek RTL8188 / RTL8192
- Broadcom BCM43xx (b43 / wl)
- Atheros AR5001 / AR9285 (often free via ath5k / ath9k)

If you do not know which chipset you have, the first-boot hardware probe
will suggest the right profile automatically.

## Suggested profile combinations

- Old laptop for browsing: web + legacy-firmware
- School workstation: web + office + education + accessibility
- Home media PC: web + media + audio
- Repair-shop bench: optional-tools + print-scan + legacy-firmware
- Developer on old iron: development + web + flatpak

## What is in the default image (no profiles)

A minimum useful desktop: Openbox, Tint2, PCManFM, LXTerminal, Mousepad,
LightDM, NetworkManager, AlsaUtils, Obconf, LXAppearance, GVfs, UDisks2,
galculator, gnome-screenshot, file-roller, evince, xfce4-notifyd,
xfce4-power-manager. Plus the OS-anything utilities (system report,
hardware check, Control Centre, update helper, backup, recovery).

See config/package-lists/base.list.chroot and
config/package-lists/desktop.list.chroot for the exact lists.
