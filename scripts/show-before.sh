#!/bin/bash
clear
fastfetch
echo
echo "========== DEFAULT APT SOURCES (stock Debian 13 trixie) =========="
grep -vE '^#|^$' /etc/apt/sources.list
echo
echo "========== PENTEST / FORENSIC TOOLS (BEFORE) =========="
for t in nmap rustscan msfconsole caido autopsy mmls adaptixserver; do
  printf "  %-14s : " "$t"; command -v "$t" || echo "NOT INSTALLED"
done
echo
echo "   CyberDragon OS remaster  |  baseline captured $(date '+%Y-%m-%d %H:%M')"
echo
exec bash
