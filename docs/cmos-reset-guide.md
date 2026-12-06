# CMOS reset guide

Clearing the CMOS restores BIOS settings to factory defaults. This is
useful when a BIOS setting has left the machine unbootable, when a
forgotten BIOS supervisor password blocks setup access, or when the
BIOS is in an inconsistent state after a failed firmware update.

## When to clear CMOS

- Forgotten BIOS supervisor password.
- Machine powers on but no POST (no beep, no display).
- Boot order is locked to a non-existent device and BIOS setup is
  inaccessible.
- After a failed BIOS flash, to restore default timings.
- When overclocking / memory timing changes have made the system
  unstable at POST.

## What clearing CMOS does

It resets:

- Boot order to factory default (usually floppy / CD / HDD).
- CPU and memory timings to safe defaults.
- BIOS supervisor and user passwords.
- Onboard device enable/disable state (USB, audio, LAN).
- Date and time (the CMOS battery keeps the RTC running; clearing
  CMOS resets the clock to the BIOS default, usually 2000-01-01).

It does **not** affect:

- Data on the hard disk.
- The installed operating system.
- Files in /home or anywhere else on disk.

## Before you begin

1. Unplug the power cord. Even when powered off, ATX motherboards
   receive standby power. CMOS will not clear reliably while the cord
   is plugged in.
2. Wait 30 seconds after unplugging before opening the case.
3. Ground yourself: touch a bare metal part of the case chassis to
   discharge static electricity.

## Method 1: Clear CMOS jumper (preferred)

Most motherboards have a 3-pin header labelled `CLEAR_CMOS`,
`CLRTC`, `JBAT1`, `CCMOS`, or similar.

1. Unplug the power cord and ground yourself.
2. Locate the jumper. It is usually near the CMOS battery (a shiny
   CR2032 coin cell) or near the corner of the motherboard.
3. The jumper covers two of three pins (typically pins 1-2). Move it
   to cover pins 2-3 instead.
4. Wait 5-10 seconds.
5. Move the jumper back to its original position (pins 1-2).
6. Reconnect the power cord and boot.

Some laptops do not have a jumper. On those, use Method 2.

## Method 2: Remove the CMOS battery

For motherboards without a jumper, or laptops.

1. Unplug the power cord and remove the main battery (laptops).
2. Locate the CMOS battery. On desktops it is a CR2032 coin cell in a
   socket on the motherboard. On laptops it may be a CR2032 in a
   socket, a small battery with a 2-wire connector, or soldered
   (rare on modern laptops; common on ultra-cheap netbooks).
3. If the battery is in a socket: gently pry it out with a non-metal
   tool (a plastic spudger or your fingernail).
4. Wait 5 minutes (longer if the manual specifies; some motherboards
   take longer to discharge).
5. Press the power button for 10 seconds to discharge residual power.
6. Reinsert the battery the same way it came out (the + side faces up
   on most coin cells).
7. Reconnect power and boot.

On laptops with a soldered CMOS battery, you cannot use this method
without soldering. Try Method 3 instead.

## Method 3: BIOS supervisor password backdoor

If you forgot the BIOS password and cannot get into setup:

1. Look up your motherboard or laptop model on the manufacturer's
   support page or on https://bios-pw.org.
2. Some BIOSes have a master password that depends on a code shown
   after three failed password attempts.
3. Entering the master password unlocks setup, where you can then
   disable the supervisor password.

This does not clear CMOS but does restore access to it.

## Method 4: Software clear from inside OS-anything

If the machine boots into OS-anything and you have root:

    # Write zeros to the first 128 bytes of the CMOS RAM.
    # This works on most desktops but NOT on laptops with RTC-backed
    # CMOS batteries; on those it may also brick the RTC.
    sudo dd if=/dev/zero of=/dev/nvram bs=1 count=128
    sudo reboot

Use this method only if the other methods are not available. It is
not reliable on all motherboards.

## After clearing CMOS

1. On first boot, you may see a message like `CMOS checksum error -
   Defaults loaded`. Press the indicated key (usually F1 or F2) to
   enter setup.
2. Set the date and time.
3. Re-enable any onboard devices you need (USB, audio, LAN).
4. Set the boot order (see docs/bios-boot-cheatsheet.md).
5. Save and exit (usually F10).

If the clock keeps resetting on every boot after this, the CMOS
battery is dead. Replace it with a fresh CR2032 (about 1 USD).

## ThinkPad-specific note

IBM / Lenovo ThinkPads have a particularly strict supervisor password
system. Clearing CMOS does **not** clear the ThinkPad supervisor
password; it is stored in a separate EEPROM. To remove a ThinkPad
supervisor password you typically need to:

1. Provide the correct password.
2. Or replace the EEPROM chip (advanced; requires soldering).
3. Or use a hardware clip to read and patch the EEPROM (advanced).

See the ThinkPad wiki at https://www.thinkwiki.org/wiki/Security_Chip
for model-specific instructions.
