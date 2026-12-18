#!/bin/bash
# ============================================================
#  CyberDragon OS · 09 — Pasang tema Plymouth naga (splash saat booting)
# ============================================================
# Install CyberDragon Plymouth boot splash (run as root via pkexec)
set -e
A=/home/zyr/Pictures/remaster-doc/assets
C=/home/zyr/Pictures/CyberDragon
TH=/usr/share/plymouth/themes/cyberdragon
mkdir -p "$TH"
cp -f "$C/boot-bg.png"  "$TH/bg.png"
cp -f "$C/bootlogo.png" "$TH/logo.png"
cp -f "$C/barfill.png"  "$TH/barfill.png"
cp -f "$C/bartrack.png" "$TH/bartrack.png"
cp -f "$A/cyberdragon.script"   "$TH/"
cp -f "$A/cyberdragon.plymouth" "$TH/"

PREV=$(/usr/sbin/plymouth-set-default-theme 2>/dev/null || echo "(none)")
echo "[*] previous plymouth theme: $PREV" | tee /root/cyberdragon-plymouth-prev.txt
echo "[*] setting cyberdragon theme + rebuilding initramfs (this takes a bit)"
/usr/sbin/plymouth-set-default-theme -R cyberdragon
echo "[*] now default: $(/usr/sbin/plymouth-set-default-theme)"
echo "[OK] plymouth installed"
