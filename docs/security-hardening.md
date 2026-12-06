# Security hardening

OS-anything ships a small set of security defaults that protect old
machines in shared spaces (libraries, schools, repair shops) without
adding measurable RAM cost. None of these are mandatory; the Control
Centre Security panel lets you turn each one off.

## What is enabled by default

### AppArmor

The mandatory access control system is enabled at boot with the kernel
cmdline `apparmor=1 security=apparmor`. The default image ships curated
profiles for the OS-anything system report, hardware check, backup
helper, and ISO inspector. These limit what the utilities can read and
write even if a vulnerability is found in them.

Inspect the loaded profiles with:

    sudo aa-status

### ufw firewall

The default policy is **deny incoming, allow outgoing**. SSH, Samba and
VNC are blocked unless you explicitly allow them through the Control
Centre Security panel:

    sudo sh /usr/share/os-anything/scripts/firewall-helper.sh

### USBGuard

USB devices plugged in after boot are **blocked by default** until you
approve them via the Control Centre USBGuard panel. This protects old
machines in public spaces from malicious USB sticks.

Devices already plugged in at boot are allowed (so your keyboard and
mouse keep working).

### Audit log

`auditd` records every `sudo` / `su` invocation, every failed login,
and every AppArmor denial. The log is at `/var/log/audit/audit.log`.

To search for sudo events:

    sudo ausearch -m USER_CMD -sv no  # failed sudo commands

### APT hold list

The kernel, firmware, X server, Openbox, Tint2, PCManFM and LightDM
are pinned to known-good versions in
`/etc/apt/preferences.d/00osanything-holds.pref`. A routine `apt
upgrade` will not replace them until each new version has been
re-validated by the project's release checklist.

To temporarily allow an upgrade of one of these:

    sudo apt-mark unhold linux-image-686-pae

### Debian security tracker

`debsecan` is installed and reports unpatched CVEs in installed
packages. Run from the Control Centre Security panel or directly:

    sudo sh /usr/share/os-anything/scripts/security-status.sh

## What is NOT enabled by default

### Unattended security upgrades

Off by default. The user must explicitly enable them via the Control
Centre Security panel. When enabled, only Debian Bookworm security
updates are installed automatically; everything else waits for an
explicit `apt upgrade`.

### Disk encryption

The default live image is unencrypted. The LUKS-encrypted install path
is available via the installer preseed snippet at
`config/includes.installer/preseed-luks.cfg`. Use it when installing
on a laptop that travels.

### Secure Boot

Not applicable. The target hardware is BIOS-only i386; Secure Boot is
a UEFI feature.

## Verifying a downloaded ISO

Before writing a downloaded ISO to USB, verify it:

    sh scripts/iso-verify.sh \
        os-anything-0.2.0.iso \
        os-anything-0.2.0.iso.sha256 \
        os-anything-0.2.0.iso.sha256.asc

This checks both the SHA-256 and the GPG signature. If either check
fails, **do not use the ISO**.
