#!/bin/bash
# ============================================================
#  CyberDragon OS · 16 — Masukkan Caido & AdaptixC2 ke kategori Pentest
# ============================================================
set -e
APP=/usr/share/applications
# make Caido + Adaptix appear ONLY under Pentest (like the other tools)
sed -i 's/^Categories=.*/Categories=X-Pentest;/' "$APP/caido.desktop"
sed -i 's/^Categories=.*/Categories=X-Pentest;/' "$APP/adaptixc2.desktop"
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] categories fixed:"
grep ^Categories "$APP/caido.desktop" "$APP/adaptixc2.desktop"
