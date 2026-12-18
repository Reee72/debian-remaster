#!/bin/bash
# ============================================================
#  CyberDragon OS · 04c — Pasang Metasploit Framework (installer resmi Rapid7)
# ============================================================
# 04c — Metasploit Framework via official Rapid7 omnibus (self-contained, no dep mixing)
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Fetching Rapid7 msfinstall"
curl -fsSL https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/config/templates/metasploit-framework-wrappers/msfupdate.erb -o /tmp/msfinstall
chmod 755 /tmp/msfinstall
echo "[*] Running msfinstall (adds Rapid7 apt repo + installs metasploit-framework)"
/tmp/msfinstall
echo
echo "[*] Verifying msfconsole binary"
command -v msfconsole && ls -la /opt/metasploit-framework/bin/ | head -5
echo "[OK] 04c metasploit installed"
