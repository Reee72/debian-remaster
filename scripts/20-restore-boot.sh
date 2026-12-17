#!/bin/bash
# Restore CyberDragon boot chain: OS name, GRUB theme, Plymouth. GDM = safe dark greeter (no gresource).
set -e

echo "[*] OS name -> CyberDragon OS"
OSR=/usr/lib/os-release
sed -i 's|^PRETTY_NAME=.*|PRETTY_NAME="CyberDragon OS"|' "$OSR"
sed -i 's|^NAME=.*|NAME="CyberDragon OS"|' "$OSR"
grep -q '^VARIANT=' "$OSR" || echo 'VARIANT="CyberDragon OS"' >> "$OSR"
grep PRETTY_NAME "$OSR"

echo "[*] GRUB theme re-enable"
GB=/etc/default/grub
setkv(){ k="$1"; v="$2"; if grep -qE "^#?${k}=" "$GB"; then sed -i "s|^#\?${k}=.*|${k}=${v}|" "$GB"; else echo "${k}=${v}" >> "$GB"; fi; }
setkv GRUB_THEME "\"/boot/grub/themes/cyberdragon/theme.txt\""
setkv GRUB_GFXMODE "\"1280x800,auto\""
setkv GRUB_GFXPAYLOAD_LINUX "\"keep\""
setkv GRUB_CMDLINE_LINUX_DEFAULT "\"quiet splash\""
/usr/sbin/update-grub 2>&1 | tail -3

echo "[*] Plymouth -> cyberdragon"
/usr/sbin/plymouth-set-default-theme -R cyberdragon
echo "   now: $(/usr/sbin/plymouth-set-default-theme)"

echo "[*] GDM -> dark greeter (safe, no gresource background)"
install -d /etc/dconf/db/gdm.d
cat > /etc/dconf/db/gdm.d/10-cyberdragon <<'EOF'
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
EOF
dconf update

echo "[OK] boot chain restored (CyberDragon). GDM uses safe dark greeter."
