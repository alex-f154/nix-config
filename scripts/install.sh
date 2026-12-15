#!/usr/bin/env bash
# Install NixOS for one host from the live USB, replacing the given partitions.
# Everything else on the disk (Windows!) stays untouched.
#
# Usage (from the live USB, inside the cloned repo's parent folder):
#   sudo nixos-desktop/scripts/install.sh <host> <partition-to-replace>...
# Example:
#   sudo nixos-desktop/scripts/install.sh solar /dev/nvme0n1p5 /dev/nvme0n1p6
set -euo pipefail

host=${1:?host name missing (e.g. solar)}; shift
(( $# > 0 )) || { echo "no partitions given"; exit 1; }
parts=("$@")
repo=$(cd "$(dirname "$0")/.." && pwd)
[[ -d "$repo/hosts/$host" ]] || { echo "unknown host: $host"; exit 1; }
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
for t in sgdisk partprobe mkfs.fat mkfs.ext4 nixos-install; do
  command -v "$t" >/dev/null || { echo "missing tool: $t"; exit 1; }
done
# the new labels must be unique on the system
for l in BOOT nixos; do
  ! blkid -t PARTLABEL="$l" >/dev/null || { echo "a partition labelled $l already exists"; exit 1; }
done

# all partitions must be on the same disk
nums=()   # partition numbers, collected before anything changes
disk=/dev/$(lsblk -no PKNAME "${parts[0]}")
for p in "${parts[@]}"; do
  [[ -b "$p" ]] || { echo "not a partition: $p"; exit 1; }
  [[ "/dev/$(lsblk -no PKNAME "$p")" == "$disk" ]] || { echo "$p is not on $disk"; exit 1; }
  # safety: never delete anything that looks like Windows (checked three ways)
  num=$(cat "/sys/class/block/$(basename "$p")/partition")
  nums+=("$num")
  guid=$(sgdisk -i "$num" "$disk" | awk -F': ' '/Partition GUID code/{print $2}' | cut -d' ' -f1)
  case "$guid" in
    EBD0A0A2-*|E3C9E316-*|DE94BBA4-*) echo "REFUSING: $p has a Windows partition type"; exit 1;;
  esac
  fs=$(blkid -p -o value -s TYPE "$p" || true)   # probe the disk directly, no udev cache
  case "$fs" in ntfs|BitLocker|exfat) echo "REFUSING: $p is $fs (Windows)"; exit 1;; esac
  if [[ "$guid" == C12A7328-* ]]; then             # EFI partition: keep it if Windows boots from it
    tmp=$(mktemp -d); mount -o ro "$p" "$tmp"
    win=no; [[ -d "$tmp/EFI/Microsoft" ]] && win=yes
    umount "$tmp"; rmdir "$tmp"
    [[ $win == no ]] || { echo "REFUSING: $p holds the Windows boot loader"; exit 1; }
  fi
  if findmnt -rno SOURCE | grep -qx "$p"; then umount "$p"; fi
done

echo; lsblk -o NAME,SIZE,FSTYPE,LABEL "$disk"; echo
echo "These partitions will be DELETED: ${parts[*]}"
echo "In the freed space: 1 GiB boot partition (BOOT) + NixOS (nixos). Host: $host"
read -rp "Type YES to continue: " ok
[[ "$ok" == "YES" ]] || { echo "aborted, nothing changed"; exit 1; }

# 1. delete the old partitions (all in one go, numbers known from the checks)
del=(); for n in "${nums[@]}"; do del+=(-d "$n"); done
sgdisk "${del[@]}" "$disk"
partprobe "$disk"; udevadm settle || true

# 2. new partitions at the start of the largest free block
sgdisk -n 0:0:+1G -t 0:ef00 -c 0:BOOT "$disk"     # own EFI partition for NixOS
sgdisk -n 0:0:0   -t 0:8300 -c 0:nixos "$disk"    # rest of the free block
partprobe "$disk"; udevadm settle || true; sleep 2
boot=$(blkid -t PARTLABEL=BOOT -o device)
root=$(blkid -t PARTLABEL=nixos -o device)
[[ -b "$boot" && -b "$root" ]] || { echo "new partitions not found"; exit 1; }

# 3. format + mount
mkfs.fat -F 32 -n BOOT "$boot"
mkfs.ext4 -F -L nixos "$root"
mount "$root" /mnt
mkdir -p /mnt/boot && mount -o umask=077 "$boot" /mnt/boot

# 4. copy repo into the future home and add the real hardware scan
mkdir -p /mnt/home/lexo
cp -a "$repo" /mnt/home/lexo/nixos-desktop
cfg=/mnt/home/lexo/nixos-desktop
nixos-generate-config --root /mnt --show-hardware-config > "$cfg/hosts/$host/hardware-configuration.nix"
git -C "$cfg" add -A

# 5. install, then set lexo's password
nixos-install --flake "$cfg#$host" --no-root-passwd
echo "Set the password for lexo:"
nixos-enter --root /mnt -c 'passwd lexo'
nixos-enter --root /mnt -c 'chown -R lexo:users /home/lexo'

echo; echo "Done. Remove the USB stick and reboot. Windows: F12 at startup."
