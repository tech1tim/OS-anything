# Offline updates

Old machines with broken Wi-Fi, no working network adapter, or a slow
metered connection can still receive OS-anything and Debian security
updates. The offline update bundle workflow lets you download packages
on a modern machine (any architecture, any distribution with `apt`) and
install them on the OS-anything machine from a USB stick.

## Requirements

**On the modern machine (any Linux with apt):**
- Root privileges.
- `apt`, `dpkg-dev`, `wget`.
- Enough disk space for the bundle (~500 MB to 1 GB depending on how
  many packages are included).
- A USB stick formatted as ext4, FAT32, or exFAT.

**On the OS-anything machine:**
- Root privileges.
- The bundle file on a mounted USB stick.
- `dpkg` and `apt` (both are in the default image).

## Step 1: build the bundle on the modern machine

Clone the OS-anything repository (or copy the scripts directory) and
run:

    sudo sh scripts/offline-update-bundle.sh /media/your-usb-stick

This script:

1. Adds the i386 architecture to your local apt configuration.
2. Downloads the OS-anything default package set and all its
   dependencies as `.deb` files.
3. Bundles them into a single
   `os-anything-offline-update-YYYYMMDD.tar.gz` file on the USB stick.

The default package list is hard-coded in the script. To include
additional packages (e.g. the audio profile), edit
`scripts/offline-update-bundle.sh` and add package names to the
`PACKAGES` variable.

## Step 2: apply the bundle on the OS-anything machine

Plug the USB stick into the OS-anything machine. Most USB sticks are
auto-mounted by PCManFM under `/media/<username>/`. Then run:

    sudo sh /usr/share/os-anything/scripts/offline-update-apply.sh \
        /media/username/USBSTICK/os-anything-offline-update-YYYYMMDD.tar.gz

This script:

1. Extracts the bundle into a temporary directory.
2. Installs every `.deb` file with `dpkg -i`.
3. Resolves any remaining dependencies with `apt-get -f install`.

Reboot after the script finishes to use the new kernel (if it was
updated).

## Verifying the update

After reboot, run:

    os-anything-info

This prints the running kernel version, CPU, memory and uptime. Compare
the kernel string against the bundle filename to confirm the update
landed.

## Troubleshooting

- **`dpkg: error processing package ...`** — usually a missing
dependency. Re-run `apt-get -f install` manually and read the error.
- **`tar: invalid compressed data`** — the bundle was corrupted in
transit. Re-run `offline-update-bundle.sh` on the modern machine.
- **`dpkg --add-architecture i386` failed** — your modern machine is
already i386-only or doesn't use apt. Use a Debian or Ubuntu machine.

## Security note

The bundle is **not signed**. Verify the SHA-256 of the bundle file on
the OS-anything machine before installing:

    sha256sum /media/username/USBSTICK/os-anything-offline-update-*.tar.gz

Compare against the value printed at the end of `offline-update-bundle.sh`.
