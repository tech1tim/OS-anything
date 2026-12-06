#!/bin/sh
# OS-anything legacy Wi-Fi firmware loader. Detects common old Wi-Fi
# chipsets and offers to install the matching firmware package from
# the Debian non-free archive. The legacy-firmware profile installs
# all of these at build time; this script is for installing them on
# an already-running system.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v lspci >/dev/null 2>&1; then
    echo "lspci is not installed; install pciutils." >&2
    exit 1
fi

echo "OS-anything — legacy Wi-Fi firmware loader"
echo "=========================================="
echo

echo "Scanning PCI devices for Wi-Fi adapters ..."
wifi=$(lspci -nn 2>/dev/null | grep -iE 'network controller|wireless|802\.11' || true)

if [ -z "$wifi" ]; then
    echo "No PCI Wi-Fi adapter detected."
    echo "If you have a USB Wi-Fi adapter, plug it in and re-run this script."
    # Also check USB buses.
    if command -v lsusb >/dev/null 2>&1; then
        usb_wifi=$(lsusb 2>/dev/null | grep -iE 'wireless|802\.11|wi-?fi' || true)
        [ -n "$usb_wifi" ] && { echo; echo "USB Wi-Fi adapters detected:"; echo "$usb_wifi" | sed 's/^/  /'; }
    fi
    exit 0
fi

echo "Detected:"
echo "$wifi" | sed 's/^/  /'
echo

# Match chipset to firmware package.
packages=""
echo "$wifi" | grep -qiE '2200BG|IPW2200|PRO/Wireless 2200' && packages="$packages firmware-ipw2x00"
echo "$wifi" | grep -qiE '3945ABG|IPW3945|PRO/Wireless 3945' && packages="$packages firmware-iwlwifi"
echo "$wifi" | grep -qiE '4965AGN|IPW4965|PRO/Wireless 4965' && packages="$packages firmware-iwlwifi"
echo "$wifi" | grep -qiE 'RT73|RT2500|RT61|RT2561|RT2800|RT3090|RT5390' && packages="$packages firmware-ralink"
echo "$wifi" | grep -qiE 'RTL8188|RTL8192|RTL8723|RTL8821' && packages="$packages firmware-realtek"
echo "$wifi" | grep -qiE 'BCM43|Broadcom.*802\.11|BCM431|BCM432' && packages="$packages firmware-b43-installer firmware-b43legacy-installer b43-fwcutter"
echo "$wifi" | grep -qiE 'AR5001|AR5005|AR521|AR928|AR242' && packages="$packages firmware-atheros"

if [ -z "$packages" ]; then
    echo "No matching firmware package found for the detected chipset."
    echo "The driver may already be in the kernel (e.g. ath5k, ath9k, iwlwifi)."
    echo "Check kernel logs:"
    echo "  dmesg | grep -iE 'wifi|wlan|firmware'"
    exit 0
fi

echo "Recommended firmware packages:"
echo "$packages" | tr ' ' '\n' | sed 's/^/  - /'
echo
printf "Install these now with apt? [y/N] "
IFS= read -r ans || exit 0

if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    # Make sure non-free is enabled.
    if ! grep -q '^deb .*non-free' /etc/apt/sources.list 2>/dev/null; then
        echo "Enabling non-free in /etc/apt/sources.list ..."
        sed -i 's/ main$/ main non-free-firmware/' /etc/apt/sources.list
        sed -i 's/ main$/ main non-free non-free-firmware/' /etc/apt/sources.list 2>/dev/null || true
        apt-get update
    fi
    apt-get install -y $packages
    echo
echo "Done. Load the new firmware with:"
    echo "  sudo modprobe -r iwlwifi ipw2200 b43 rtl8187  # unload"
    echo "  sudo modprobe iwlwifi              # reload your driver"
    echo "  ip link                             # check for wlan0"
else
    echo "Aborted. Install manually with:"
    echo "  sudo apt install $packages"
fi
