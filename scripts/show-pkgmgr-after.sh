#!/bin/bash
clear
echo "######  PACKAGE MANAGER  -  AFTER (CyberDragon OS)  ######"
echo
echo "=== /etc/apt/sources.list  (Kartolo mirror, pure Debian) ==="
grep -vE '^#|^$' /etc/apt/sources.list
echo
echo "=== /etc/apt/sources.list.d/kali.list ==="
grep -vE '^#|^$' /etc/apt/sources.list.d/kali.list
echo
echo "=== /etc/apt/preferences.d/kali.pref  (Kali pinned = 50) ==="
grep -vE '^#' /etc/apt/preferences.d/kali.pref
echo
echo "=== PROOF: Debian preferred, Kali low-priority fallback ==="
apt-cache policy nmap | sed -n '1,9p'
echo
exec bash
