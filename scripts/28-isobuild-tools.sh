#!/bin/bash
# ============================================================
#  CyberDragon OS · 28 — Pasang tools build ISO + live-boot
# ============================================================
# Install ISO build tools + live-boot, back up current initrd, make a live initrd.
set -e
KVER="$(uname -r)"

echo "[*] Backing up current initrd ($KVER)"
cp -a "/boot/initrd.img-$KVER" "/boot/initrd.img-$KVER.pre-live.bak" 2>/dev/null || true

echo "[*] Installing build tools + live-boot"
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    squashfs-tools xorriso live-boot live-boot-initramfs-tools \
    grub-efi-amd64-bin mtools

echo "[*] Rebuilding initramfs (now live-capable)"
update-initramfs -u

echo "[OK] Build tools + live-boot installed; initrd updated."
for t in mksquashfs xorriso grub-mkrescue mkfs.vfat; do
    command -v "$t" >/dev/null 2>&1 && echo "  $t: ok" || echo "  $t: MISSING"
done
