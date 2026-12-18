#!/bin/bash
# ============================================================
#  CyberDragon OS · 22 — Buat dock kategori (launcher per kategori)
# ============================================================
set -e
install -m755 /home/zyr/Pictures/remaster-doc/scripts/cd-catmenu /usr/local/bin/cd-catmenu
APP=/usr/share/applications
mkcat(){ cat > "$APP/$4" <<EOF
[Desktop Entry]
Type=Application
Name=$1
Icon=$2
Exec=/usr/local/bin/cd-catmenu "$3" "$1"
Terminal=false
EOF
}
mkcat "Pentest"   "security-high"          "X-Pentest"                cyberdragon-cat-pentest.desktop
mkcat "Internet"  "applications-internet"  "Network"                  cyberdragon-cat-internet.desktop
mkcat "Office"    "applications-office"    "Office"                   cyberdragon-cat-office.desktop
mkcat "System"    "applications-system"    "System|Settings|Security" cyberdragon-cat-system.desktop
mkcat "Utilities" "applications-accessories" "Utility"                cyberdragon-cat-utility.desktop
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] category launchers created"; ls "$APP"/cyberdragon-cat-*.desktop
