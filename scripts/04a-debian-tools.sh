#!/bin/bash
# ============================================================
#  CyberDragon OS · 04a — Pasang tools dari Debian: nmap, Sleuth Kit, Autopsy
# ============================================================
# 04a — nmap + sleuthkit + autopsy from pure Debian (Kartolo). Probe rustscan deps from Kali.
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing nmap, sleuthkit, autopsy (Debian main)"
apt-get install -y nmap sleuthkit autopsy
echo
echo "[*] Versions:"
nmap --version | head -1
echo "sleuthkit: $(mmls -V 2>&1 | head -1)"
dpkg -s autopsy 2>/dev/null | grep -E '^Version'
echo
echo "[*] PROBE: what would Kali's rustscan pull in? (simulation only, nothing installed)"
apt-get install -y --simulate -t kali-rolling rustscan 2>&1 | grep -E 'Inst|would be|Unable' | head -20 || true
echo "[OK] 04a done"
