#!/bin/sh
# Disable zram compressed swap.
set -eu

if [ -e /dev/zram0 ]; then
    swapoff /dev/zram0 2>/dev/null || true
    zramctl --reset /dev/zram0 2>/dev/null || true
    echo "Disabled zram0 swap."
else
    echo "zram0 does not exist; nothing to disable."
fi
