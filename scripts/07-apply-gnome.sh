#!/bin/bash
# ============================================================
#  CyberDragon OS · 07 — Terapkan tampilan GNOME: gelap, teal, wallpaper, animasi off
# ============================================================
# Apply CyberDragon GNOME look (run as user zyr, NOT root)
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
WP=file:///home/zyr/Pictures/CyberDragon/wallpaper.png

echo "[*] Wallpaper + dark + accent + icons"
gsettings set org.gnome.desktop.background picture-uri "$WP"
gsettings set org.gnome.desktop.background picture-uri-dark "$WP"
gsettings set org.gnome.desktop.background picture-options 'zoom'
gsettings set org.gnome.desktop.background primary-color '#050a1c'
gsettings set org.gnome.desktop.screensaver picture-uri "$WP"
gsettings set org.gnome.desktop.screensaver picture-options 'zoom'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface accent-color 'teal'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'

echo "[*] Enable extensions (dock + desktop icons) for next login"
gsettings set org.gnome.shell disable-user-extensions false
gsettings set org.gnome.shell enabled-extensions "['dash-to-dock@micxgx.gmail.com', 'ding@rastersoft.com']"

echo "[*] Configure Dash-to-Dock (right side, CyberDragon style)"
dconf write /org/gnome/shell/extensions/dash-to-dock/dock-position "'RIGHT'"
dconf write /org/gnome/shell/extensions/dash-to-dock/extend-height true
dconf write /org/gnome/shell/extensions/dash-to-dock/dash-max-icon-size 42
dconf write /org/gnome/shell/extensions/dash-to-dock/transparency-mode "'FIXED'"
dconf write /org/gnome/shell/extensions/dash-to-dock/background-opacity 0.30
dconf write /org/gnome/shell/extensions/dash-to-dock/custom-theme-shrink true
dconf write /org/gnome/shell/extensions/dash-to-dock/show-apps-at-top true
dconf write /org/gnome/shell/extensions/dash-to-dock/running-indicator-style "'DOTS'"
dconf write /org/gnome/shell/extensions/dash-to-dock/apply-custom-theme true

echo "[*] Configure Desktop Icons (DING)"
dconf write /org/gnome/shell/extensions/ding/show-home true
dconf write /org/gnome/shell/extensions/ding/show-trash true
dconf write /org/gnome/shell/extensions/ding/icon-size "'standard'"

echo "[*] try live-enable (works only if shell already scanned them)"
gnome-extensions enable dash-to-dock@micxgx.gmail.com 2>/dev/null && echo "  dock live-enabled" || echo "  dock will load after re-login"
gnome-extensions enable ding@rastersoft.com 2>/dev/null && echo "  ding live-enabled" || echo "  ding will load after re-login"
echo "[OK] gnome look applied"
