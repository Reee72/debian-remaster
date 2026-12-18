#!/bin/bash
# ============================================================
#  CyberDragon OS · 05b — Pasang AdaptixC2 (hasil build) ke /opt + ikon dock
# ============================================================
# Install AdaptixC2 (server + client + extenders) to /opt + launchers + dock icon
set -e
SRC=/home/zyr/build/AdaptixC2
DST=/opt/adaptixc2
echo "[*] Installing to $DST"
mkdir -p "$DST"
cp -a "$SRC"/dist/* "$DST"/
cp -f "$SRC"/AdaptixClient/Resources/SyncLogo.png "$DST"/adaptix.png 2>/dev/null || true

echo "[*] Creating symlinks"
ln -sf "$DST"/adaptixserver /usr/local/bin/adaptixserver
ln -sf "$DST"/AdaptixClient /usr/local/bin/adaptixclient

echo "[*] Creating desktop entry (dock icon)"
cat > /usr/share/applications/adaptixc2.desktop <<EOF
[Desktop Entry]
Name=AdaptixC2 Client
GenericName=C2 Framework
Comment=Adaptix Command & Control Framework
Exec=/opt/adaptixc2/AdaptixClient
Icon=/opt/adaptixc2/adaptix.png
Terminal=false
Type=Application
Categories=Security;Network;System;
EOF

echo "[*] Verify"
ls -la "$DST"
echo "--- server version ---"; /usr/local/bin/adaptixserver -h 2>&1 | head -3
echo "--- extenders ---"; ls "$DST"/extenders
echo "[OK] adaptix installed"
