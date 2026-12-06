# BIOS boot menu cheat sheet

This is a printable reference for entering the BIOS boot menu on
common old motherboards. Print it and keep it next to the bench.

## How to use

1. Plug in the OS-anything USB stick (or insert the CD).
2. Power on (or restart) the computer.
3. **Immediately and repeatedly** press the Boot Menu key from the table
   below for your BIOS/motherboard vendor.
4. A one-time boot menu appears. Select the USB stick (or CD-ROM).
5. If no boot menu appears, restart and press the BIOS Setup key to
   change the boot order permanently.

## Boot menu keys by vendor

| Vendor / brand | Boot menu key | BIOS setup key |
| --- | --- | --- |
| Award BIOS (generic) | F12 or Esc | Del |
| AMI BIOS (generic) | F12 or Esc | Del or F2 |
| Phoenix BIOS (generic) | F12 | F1 or F2 |
| ASUS motherboard | F8 | Del or F2 |
| Gigabyte motherboard | F12 | Del |
| MSI motherboard | F11 | Del |
| ASRock motherboard | F11 | Del or F2 |
| Intel motherboard | F10 | F2 |
| Acer (laptops / desktops) | F12 | F2 |
| HP / Compaq | F9 or Esc then F9 | F10 or Esc then F10 |
| Dell | F12 | F2 |
| Lenovo / IBM ThinkPad | F12 (then Enter at the ThinkVantage button if shown) | F1 (or Enter then F1 on ThinkPads) |
| Lenovo (IdeaPad, other) | F12 or Novo button | F2 |
| Toshiba | F12 | F2 or Esc then F1 |
| Samsung | F12 or Esc | F2 |
| Sony VAIO | F11 or Assist button | F2 or Assist button |
| Fujitsu | F12 | F2 |
| eMachines | F12 | F2 |
| Packard Bell | F12 | F2 |
| Shuttle | F12 | Del |
| Generic whitebox / no-name | Try: F12, Esc, F11, F8, F9 in that order | Try: Del, F2, F1 in that order |

## If no key works

Some very old BIOSes do not have a one-time boot menu. In that case:

1. Enter BIOS Setup (try Del or F2 repeatedly at POST).
2. Find the **Boot** or **Boot Sequence** menu.
3. Set **USB-HDD** or **USB-ZIP** (or **CD-ROM**) as the first boot device.
4. Save and exit (usually F10).

If the BIOS does not list USB at all as a boot device, the machine
predates USB boot support. Options:

- Burn the OS-anything ISO to a CD-R and boot from the optical drive.
- Use **PLOP Boot Manager**: burn PLOP to a CD, boot from CD, then
  choose USB from the PLOP menu. PLOP provides USB boot support for
  BIOSes that lack it natively.
- For 32-bit PAE machines without optical drives, install OS-anything
  on another machine by removing the hard disk temporarily.

## PLOP Boot Manager quick start

1. On another machine, download `plpbt.iso` from https://plop.github.io/bootmanager/webboot.html
2. Burn it to a CD-R.
3. Insert the PLOP CD into the target machine and boot from it.
4. Choose **USB** from the PLOP menu.
5. PLOP will then chain-load the OS-anything USB stick.

## Related tools

Run `sudo sh /usr/share/os-anything/scripts/bios-inventory.sh` from
OS-anything to see the detected BIOS vendor, version, date and current
boot order. Run `sudo sh /usr/share/os-anything/scripts/usb-boot-check.sh`
for a heuristic guess of whether the machine supports USB boot.
