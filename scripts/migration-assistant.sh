#!/bin/sh
# OS-anything migration assistant. Scans for an existing Windows or
# Linux partition and offers to copy Documents, Pictures, Music, Videos,
# Desktop and Downloads into the new user's home folder.
#
# Usage: sh scripts/migration-assistant.sh
set -u

USER_HOME=${HOME:-/root}
DEST_USER=$(id -un)

echo "OS-anything migration assistant"
echo "================================"
echo
echo "Looking for existing operating systems on local disks ..."

# List mounted and mountable partitions with their filesystem labels.
if ! command -v lsblk >/dev/null 2>&1; then
    echo "lsblk is required; install util-linux." >&2
    exit 1
fi

# Find candidate partitions (exclude the root we are running from and swap).
ROOT_DEV=$(findmnt -nvo SOURCE /)
candidates=$(lsblk -rno NAME,FSTYPE,LABEL,MOUNTPOINT 2>/dev/null | \
    awk -v root="$ROOT_DEV" '
        $2 == "ntfs" || $2 == "vfat" || $2 == "ext4" || $2 == "ext3" || $2 == "exfat" {
            if ($1 != root && $2 != "swap") {
                print $1, $2, $3, $4
            }
        }')

if [ -z "$candidates" ]; then
    echo "No candidate partitions found."
    echo "If your old OS is on a different disk, plug it in and re-run this script."
    exit 0
fi

echo "Found the following candidate partitions:"
echo
echo "# Device  Filesystem  Label              Mounted at"
echo "------------------------------------------------------------"
echo "$candidates" | awk '{printf "%2d) %-8s %-10s %-18s %s\n", NR, $1, $2, $3, $4}'
echo
echo "Enter the number of the partition to migrate from (or q to quit):"
printf '> '
IFS= read -r choice || exit 0
[ "$choice" = "q" ] && exit 0

case "$choice" in
    ''|*[!0-9]*) echo "Invalid choice."; exit 1 ;;
esac

selected=$(echo "$candidates" | awk -v n="$choice" 'NR==n {print}')
if [ -z "$selected" ]; then echo "No partition at index $choice." >&2; exit 1; fi

DEV=$(echo "$selected" | awk '{print $1}')
FSTYPE=$(echo "$selected" | awk '{print $2}')
MOUNTED=$(echo "$selected" | awk '{print $4}')

# Mount the partition if not already mounted.
if [ -n "$MOUNTED" ]; then
    SRC="$MOUNTED"
else
    SRC=/mnt/migration-source
    mkdir -p "$SRC"
    if [ "$(id -u)" -eq 0 ]; then
        mount "/dev/$DEV" "$SRC" 2>/dev/null || { echo "Failed to mount /dev/$DEV." >&2; exit 1; }
    else
        echo "Need root to mount /dev/$DEV. Run:"
        echo "  sudo mount /dev/$DEV $SRC"
        echo "  sudo chown $DEST_USER $SRC"
        echo "Then re-run this script."
        exit 1
    fi
fi

echo
echo "Mounted source at $SRC"
echo "Looking for user folders ..."

# Try common Windows and Linux user-folder locations.
for candidate in \
    "$SRC/Users"/* \
    "$SRC/Documents and Settings"/* \
    "$SRC/home"/* ; do
    [ -d "$candidate" ] || continue
    user_dir=$(basename "$candidate")
    case "$user_dir" in
        All Users|Default|Default User|Public|SharedData|desktop.ini) continue ;;
    esac
    echo
echo "Found user folder: $candidate"
    echo
echo "Will copy Documents, Pictures, Music, Videos, Desktop, Downloads"
    echo "from $candidate into $USER_HOME/"
    printf "Proceed? [y/N] "
    IFS= read -r confirm || exit 0
    [ "$confirm" = "y" ] || [ "$confirm" = "Y" ] || continue
    for sub in Documents Pictures Music Videos Desktop Downloads "My Documents" "My Pictures" "My Music" "My Videos"; do
        [ -d "$candidate/$sub" ] || continue
        # Normalize 'My X' to 'X'.
        dest_sub=$(echo "$sub" | sed 's/^My //')
        mkdir -p "$USER_HOME/$dest_sub"
        echo "  Copying $sub -> $dest_sub ..."
        cp -r "$candidate/$sub/." "$USER_HOME/$dest_sub/" 2>/dev/null || true
    done
    echo
echo "Done copying from $user_dir."
done

echo
echo "Migration pass complete. Check $USER_HOME for your files."
if [ -z "$MOUNTED" ]; then
    echo "You can unmount the source with: sudo umount $SRC"
fi
