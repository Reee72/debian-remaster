#!/bin/bash
# Backup CyberDragon desktop look, then revert to stock GNOME (live) for BEFORE screenshots
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
BK=/home/zyr/Pictures/remaster-doc/cyberdragon-dconf-backup.ini

echo "[*] backing up current settings -> $BK"
dconf dump / > "$BK"
echo "    saved $(wc -l < "$BK") lines"

echo "[*] disabling extensions (dock + desktop icons + arc menu) live"
gnome-extensions disable arcmenu@arcmenu.com 2>/dev/null || true
gnome-extensions disable dash-to-dock@micxgx.gmail.com 2>/dev/null || true
gnome-extensions disable ding@rastersoft.com 2>/dev/null || true

echo "[*] resetting appearance to GNOME defaults"
gsettings reset org.gnome.desktop.background picture-uri
gsettings reset org.gnome.desktop.background picture-uri-dark
gsettings reset org.gnome.desktop.background picture-options
gsettings reset org.gnome.desktop.background primary-color
gsettings reset org.gnome.desktop.screensaver picture-uri
gsettings reset org.gnome.desktop.screensaver picture-options
gsettings reset org.gnome.desktop.interface color-scheme
gsettings reset org.gnome.desktop.interface accent-color
gsettings reset org.gnome.desktop.interface icon-theme
gsettings reset org.gnome.desktop.interface enable-animations
gsettings reset org.gnome.desktop.interface enable-hot-corners
gsettings reset org.gnome.desktop.wm.preferences button-layout

echo "[OK] reverted to stock GNOME. Current state:"
echo "  wallpaper   = $(gsettings get org.gnome.desktop.background picture-uri)"
echo "  color-scheme= $(gsettings get org.gnome.desktop.interface color-scheme)"
echo "  accent      = $(gsettings get org.gnome.desktop.interface accent-color)"
echo "  icons       = $(gsettings get org.gnome.desktop.interface icon-theme)"
echo "  buttons     = $(gsettings get org.gnome.desktop.wm.preferences button-layout)"
echo "  extensions  = $(gsettings get org.gnome.shell enabled-extensions)"
