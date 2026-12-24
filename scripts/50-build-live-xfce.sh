#!/bin/bash
# 50 - Rakit ISO Live CyberDragon (XFCE) dari Debian 13 baru.
# Tidak menyalin sistem yang sedang berjalan, jadi akun/file pribadi tidak ikut.
# Pakai: sudo bash 50-build-live-xfce.sh <folder berisi *.deb dan modul/>
set -euo pipefail
SRC="$(cd "${1:?folder paket}" && pwd)"
W=/var/tmp/cdlive; R=$W/root; I=$W/image
MIRROR=${MIRROR:-http://kartolo.sby.datautama.net.id/debian}
SEC=${SEC:-http://kartolo.sby.datautama.net.id/debian-security}
[ "$(id -u)" = 0 ] || { echo "perlu root"; exit 1; }
umask 022
exec > >(tee "$SRC/build.log") 2>&1
lepas() { for m in dev/pts dev proc sys; do mountpoint -q "$R/$m" && umount "$R/$m"; done; true; }
trap lepas EXIT
lepas
if mount | grep -q " $W/"; then echo "masih ada mount di $W, berhenti"; exit 1; fi
rm -rf --one-file-system "$W"; mkdir -p "$I/live" "$I/boot/grub"

echo "[1/6] Alat perakit"
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends debootstrap squashfs-tools xorriso mtools grub-pc-bin grub-efi-amd64-bin

echo "    ambil aset tema dari sistem ini"
tar czf "$SRC/aset.tgz" -C / usr/share/cyberdragon usr/share/plymouth/themes/cyberdragon boot/grub/themes/cyberdragon

echo "[2/6] Debian dasar"
debootstrap --variant=minbase --include=ca-certificates trixie "$R" "$MIRROR"
cat > "$R/etc/apt/sources.list" <<S
deb $MIRROR trixie main contrib non-free-firmware
deb $MIRROR trixie-updates main contrib non-free-firmware
deb $SEC trixie-security main contrib non-free-firmware
S
cat > "$R/etc/dpkg/dpkg.cfg.d/ringan" <<'S'
path-exclude=/usr/share/doc/*
path-include=/usr/share/doc/*/copyright
path-exclude=/usr/share/man/*
path-exclude=/usr/share/locale/*
path-include=/usr/share/locale/id/*
path-include=/usr/share/locale/locale.alias
S
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod 755 "$R/usr/sbin/policy-rc.d"
echo cyberdragon > "$R/etc/hostname"
printf '127.0.0.1 localhost\n127.0.1.1 cyberdragon\n' > "$R/etc/hosts"
mount -t proc proc "$R/proc"; mount -t sysfs sys "$R/sys"
mount --bind /dev "$R/dev"; mount --bind /dev/pts "$R/dev/pts"
mkdir -p "$R/pkg"; cp "$SRC"/*.deb "$R/pkg/"
rm -f "$R/etc/resolv.conf"; cp -L /etc/resolv.conf "$R/etc/resolv.conf"
# tema: hanya aset, bukan data pengguna
tar xzf "$SRC/aset.tgz" -C "$R" --no-same-owner usr/share/cyberdragon usr/share/plymouth/themes/cyberdragon

echo "[3/6] Desktop XFCE + fitur"
in_root() { chroot "$R" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive "$@"; }
in_root apt-get update
in_root apt-get install -y --no-install-recommends \
  linux-image-amd64 live-boot live-boot-initramfs-tools systemd-sysv dbus-user-session dbus-x11 \
  sudo locales nano less bash-completion iproute2 iputils-ping curl wget kmod procps \
  network-manager network-manager-gnome wpasupplicant firmware-iwlwifi firmware-realtek \
  firmware-atheros firmware-brcm80211 \
  xserver-xorg-core xserver-xorg-input-libinput xserver-xorg-video-fbdev xserver-xorg-video-vesa \
  xinit xterm libgl1-mesa-dri fonts-dejavu-core fonts-noto-color-emoji \
  xfce4-notifyd xfce4-screenshooter mousepad thunar-volman thunar-archive-plugin xarchiver \
  gvfs udisks2 polkitd mate-polkit pipewire-pulse wireplumber pavucontrol librsvg2-common \
  plymouth firefox-esr tor torsocks proxychains4 zstd
in_root bash -c 'apt-get install -y --no-install-recommends /pkg/*.deb'

echo "[4/6] Modul kernel, akun, branding"
sed -i '/^OnlyShowIn=/d' "$R"/etc/xdg/autostart/polkit-mate*.desktop || true
mkdir -p "$R/usr/src/cyberdragon-1.0.0"; cp "$SRC/modul/cyberdragon.c" "$R/usr/src/cyberdragon-1.0.0/"; echo "obj-m += cyberdragon.o" > "$R/usr/src/cyberdragon-1.0.0/Makefile"
KV=$(basename "$(ls -d "$R"/lib/modules/* | sort -V | tail -1)")
# bangun modul lalu buang compiler-nya, supaya ISO tetap kecil
in_root apt-get install -y --no-install-recommends make gcc "linux-headers-$KV"
in_root bash -c "cp -r /usr/src/cyberdragon-1.0.0 /tmp/m && make -C /lib/modules/$KV/build M=/tmp/m modules && install -D -m644 /tmp/m/cyberdragon.ko /lib/modules/$KV/updates/cyberdragon.ko && depmod $KV && rm -rf /tmp/m" \
  && echo cyberdragon > "$R/etc/modules-load.d/cyberdragon.conf" || echo "PERINGATAN: modul kernel gagal dibangun"
in_root apt-get purge -y make gcc "linux-headers-$KV"
in_root apt-get autoremove -y --purge
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="CyberDragon OS"/; s/^NAME=.*/NAME="CyberDragon OS"/' "$R/usr/lib/os-release"
sed -i 's/^strict_chain/#strict_chain/; s/^#dynamic_chain/dynamic_chain/; s/^socks4.*9050/socks5 127.0.0.1 9050/' "$R/etc/proxychains4.conf"
echo 'en_US.UTF-8 UTF-8' > "$R/etc/locale.gen"; in_root locale-gen; echo LANG=en_US.UTF-8 > "$R/etc/default/locale"
for d in BrowserStorage Storage Quarantine; do mkdir -p "$R/etc/skel/$d"; done
mkdir -p "$R/etc/skel/.config"
printf 'XDG_DOWNLOAD_DIR="$HOME/BrowserStorage"\nXDG_DOCUMENTS_DIR="$HOME/Storage"\n' > "$R/etc/skel/.config/user-dirs.dirs"
in_root groupadd -f netdev; in_root groupadd -f plugdev
in_root useradd -m -s /bin/bash -G sudo,audio,video,netdev,plugdev cyberdragon
echo 'cyberdragon:cyberdragon' | in_root chpasswd
echo 'deb [trusted=yes] https://reee72.github.io/debian-remaster/apt stable main' > "$R/etc/apt/sources.list.d/cyberdragon.list"
# database virus diunduh saat Bea Cukai diaktifkan, bukan setiap boot
in_root systemctl mask clamav-freshclam-once.service clamav-freshclam-once.timer || true
ln -sf /usr/share/zoneinfo/Asia/Jakarta "$R/etc/localtime"; echo Asia/Jakarta > "$R/etc/timezone"
mkdir -p "$R/etc/lightdm/lightdm.conf.d"
printf '[Seat:*]\ngreeter-hide-users=false\n' > "$R/etc/lightdm/lightdm.conf.d/50-cyberdragon.conf"
for s in tor clamav-freshclam NetworkManager-wait-online apt-daily.timer apt-daily-upgrade.timer man-db.timer; do in_root systemctl disable "$s" || true; done
echo 'COMPRESS=zstd' > "$R/etc/initramfs-tools/conf.d/ringan"
in_root plymouth-set-default-theme cyberdragon || true
in_root update-initramfs -u -k "$KV"

echo "[5/6] Bersih-bersih + kompres"
in_root apt-get clean
cp "$R/boot/vmlinuz-$KV" "$I/live/vmlinuz"; cp "$R/boot/initrd.img-$KV" "$I/live/initrd.img"
lepas
rm -rf "$R"/pkg "$R"/var/lib/apt/lists/* "$R"/tmp/* "$R"/usr/sbin/policy-rc.d "$R"/boot/initrd.img* "$R"/root/.bash_history "$R"/etc/ssh/ssh_host_*
: > "$R/etc/machine-id"
ln -sf /run/NetworkManager/resolv.conf "$R/etc/resolv.conf"
for m in proc sys dev; do if mountpoint -q "$R/$m"; then echo "mount $m masih menempel, berhenti"; exit 1; fi; done
if [ "$(ls "$R/home")" != cyberdragon ]; then echo "ada akun lain di ISO, berhenti"; exit 1; fi
find "$R/var/log" -type f -delete
touch "$R/etc/.updated" "$R/var/.updated"   # lewati ldconfig dkk saat boot
du -sm "$R"/usr "$R"/var
mksquashfs "$R" "$I/live/filesystem.squashfs" -comp zstd -Xcompression-level 19 -b 1M -noappend -no-progress

echo "[6/6] ISO"
tar xzf "$SRC/aset.tgz" -O boot/grub/themes/cyberdragon/background.png > "$I/boot/grub/bg.png"
cat > "$I/boot/grub/grub.cfg" <<'S'
set default=0
set timeout=3
insmod all_video
insmod gfxterm
insmod png
set gfxmode=auto
terminal_output gfxterm
background_image /boot/grub/bg.png
set color_normal=cyan/black
set color_highlight=black/cyan
menuentry "CyberDragon OS - Live" {
  linux /live/vmlinuz boot=live quiet splash
  initrd /live/initrd.img
}
menuentry "CyberDragon OS - Live + Persistence" {
  linux /live/vmlinuz boot=live persistence quiet splash
  initrd /live/initrd.img
}
menuentry "CyberDragon OS - Live (mode aman)" {
  linux /live/vmlinuz boot=live nomodeset nosplash
  initrd /live/initrd.img
}
S
grub-mkrescue -o "$W/cyberdragon-os-xfce.iso" "$I" -- -volid CYBERDRAGON
cp "$W/cyberdragon-os-xfce.iso" "$SRC/"
(cd "$SRC" && sha256sum cyberdragon-os-xfce.iso | tee cyberdragon-os-xfce.iso.sha256)
ls -l "$I/live" "$SRC/cyberdragon-os-xfce.iso"
echo SELESAI-BUILD
