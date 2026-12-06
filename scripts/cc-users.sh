#!/bin/sh
# OS-anything Control Centre panel: Users and groups.
# Wraps adduser, passwd and gpasswd with a small interactive menu.
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (use sudo)." >&2
    exit 1
fi

menu() {
    cat <<MENU
OS-anything — Users and groups
------------------------------
1) List users
2) Add a user
3) Change a user's password
4) Add a user to the sudo group
5) Remove a user from the sudo group
6) Delete a user (keep home folder)
7) Delete a user and their home folder
8) Quit
MENU
}

while :; do
    menu
    printf 'Choose: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) awk -F: '$3 >= 1000 && $3 < 65534 {print $1 " (uid " $3 ")"}' /etc/passwd ;;
        2)
            printf 'New username: '
            IFS= read -r user || exit 0
            adduser --gecos "" "$user"
            ;;
        3)
            printf 'Username: '
            IFS= read -r user || exit 0
            passwd "$user"
            ;;
        4)
            printf 'Username to promote: '
            IFS= read -r user || exit 0
            gpasswd -a "$user" sudo
            ;;
        5)
            printf 'Username to demote: '
            IFS= read -r user || exit 0
            gpasswd -d "$user" sudo
            ;;
        6)
            printf 'Username to delete: '
            IFS= read -r user || exit 0
            deluser "$user"
            ;;
        7)
            printf 'Username to delete (home folder will be removed): '
            IFS= read -r user || exit 0
            printf 'Type YES to confirm: '
            IFS= read -r confirm || exit 0
            [ "$confirm" = "YES" ] && deluser --remove-home "$user" || echo "Aborted."
            ;;
        8) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
