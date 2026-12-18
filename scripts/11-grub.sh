#!/bin/bash
# ============================================================
#  CyberDragon OS · 11 — Pasang tema GRUB naga (menu boot)
# ============================================================
# CyberDragon GRUB theme (reversible; backs up /etc/default/grub)
set -e
C=/home/zyr/Pictures/CyberDragon
TH=/boot/grub/themes/cyberdragon
mkdir -p "$TH"
cp -f "$C/grub-bg.png" "$TH/background.png"

cat > "$TH/theme.txt" <<'EOF'
desktop-image: "background.png"
desktop-color: "#02040c"
title-text: ""
message-color: "#9fb3c8"
terminal-box: "terminal_box_*.png"
+ boot_menu {
  left = 9%
  top = 34%
  width = 48%
  height = 48%
  item_color = "#9fb3c8"
  selected_item_color = "#2ad7ef"
  item_height = 32
  item_spacing = 10
  item_padding = 6
}
EOF

GB=/etc/default/grub
[ -f "$GB.cyberdragon.bak" ] || cp -a "$GB" "$GB.cyberdragon.bak"

setkv(){ key="$1"; val="$2"; if grep -qE "^#?${key}=" "$GB"; then sed -i "s|^#\?${key}=.*|${key}=${val}|" "$GB"; else echo "${key}=${val}" >> "$GB"; fi; }
setkv GRUB_THEME "\"$TH/theme.txt\""
setkv GRUB_GFXMODE "\"1280x800,auto\""
setkv GRUB_GFXPAYLOAD_LINUX "\"keep\""
setkv GRUB_CMDLINE_LINUX_DEFAULT "\"quiet splash\""

echo "[*] /etc/default/grub relevant lines:"; grep -E "GRUB_THEME|GRUB_GFXMODE|GRUB_CMDLINE_LINUX_DEFAULT|GRUB_GFXPAYLOAD" "$GB"
echo "[*] update-grub"
/usr/sbin/update-grub 2>&1 | tail -6
echo "[OK] grub theme installed"
