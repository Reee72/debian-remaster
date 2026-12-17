#!/bin/bash
# Revert boot-chain (GRUB, Plymouth, GDM, OS name) to STOCK for BEFORE screenshots.
# All reversible via re-running the apply scripts later.
set -e

echo "[*] OS name -> Debian (restore os-release backup)"
[ -f /usr/lib/os-release.cyberdragon.bak ] && cp -f /usr/lib/os-release.cyberdragon.bak /usr/lib/os-release
grep PRETTY_NAME /usr/lib/os-release

echo "[*] GRUB -> stock (restore /etc/default/grub backup)"
[ -f /etc/default/grub.cyberdragon.bak ] && cp -f /etc/default/grub.cyberdragon.bak /etc/default/grub
/usr/sbin/update-grub 2>&1 | tail -3

echo "[*] Plymouth -> ceratopsian (Debian default, rebuild initramfs)"
/usr/sbin/plymouth-set-default-theme -R ceratopsian
echo "   now: $(/usr/sbin/plymouth-set-default-theme)"

echo "[*] GDM -> stock (restore original gresource + remove dconf tweak)"
T=/usr/share/gnome-shell/gnome-shell-theme.gresource
[ -f "${T}.cyberdragon.orig" ] && cp -f "${T}.cyberdragon.orig" "$T"
rm -f /etc/dconf/db/gdm.d/10-cyberdragon
dconf update

echo "[OK] boot chain reverted to stock. Reboot now to capture BEFORE screens."
