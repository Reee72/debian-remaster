#!/bin/bash
# Restore CyberDragon desktop look from backup, but WITHOUT the dock (toolbar)
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
BK=/home/zyr/Pictures/remaster-doc/cyberdragon-dconf-backup.ini

echo "[*] restoring settings from backup"
dconf load / < "$BK"

echo "[*] keep dock OFF (user request): enable only desktop-icons + arc-menu"
gnome-extensions disable dash-to-dock@micxgx.gmail.com 2>/dev/null || true
gnome-extensions enable ding@rastersoft.com 2>/dev/null || true
gnome-extensions enable arcmenu@arcmenu.com 2>/dev/null || true
# force enabled-extensions list without dash-to-dock
gsettings set org.gnome.shell enabled-extensions "['ding@rastersoft.com', 'arcmenu@arcmenu.com']"

echo "[OK] desktop restored (no dock). State:"
echo "  wallpaper   = $(gsettings get org.gnome.desktop.background picture-uri)"
echo "  color-scheme= $(gsettings get org.gnome.desktop.interface color-scheme)"
echo "  accent      = $(gsettings get org.gnome.desktop.interface accent-color)"
echo "  icons       = $(gsettings get org.gnome.desktop.interface icon-theme)"
echo "  buttons     = $(gsettings get org.gnome.desktop.wm.preferences button-layout)"
echo "  extensions  = $(gsettings get org.gnome.shell enabled-extensions)"
