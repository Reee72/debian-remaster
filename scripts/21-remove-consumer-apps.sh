#!/bin/bash
# ============================================================
#  CyberDragon OS · 21 — Hapus aplikasi konsumer yang tak dibutuhkan
# ============================================================
# Remove consumer apps not needed for pentest (core DE kept intact)
set -e
export DEBIAN_FRONTEND=noninteractive
PKGS="gnome-calendar gnome-contacts gnome-maps gnome-text-editor gnome-music totem shotwell gnome-snapshot gnome-sound-recorder gnome-weather gnome-clocks gnome-characters loupe gnome-tour evolution simple-scan gnome-font-viewer malcontent-gui"
echo "[*] removing: $PKGS"
apt-get remove -y $PKGS 2>&1 | tail -15
echo "[OK] consumer apps removed"
