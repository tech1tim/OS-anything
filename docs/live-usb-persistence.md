# Live USB persistence

OS-anything live USBs can save changes across reboots by adding a
**persistence partition**. This lets you test the system, install extra
packages and keep your files, all without committing to a full disk
installation.

## Requirements

- A USB stick of at least 4 GiB (8 GiB or more recommended).
- The OS-anything hybrid ISO written to the USB with `dd` or a tool like
  balenaEtcher.
- Root privileges to run the partitioning script.
- `parted` and `e2fsprogs` installed on the machine running the script.

## Setting up persistence

1. Write the ISO to the USB stick:

       sudo cp os-anything.iso /dev/sdX
       sudo sync

   Replace `/dev/sdX` with your USB device. **Double-check the device name**
   — writing to the wrong device destroys data.

2. Add a persistence partition using the helper script:

       sudo sh scripts/live-usb-persistence-setup.sh /dev/sdX

   This creates a new ext4 partition labelled `casper-rw` in the remaining
   free space on the USB stick.

3. Boot from the USB stick. At the boot menu, choose the **Persistence**
   entry. The `live-boot` package detects the `casper-rw` label and mounts
   the partition as a writable overlay on top of the read-only squashfs.

## What is saved

With persistence enabled, all of the following survive reboot:

- Installed APT packages and their configuration.
- Files in `/etc`, `/usr/local`, and `/opt`.
- The user's home directory.
- Systemd service state (enabled/disabled/masked).
- Custom Openbox, Tint2 and GTK configuration.

## What is NOT saved

- The kernel itself (booted from the squashfs).
- The bootloader (written to the USB's MBR by the ISO).
- Any change made before the persistence overlay mounts.

## Disabling persistence

Boot the USB with the **Live (no persistence)** menu entry. Changes made in
that session are discarded on shutdown.

## Removing persistence

If you want the USB stick space back:

1. Repartition the stick with `parted` or `fdisk`.
2. Or simply re-write the ISO with `dd` — the persistence partition is
   overwritten.

## Security note

The persistence partition is **not encrypted**. Anyone with physical access
to the USB stick can read your files. For sensitive data, use the LUKS
option in the installer and install to disk instead.
