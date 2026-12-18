#!/bin/bash
# ============================================================
#  CyberDragon OS · 25 — Pasang ikon kustom pada dock kategori
# ============================================================
set -e
APP=/usr/share/applications
ICO=/home/zyr/Pictures/CyberDragon/icons
si(){ sed -i "s|^Icon=.*|Icon=$2|" "$APP/$1"; }
si cyberdragon-cat-pentest.desktop  "$ICO/cybersecurity.png"
si cyberdragon-cat-internet.desktop "$ICO/network.png"
si cyberdragon-cat-office.desktop   "$ICO/applications.png"
si cyberdragon-cat-system.desktop   "$ICO/system.png"
si cyberdragon-cat-utility.desktop  "$ICO/utilities.png"
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] dock category icons set:"
grep -H '^Icon=' "$APP"/cyberdragon-cat-*.desktop
