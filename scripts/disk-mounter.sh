#!/usr/bin/env bash
# Disk Mounter - easily mount your disks.
#   disk-mounter.sh                      pick a partition (gum), mount it
#   disk-mounter.sh sda1                 mount at /run/media/$USER/<label> (udisks, no root)
#   disk-mounter.sh /dev/sda1 /mnt/disk  mount at a path of your choice (sudo/doas)
# udisksctl goes through polkit, so it needs no root and mounts NTFS/FAT/exFAT
# owned by you. A custom path needs root; then uid/gid do the same for those.
# ==============================================================================

GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
BLUE="\x1B[36m"
RESET="\e[0m"

title(){
    echo -e "\033[38;5;213mDiskMounter by\033[0m \033[38;5;171mal1h3n${RESET}"
    echo -e "Usage: ${BLUE}$0 ${GREEN}[device] ${YELLOW}[mount_path]${RESET}"
    echo -e "Example: ${BLUE}$0 ${GREEN}/dev/sda1 ${YELLOW}/mnt/mydisk${RESET}"
}

fail(){ echo -e "${RED}✖ $*${RESET}" >&2; exit 1; }

as_root(){
    if command -v sudo >/dev/null 2>&1; then sudo "$@"
    elif command -v doas >/dev/null 2>&1; then doas "$@"
    else fail "need sudo or doas to mount at a custom path"; fi
}

mnt(){
    local dev=$1 pth=$2 fs
    [[ $dev == /dev/* ]] || dev=/dev/$dev
    [[ -b $dev ]] || fail "$dev is not a block device"

    if [[ -z $pth ]]; then
        udisksctl mount --block-device "$dev" || fail "Failed to mount $dev"
        return
    fi

    local opts=()
    fs=$(lsblk -no FSTYPE "$dev" 2>/dev/null)
    case "$fs" in
        ntfs|ntfs3|vfat|exfat) opts=(-o "uid=$(id -u),gid=$(id -g)") ;;
    esac
    if as_root mount --mkdir "${opts[@]}" "$dev" "$pth"; then
        echo -e "${GREEN}✔ Device $dev mounted to $pth${RESET}"
    else
        fail "Failed to mount $dev"
    fi
}

gui(){
    echo -e "${RED}--- Interactive Mode ---${RESET}"

    local dev pth
    if command -v gum >/dev/null 2>&1;then
        dev=$(lsblk -rno NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT 2>/dev/null \
            | awk '$3 != "" && $3 != "swap" && $5 == "" {print "/dev/"$1, $2, $3, $4}' \
            | gum choose --header "Device to mount:" | awk '{print $1}')
        [[ -n "$dev" ]] || fail "No device selected"
        pth=$(gum input --header "Mount path (empty = /run/media/$USER/<label>):" --placeholder "/mnt/${dev##*/}")
    else
        read -rp "Device (e.g. /dev/sda1): " dev
        read -rp "Mount path (empty = /run/media/$USER/<label>): " pth
    fi
    [[ -n "$dev" ]] || fail "Invalid input"

    mnt "$dev" "$pth"
}

if [[ -z $1 ]];then
    title
    gui
else
    mnt "$1" "$2"
fi
