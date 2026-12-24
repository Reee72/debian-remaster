#!/bin/bash
# ============================================================================
# Build ISO RINGAN + toRAM (boot cepat)
#  - squashfs TANPA tool berat (Metasploit/Caido/AdaptixC2 + DB ClamAV)
#    -> tools ditarik kembali lewat update: sudo apt install metasploit-framework, dll
#  - entri GRUB default = "Live (Cepat / toRAM)" -> salin ke RAM sekali, lalu ngebut
# Jalankan di VM build sebagai root: sudo bash scripts/41-build-slim-iso.sh
# CATATAN: skrip ini build dari sistem berjalan apa adanya (akun ikut). Untuk versi
#          akun generik bersih, jalankan langkah clean-/etc seperti rebuild sebelumnya.
# ============================================================================
set -e
BUILD=/home/zyr/isobuild
IMG="$BUILD/image"
KVER="$(uname -r)"
mkdir -p "$IMG/live" "$IMG/boot/grub"
rm -f "$IMG/live/filesystem.squashfs"

echo "[*] Ruang kosong sebelum:"; df -h / | tail -1

echo "[*] Build squashfs RINGAN (exclude tool berat)..."
mksquashfs / "$IMG/live/filesystem.squashfs" \
    -comp zstd -Xcompression-level 12 \
    -processors 2 -mem 1500M -noappend \
    -e proc sys dev run tmp var/tmp var/cache/apt/archives \
       home/zyr/.cache root/.cache home/zyr/isobuild \
       swapfile-cyberdragon swap.img lost+found media mnt \
       home/zyr/.config/Claude home/zyr/.claude-server-commander \
       home/zyr/.bash_history root/.bash_history etc/machine-id \
       opt/metasploit-framework opt/Caido opt/adaptixc2 \
       var/lib/clamav \
    -p "proc d 555 0 0" -p "sys d 555 0 0" -p "dev d 755 0 0" \
    -p "run d 755 0 0" -p "tmp d 1777 0 0" -p "mnt d 755 0 0" \
    -p "media d 755 0 0" -p "var/tmp d 1777 0 0" \
    -p "var/cache/apt/archives d 755 0 0" \
    -p "opt/metasploit-framework d 755 0 0" \
    -p "var/lib/clamav d 755 0 0"

echo "[*] squashfs ringan:"; ls -lh "$IMG/live/filesystem.squashfs"

echo "[*] Salin kernel + initrd live"
cp -v "/boot/vmlinuz-$KVER" "$IMG/live/vmlinuz"
cp -v "/boot/initrd.img-$KVER" "$IMG/live/initrd.img"
cp -v /home/zyr/Pictures/CyberDragon/grub-bg.png "$IMG/boot/grub/cyberdragon-bg.png" 2>/dev/null || true

echo "[*] grub.cfg (default = toRAM cepat)"
cat > "$IMG/boot/grub/grub.cfg" <<'EOF'
set default=0
set timeout=8
insmod all_video
insmod gfxterm
insmod png
if background_image /boot/grub/cyberdragon-bg.png ; then
  set color_normal=cyan/black
  set color_highlight=black/cyan
fi

menuentry "CyberDragon OS  --  Live (Cepat / toRAM)" {
    linux /live/vmlinuz boot=live components toram quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live + Persistence" {
    linux /live/vmlinuz boot=live components persistence quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live (failsafe)" {
    linux /live/vmlinuz boot=live components nomodeset noapic nolapic nosplash
    initrd /live/initrd.img
}
EOF

echo "[*] Build ISO (grub-mkrescue BIOS+UEFI hybrid)"
chmod +x "$BUILD/xorriso-wrap.sh"
grub-mkrescue --xorriso="$BUILD/xorriso-wrap.sh" -o "$BUILD/cyberdragon-os-slim.iso" "$IMG" -- -volid CYBERDRAGON

echo "[*] SELESAI:"; ls -lh "$BUILD/cyberdragon-os-slim.iso"; file "$BUILD/cyberdragon-os-slim.iso"
chown -R zyr:zyr "$BUILD"
echo DONE_SLIM_ISO
