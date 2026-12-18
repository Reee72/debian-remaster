#!/bin/bash
# ============================================================
#  CyberDragon OS · 06 — Pasang paket tema & ekstensi (Papirus, Arc Menu, dll)
# ============================================================
# Install theming packages for CyberDragon GNOME customization
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing core theming packages"
apt-get install -y \
  gnome-shell-extension-dashtodock \
  gnome-shell-extension-desktop-icons-ng \
  papirus-icon-theme \
  librsvg2-bin \
  plymouth plymouth-themes
echo "[*] Optional extras (tolerant)"
apt-get install -y fonts-orbitron gnome-tweaks 2>/dev/null || echo "   (some optional pkgs skipped)"
echo "[OK] theme packages installed"
rsvg-convert --version | head -1
