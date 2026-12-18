#!/bin/bash
# ============================================================
#  CyberDragon OS · 29 — Bungkus sistem jadi filesystem.squashfs (kompresi zstd)
# ============================================================
# Build filesystem.squashfs from the running system (zstd), keeping empty mountpoints.
# Excludes volatile/sensitive data (Claude session, bridge logs, history, machine-id).
set -e
BUILD=/home/zyr/isobuild
IMG="$BUILD/image"
mkdir -p "$IMG/live" "$IMG/boot/grub"
rm -f "$IMG/live/filesystem.squashfs"

echo "[*] Free space before:"; df -h / | tail -1

echo "[*] Building squashfs (zstd level 12)..."
mksquashfs / "$IMG/live/filesystem.squashfs" \
    -comp zstd -Xcompression-level 12 \
    -processors 2 -mem 1500M -noappend \
    -e proc sys dev run tmp var/tmp var/cache/apt/archives \
       home/zyr/.cache root/.cache home/zyr/isobuild \
       swapfile-cyberdragon swap.img lost+found media mnt \
       home/zyr/.config/Claude home/zyr/.claude-server-commander \
       home/zyr/.bash_history root/.bash_history etc/machine-id \
    -p "proc d 555 0 0" \
    -p "sys d 555 0 0" \
    -p "dev d 755 0 0" \
    -p "run d 755 0 0" \
    -p "tmp d 1777 0 0" \
    -p "mnt d 755 0 0" \
    -p "media d 755 0 0" \
    -p "var/tmp d 1777 0 0" \
    -p "var/cache/apt/archives d 755 0 0"

echo "[*] Done. squashfs size:"
ls -lh "$IMG/live/filesystem.squashfs"
echo "[*] Free space after:"; df -h / | tail -1
chown -R zyr:zyr "$BUILD"
echo DONE_SQUASHFS
