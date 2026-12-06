# Legacy Wi-Fi firmware loader

The default OS-anything image does **not** bundle non-free Wi-Fi
firmware. This keeps the default image fully free software. Many old
Wi-Fi chipsets need non-free firmware to function; this guide explains
how to install it on an already-running OS-anything system, or how to
build it into the ISO from the start.

## Two ways to get the firmware

### Option 1: Enable the legacy-firmware profile before building

If you are building the ISO yourself, enable the legacy-firmware
profile before running `sh scripts/build-live-iso.sh`:

    sh scripts/enable-profile.sh legacy-firmware

This copies `profiles/legacy-firmware.list.chroot` into
`config/package-lists/`, and live-build bundles every firmware package
listed below into the resulting ISO. This is the recommended approach
if you know you will need non-free firmware.

### Option 2: Install on an already-running system

If you are already running OS-anything and your Wi-Fi does not work,
run the firmware loader from the Control Centre **Firmware loader**
entry, or directly:

    sudo sh /usr/share/os-anything/scripts/firmware-loader.sh

The script:

1. Scans PCI and USB buses for Wi-Fi adapters.
2. Matches the detected chipset against a known list.
3. Offers to enable the `non-free` and `non-free-firmware` components
   in `/etc/apt/sources.list`.
4. Installs the matching `firmware-*` package(s) with apt.
5. Reminds you to reload the kernel driver.

## Supported chipsets

| Chipset | Firmware package | Driver |
| --- | --- | --- |
| Intel PRO/Wireless 2200BG / 2915ABG | `firmware-ipw2x00` | `ipw2200` |
| Intel PRO/Wireless 3945ABG | `firmware-iwlwifi` | `iwl3945` |
| Intel PRO/Wireless 4965AGN | `firmware-iwlwifi` | `iwl4965` |
| Intel Wireless-N 1000 / 5100 / 5300 / 6200 | `firmware-iwlwifi` | `iwlwifi` |
| Ralink RT2500 / RT61 / RT73 / RT2800 / RT3090 / RT5390 | `firmware-ralink` | `rt2500pci` / `rt73usb` / `rt2800pci` |
| Realtek RTL8188 / RTL8192 / RTL8723 / RTL8821 | `firmware-realtek` | `r8188eu` / `rtl8xxxu` |
| Broadcom BCM43xx (4311 / 4312 / 4313 / 4321 / 4322) | `firmware-b43-installer` | `b43` |
| Broadcom BCM4301 / BCM4303 / BCM4306 / BCM4309 (legacy) | `firmware-b43legacy-installer` | `b43legacy` |
| Atheros AR5001 / AR5005 / AR5211 / AR5212 / AR2425 | (often none — free driver) | `ath5k` |
| Atheros AR9285 / AR9287 / AR9300 | (often none — free driver) | `ath9k` |

## If the loader does not find your chipset

The script matches a curated list of common old chipsets. If yours is
not on the list:

1. Find the chipset with `lspci -nn | grep -i net` (PCI) or
   `lsusb` (USB).
2. Look up the chipset on the Debian wiki:
   https://wiki.debian.org/WiFi
3. Install the matching `firmware-*` package manually.

## Verifying that firmware is loaded

After installing and reloading the driver:

    dmesg | grep -iE 'wifi|wlan|firmware'
    ip link

The `ip link` output should show a `wlan0` (or `wlp*`) interface.

## Free firmware note

A small set of Wi-Fi chipsets work with **free** firmware from the
`firmware-linux-free` package (already in the default image). The
most common ones are:

- Atheros AR5001 / AR521x series (ath5k driver, no firmware needed).
- Atheros AR928x series (ath9k driver, no firmware needed).
- Some older Ralink RT2500 / RT2400 PCI cards (rt2500pci driver, no
  firmware needed).

If your card is one of these, you do **not** need this script.

## Security note

Non-free firmware is closed-source software. You cannot audit it for
security vulnerabilities. By installing it you are trusting the
hardware vendor. The OS-anything project makes non-free firmware
opt-in for this reason; the default image stays fully free.
