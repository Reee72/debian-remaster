#!/bin/bash
# ============================================================
#  CyberDragon OS · 30 — Rakit ISO live hybrid (BIOS+UEFI) dengan grub-mkrescue
# ============================================================
# Assemble the bootable hybrid ISO (BIOS+UEFI) from the squashfs image tree.
set -e
BUILD=/home/zyr/isobuild
IMG="$BUILD/image"
KVER="$(uname -r)"

echo "[*] Copying kernel + live initrd"
cp -v "/boot/vmlinuz-$KVER" "$IMG/live/vmlinuz"
cp -v "/boot/initrd.img-$KVER" "$IMG/live/initrd.img"

echo "[*] GRUB background"
cp -v /home/zyr/Pictures/CyberDragon/grub-bg.png "$IMG/boot/grub/cyberdragon-bg.png" 2>/dev/null || true

echo "[*] Writing grub.cfg"
cat > "$IMG/boot/grub/grub.cfg" <<'EOF'
set default=0
set timeout=10

insmod all_video
insmod gfxterm
insmod png
if background_image /boot/grub/cyberdragon-bg.png ; then
  set color_normal=cyan/black
  set color_highlight=black/cyan
fi

menuentry "CyberDragon OS  --  Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live + Persistence" {
    linux /live/vmlinuz boot=live components persistence quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live (failsafe / no splash)" {
    linux /live/vmlinuz boot=live components nomodeset noapic nolapic nosplash
    initrd /live/initrd.img
}
EOF

echo "[*] Building ISO with grub-mkrescue (BIOS+UEFI hybrid)"
chmod +x "$BUILD/xorriso-wrap.sh"
grub-mkrescue --xorriso="$BUILD/xorriso-wrap.sh" -o "$BUILD/cyberdragon-os.iso" "$IMG" -- -volid CYBERDRAGON

echo "[*] Done:"
ls -lh "$BUILD/cyberdragon-os.iso"
echo "[*] Verify bootability (isohybrid MBR + El Torito):"
file "$BUILD/cyberdragon-os.iso"
df -h / | tail -1
echo DONE_ISO
