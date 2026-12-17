#!/bin/bash
clear
echo "######  CyberDragon OS  -  NETWORK SCANNING TOOLS  ######"
echo
echo "=== nmap ==="; nmap --version | head -2
echo
echo "=== rustscan ==="; rustscan --version 2>&1 | head -1
echo
echo "=== LIVE DEMO: rustscan quick scan of localhost ==="
rustscan -a 127.0.0.1 --ulimit 5000 -g 2>/dev/null || rustscan -a 127.0.0.1 -g
echo
echo "(nmap + rustscan installed $(date '+%Y-%m-%d %H:%M'))"
echo
exec bash
