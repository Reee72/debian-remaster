#!/bin/bash
# ============================================================
#  CyberDragon OS · 15b — Perbaiki launcher Pentest (pakai skrip pembungkus terminal)
# ============================================================
set -e
APP=/usr/share/applications
BIN=/usr/local/bin

# wrapper scripts (quoting lives here, not in .desktop)
cat > $BIN/cd-nmap <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Nmap" -e bash -c 'echo "== Nmap network scanner =="; nmap --version; echo; echo "Usage: nmap [options] <target>"; echo; exec bash'
EOF
cat > $BIN/cd-rustscan <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "RustScan" -e bash -c 'echo "== RustScan =="; rustscan --version; echo; echo "Usage: rustscan -a <target>"; echo; exec bash'
EOF
cat > $BIN/cd-metasploit <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#ff5555" -title "Metasploit" -e bash -c 'msfconsole; exec bash'
EOF
cat > $BIN/cd-autopsy <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Autopsy" -e bash -c 'echo "== Autopsy forensic browser =="; echo "Open the shown URL in a browser:"; autopsy; exec bash'
EOF
cat > $BIN/cd-sleuthkit <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Sleuth Kit" -e bash -c 'echo "== The Sleuth Kit =="; mmls -V; echo; echo "Tools: mmls fls icat fsstat blkcat ils istat"; echo; exec bash'
EOF
chmod +x $BIN/cd-nmap $BIN/cd-rustscan $BIN/cd-metasploit $BIN/cd-autopsy $BIN/cd-sleuthkit

mkentry() { # name icon exec file
cat > "$APP/$4" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Icon=$2
Exec=$3
Terminal=false
Categories=X-Pentest;
EOF
}
mkentry "Nmap"       "network-wired"  "$BIN/cd-nmap"       cyberdragon-nmap.desktop
mkentry "RustScan"   "network-wired"  "$BIN/cd-rustscan"   cyberdragon-rustscan.desktop
mkentry "Metasploit" "security-high"  "$BIN/cd-metasploit" cyberdragon-metasploit.desktop
mkentry "Autopsy"    "drive-harddisk" "$BIN/cd-autopsy"    cyberdragon-autopsy.desktop
mkentry "Sleuth Kit" "drive-harddisk" "$BIN/cd-sleuthkit"  cyberdragon-sleuthkit.desktop

update-desktop-database "$APP" 2>/dev/null || true
echo "[*] validation:"
for f in $APP/cyberdragon-*.desktop; do printf "%s: " "$(basename $f)"; desktop-file-validate "$f" && echo OK; done
echo "[OK] launchers fixed"
