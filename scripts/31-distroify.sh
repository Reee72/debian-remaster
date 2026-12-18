#!/bin/bash
# 31 — Jadikan sistem "generik" (tanpa akun pribadi) untuk ISO sebar:
#   - aset CyberDragon -> /usr/share/cyberdragon (system-wide)
#   - ekstensi dock + path aset -> system-wide
#   - tema/wallpaper/ekstensi -> default sistem (dconf) biar semua user dapat look-nya
#   - buat user generik 'cyberdragon' (sudo) + password
#   - siapkan /etc/{passwd,shadow,group,gshadow} BERSIH (tanpa 'zyr') di /root/cdclean
set -e
SRCHOME=/home/zyr
SHARE=/usr/share/cyberdragon
EXTID=cyberdragon-dock@cyberdragon.os
NEWUSER=cyberdragon
NEWPASS=cyberdragon

echo "[*] 1. Aset -> $SHARE"
mkdir -p "$SHARE/icons"
cp -f "$SRCHOME/Pictures/CyberDragon/wallpaper.png"      "$SHARE/wallpaper.png"
cp -f "$SRCHOME/Pictures/CyberDragon/emblem-logo.png"    "$SHARE/emblem-logo.png"
cp -f "$SRCHOME/Pictures/CyberDragon/icons/"*.png        "$SHARE/icons/"
chmod -R a+rX "$SHARE"

echo "[*] 2. Ekstensi dock -> system-wide + perbaiki path aset"
DEST=/usr/share/gnome-shell/extensions/$EXTID
mkdir -p "$DEST"
cp -f "$SRCHOME/.local/share/gnome-shell/extensions/$EXTID/"* "$DEST/"
sed -i "s#/home/zyr/Pictures/CyberDragon/icons#$SHARE/icons#g; s#/home/zyr/Pictures/CyberDragon/emblem-logo.png#$SHARE/emblem-logo.png#g" "$DEST/extension.js"
chmod -R a+rX "$DEST"
echo "   path aset di extension.js sekarang:"; grep -nE "ICON_DIR|emblem-logo" "$DEST/extension.js" | head

echo "[*] 3. Default tema/look system-wide (dconf)"
mkdir -p /etc/dconf/db/local.d /etc/dconf/profile
cat > /etc/dconf/profile/user <<'P'
user-db:user
system-db:local
P
cat > /etc/dconf/db/local.d/00-cyberdragon <<P
[org/gnome/desktop/background]
picture-uri='file://$SHARE/wallpaper.png'
picture-uri-dark='file://$SHARE/wallpaper.png'
picture-options='zoom'

[org/gnome/desktop/interface]
color-scheme='prefer-dark'
icon-theme='Papirus-Dark'
accent-color='teal'
enable-animations=false
enable-hot-corners=false

[org/gnome/desktop/wm/preferences]
button-layout='appmenu:minimize,maximize,close'

[org/gnome/shell]
enabled-extensions=['ding@rastersoft.com', 'arcmenu@arcmenu.com', '$EXTID']
favorite-apps=['org.gnome.Nautilus.desktop']

[org/gnome/shell/extensions/arcmenu]
menu-layout='Whisker'
P
dconf update
echo "   dconf default tertulis."

echo "[*] 4. Buat user generik '$NEWUSER' (sudo)"
if ! id "$NEWUSER" >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G sudo "$NEWUSER"
fi
echo "$NEWUSER:$NEWPASS" | chpasswd
# bersihkan home user baru dari jejak
rm -rf "/home/$NEWUSER/.cache" "/home/$NEWUSER/.bash_history" "/home/$NEWUSER/.local/share/keyrings" 2>/dev/null || true
chown -R "$NEWUSER:$NEWUSER" "/home/$NEWUSER"

echo "[*] 5. Siapkan /etc bersih (buang 'zyr') -> /root/cdclean"
C=/root/cdclean; mkdir -p "$C"
grep -v '^zyr:' /etc/passwd  > "$C/passwd"
grep -v '^zyr:' /etc/shadow  > "$C/shadow"
# group & gshadow: buang baris grup primer 'zyr' + buang 'zyr' dari daftar anggota
sed -E '/^zyr:/d; s/([,:])zyr,/\1/g; s/,zyr$//; s/:zyr$/:/' /etc/group   > "$C/group"
sed -E '/^zyr:/d; s/([,:])zyr,/\1/g; s/,zyr$//; s/:zyr$/:/' /etc/gshadow > "$C/gshadow"
chmod 644 "$C/passwd" "$C/group"; chmod 640 "$C/shadow" "$C/gshadow"

echo "[*] VERIFIKASI:"
echo "   - 'zyr' di passwd bersih? $(grep -c '^zyr:' "$C/passwd") (harus 0)"
echo "   - '$NEWUSER' ada?        $(grep -c "^$NEWUSER:" "$C/passwd") (harus 1)"
echo "   - '$NEWUSER' di sudo?    $(grep '^sudo:' "$C/group")"
echo "   - '$NEWUSER' punya shadow hash? $(grep "^$NEWUSER:" "$C/shadow" | cut -d: -f2 | cut -c1-4)…"
echo "[OK] distroify selesai (sistem berjalan TIDAK diubah akunnya; perubahan untuk IMAGE)."
