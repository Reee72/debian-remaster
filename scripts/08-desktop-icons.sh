#!/bin/bash
# ============================================================
#  CyberDragon OS · 08 — Aktifkan ikon desktop (DING) + atur ikon
# ============================================================
# Create CyberDragon desktop launcher icons (run as zyr)
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
DESK=/home/zyr/Desktop
DOCS=/home/zyr/CyberDragon-Docs
mkdir -p "$DESK" "$DOCS"

cat > "$DOCS/README.txt" <<'EOF'
   CYBERDRAGON OS
   Security through the digital frontier

   Toolset:
     - nmap, rustscan        (network scanning)
     - metasploit-framework  (exploitation)
     - caido, caido-cli      (web security proxy)
     - sleuthkit, autopsy    (digital forensics)
     - adaptixc2             (command & control)

   Base: Debian 13 (trixie) via Kartolo mirror + pinned Kali.
EOF

mk() {  # name  exec  icon  file
  cat > "$DESK/$4" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Exec=$2
Icon=$3
Terminal=false
EOF
  chmod +x "$DESK/$4"
  gio set "$DESK/$4" metadata::trusted true 2>/dev/null || true
}

mk "File System" "nautilus /"            "drive-harddisk"      filesystem.desktop
mk "Documentation" "nautilus $DOCS"      "help-contents"       documentation.desktop

echo "[*] Desktop launchers created:"; ls -la "$DESK"
echo "[OK] desktop icons done"
