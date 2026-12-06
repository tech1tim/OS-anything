#!/bin/sh
# Enable zram compressed swap. Size is 50% of physical RAM, capped at 2 GiB.
# LZ4 is used for fast compression on old CPUs.
set -eu

umask 022

if ! command -v zramctl >/dev/null 2>&1; then
    echo "zramctl is not installed; install zram-tools." >&2
    exit 1
fi

# If a zram0 device already has a swap backing, do nothing.
if zramctl /dev/zram0 >/dev/null 2>&1; then
    echo "zram0 is already in use; leaving it alone."
    exit 0
fi

ram_kib=$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo 2>/dev/null || echo 0)
if [ "$ram_kib" -le 0 ]; then
    echo "Could not read MemTotal from /proc/meminfo." >&2
    exit 1
fi

# 50% of RAM, capped at 2 GiB (= 2097152 KiB).
zram_kib=$((ram_kib / 2))
if [ "$zram_kib" -gt 2097152 ]; then
    zram_kib=2097152
fi
zram_mib=$((zram_kib / 1024))

modprobe zram num_devices=1 2>/dev/null || true
echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null || true
echo "$zram_kib" > /sys/block/zram0/disksize 2>/dev/null || zramctl --find --size "${zram_mib}M" --algorithm lz4

mkswap /dev/zram0
swapon -p 100 /dev/zram0

echo "Enabled zram swap of ${zram_mib} MiB (LZ4, priority 100)."
