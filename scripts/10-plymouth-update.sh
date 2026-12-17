#!/bin/bash
# Update Plymouth to use the real CyberDragon emblem + dark splash bg
set -e
C=/home/zyr/Pictures/CyberDragon
SH=/usr/share/cyberdragon
TH=/usr/share/plymouth/themes/cyberdragon
mkdir -p "$SH"
cp -f "$C/wallpaper.png"      "$SH/wallpaper.png"
cp -f "$C/emblem-logo.png"    "$SH/emblem-logo.png"
cp -f "$C/bootlogo-real.png"  "$SH/bootlogo-real.png"
chmod 644 "$SH"/*.png

# dark splash background (plain, matches mockup)
convert -size 1920x1200 radial-gradient:"#0b1a33"-"#02040c" "$TH/bg.png"
# real logo
cp -f "$C/bootlogo-real.png" "$TH/logo.png"

/usr/sbin/plymouth-set-default-theme -R cyberdragon >/dev/null 2>&1
echo "[OK] plymouth updated with real emblem; default: $(/usr/sbin/plymouth-set-default-theme)"
