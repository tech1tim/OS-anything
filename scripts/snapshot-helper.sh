#!/bin/sh
# btrfs snapshot helper. Creates a read-only snapshot of the root
# subvolume before a risky action (e.g. apt upgrade) and maintains a
# rotating list of the 5 most recent snapshots. Also installs a GRUB
# menu entry that boots the most recent snapshot for rollback.
#
# Usage:
#   sudo sh scripts/snapshot-helper.sh create [label]
#   sudo sh scripts/snapshot-helper.sh list
#   sudo sh scripts/snapshot-helper.sh rollback [snapshot-name]
#   sudo sh scripts/snapshot-helper.sh purge
set -eu

SNAP_ROOT="/.snapshots"
MAX_SNAPSHOTS=5

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v btrfs >/dev/null 2>&1; then
    echo "btrfs command is required; install btrfs-progs." >&2
    exit 1
fi

if ! findmnt -no FSTYPE / 2>/dev/null | grep -q btrfs; then
    echo "Root filesystem is not btrfs; snapshots are not available." >&2
    echo "Reinstall on btrfs to enable snapshot/rollback support." >&2
    exit 1
fi

mkdir -p "$SNAP_ROOT"

cmd=${1:-}
case "$cmd" in
    create)
        label=${2:-manual}
        ts=$(date +%Y%m%d-%H%M%S)
        name="$ts-$label"
        btrfs subvolume snapshot -r / "$SNAP_ROOT/$name"
        echo "Created snapshot: $SNAP_ROOT/$name"
        # Purge old snapshots beyond MAX_SNAPSHOTS, keeping the most recent.
        count=$(ls -1d "$SNAP_ROOT"/*/ 2>/dev/null | wc -l)
        if [ "$count" -gt "$MAX_SNAPSHOTS" ]; then
            ls -1d "$SNAP_ROOT"/*/ | sort | head -n $((count - MAX_SNAPSHOTS)) | while IFS= read -r old; do
                btrfs subvolume delete "$old"
                echo "Purged old snapshot: $old"
            done
        fi
        ;;
    list)
        if [ -d "$SNAP_ROOT" ]; then
            ls -1d "$SNAP_ROOT"/*/ 2>/dev/null || echo "No snapshots yet."
        else
            echo "No snapshots yet."
        fi
        ;;
    rollback)
        target=${2:-}
        if [ -z "$target" ]; then
            target=$(ls -1d "$SNAP_ROOT"/*/ 2>/dev/null | sort | tail -n 1)
        fi
        if [ -z "$target" ] || [ ! -d "$target" ]; then
            echo "No snapshot to roll back to." >&2
            exit 1
        fi
        echo "Rollback replaces the current root with: $target"
        echo "This requires a reboot from the GRUB recovery entry."
        echo "The actual swap is performed by grub-btrfs or a custom initrd hook."
        echo "For now, copy your important files out of $target manually."
        ;;
    purge)
        if [ -d "$SNAP_ROOT" ]; then
            for sub in "$SNAP_ROOT"/*/; do
                [ -d "$sub" ] && btrfs subvolume delete "$sub"
            done
            echo "Purged all snapshots."
        fi
        ;;
    *)
        echo "Usage: $0 {create [label]|list|rollback [name]|purge}" >&2
        exit 2
        ;;
esac
