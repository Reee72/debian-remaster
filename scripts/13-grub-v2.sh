#!/bin/bash
# GRUB theme v2 — match CyberDragon mockup (image 1)
set -e
C=/home/zyr/Pictures/CyberDragon
TH=/boot/grub/themes/cyberdragon
mkdir -p "$TH"
cp -f "$C/grub-bg2.png" "$TH/background.png"

cat > "$TH/theme.txt" <<'EOF'
desktop-image: "background.png"
desktop-image-scale-method: "stretch"
desktop-color: "#030810"
title-text: ""
message-color: "#9fb3c8"
message-bg-color: "#030810"

+ boot_menu {
  left = 21%
  top = 29%
  width = 38%
  height = 46%
  item_color = "#cfe8f5"
  selected_item_color = "#2ad7ef"
  item_height = 42
  item_spacing = 12
  item_padding = 10
  item_icon_space = 12
  icon_width = 24
  icon_height = 24
}

+ label {
  left = 21%
  top = 80%
  width = 38%
  align = "center"
  color = "#7fa8bf"
  text = "Use UP/DOWN to select  -  ENTER to boot  -  E to edit  -  C for command line"
}
EOF
echo "[OK] GRUB theme v2 applied (background + styled menu)"
ls -la "$TH"
