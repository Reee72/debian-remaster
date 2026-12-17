#!/bin/bash
# GDM login-screen logo + dark greeter (safe, dconf db method)
set -e
install -d /etc/dconf/db/gdm.d
cat > /etc/dconf/db/gdm.d/10-cyberdragon <<'EOF'
[org/gnome/login-screen]
logo='/usr/share/cyberdragon/emblem-logo.png'
banner-message-enable=true
banner-message-text='CYBERDRAGON OS  —  Security through the digital frontier'

[org/gnome/desktop/interface]
color-scheme='prefer-dark'
EOF
dconf update
echo "[OK] GDM logo + banner set"
cat /etc/dconf/db/gdm.d/10-cyberdragon
