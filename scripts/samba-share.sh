#!/bin/sh
# OS-anything Samba share helper. Shares a folder over the LAN with one
# command. Read-only or read-write, with optional guest access.
#
# Usage:
#   sudo sh scripts/samba-share.sh add /path/to/folder myshare [rw|ro] [guest|noguest]
#   sudo sh scripts/samba-share.sh list
#   sudo sh scripts/samba-share.sh remove myshare
#   sudo sh scripts/samba-share.sh status
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

if ! command -v smbpasswd >/dev/null 2>&1; then
    echo "samba is not installed; install it with:"
    echo "  sudo apt install samba"
    exit 1
fi

SMB_CONF=/etc/samba/smb.conf

cmd=${1:-}
case "$cmd" in
    add)
        folder=${2:-}
        name=${3:-}
        mode=${4:-ro}
        guest=${5:-noguest}
        if [ -z "$folder" ] || [ -z "$name" ]; then
            echo "Usage: $0 add /path/to/folder sharename [rw|ro] [guest|noguest]" >&2
            exit 2
        fi
        if [ ! -d "$folder" ]; then
            echo "Folder does not exist: $folder" >&2
            exit 1
        fi
        folder=$(readlink -f "$folder")
        if [ "$mode" = "rw" ]; then
            writable="yes"; browseable="yes"
        else
            writable="no"; browseable="yes"
        fi
        if [ "$guest" = "guest" ]; then
            guest_ok="yes"
            force_user="nobody"
        else
            guest_ok="no"
            force_user=$(id -un)
        fi
        # Remove any existing block for this share name.
        sed -i "/^\[$name\]/,/^$/d" "$SMB_CONF"
        cat >> "$SMB_CONF" <<EOF

[$name]
   path = $folder
   read only = $writable
   browseable = $browseable
   guest ok = $guest_ok
   force user = $force_user
   create mask = 0644
   directory mask = 0755
EOF
        if [ "$guest" != "guest" ]; then
            # Set a samba password for the current user.
            smbpasswd -a "$force_user" || true
        fi
        systemctl reload smbd 2>/dev/null || service smbd reload 2>/dev/null || true
        echo "Share '$name' added for folder $folder ($mode, $guest)."
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
        echo "Access from another machine via: \\\\\\\$ip\\$name"
        ;;
    list)
        awk '/^\[/ && !/\[global\]/ {gsub(/\[|\]/, ""); print}' "$SMB_CONF" 2>/dev/null || echo "No shares defined."
        ;;
    remove)
        name=${2:-}
        if [ -z "$name" ]; then echo "Usage: $0 remove sharename" >&2; exit 2; fi
        sed -i "/^\[$name\]/,/^$/d" "$SMB_CONF"
        systemctl reload smbd 2>/dev/null || service smbd reload 2>/dev/null || true
        echo "Share '$name' removed."
        ;;
    status)
        systemctl status smbd --no-pager 2>/dev/null | head -n 12 || service smbd status 2>/dev/null || true
        ;;
    *)
        cat <<USAGE
Usage: $0 {add|list|remove|status}

  add FOLDER NAME [rw|ro] [guest|noguest]
      Share FOLDER as NAME. Default mode is read-only, no guest.
  list
      List currently defined shares.
  remove NAME
      Remove the share named NAME.
  status
      Show samba daemon status.
USAGE
        exit 2
        ;;
esac
