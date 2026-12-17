#!/bin/bash
clear
echo "######  CyberDragon OS  —  APT SOURCES CONFIGURED  ######"
echo
echo "=== /etc/apt/sources.list  (Kartolo mirror, pure Debian 13) ==="
grep -vE '^$' /etc/apt/sources.list
echo
echo "=== /etc/apt/sources.list.d/kali.list ==="
grep -vE '^$' /etc/apt/sources.list.d/kali.list
echo
echo "=== /etc/apt/preferences.d/kali.pref  (pin: Kali = 50) ==="
cat /etc/apt/preferences.d/kali.pref
echo
echo "=== PROOF: Debian preferred, Kali only as low-priority fallback ==="
apt-cache policy nmap | sed -n '1,10p'
echo
echo "(sources configured $(date '+%Y-%m-%d %H:%M'))"
echo
exec bash
