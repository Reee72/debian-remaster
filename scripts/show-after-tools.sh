#!/bin/bash
clear
fastfetch
echo
echo "========== PENTEST / FORENSIC TOOLS (AFTER) =========="
printf "  %-16s : %s\n" "nmap"          "$(nmap --version 2>/dev/null | head -1)"
printf "  %-16s : %s\n" "rustscan"      "$(rustscan --version 2>/dev/null | head -1)"
printf "  %-16s : %s\n" "metasploit"    "$(msfconsole --version 2>/dev/null | head -1)"
printf "  %-16s : %s\n" "caido"         "desktop $(dpkg-query -W -f='${Version}' caido 2>/dev/null) / cli $(caido-cli --version 2>/dev/null)"
printf "  %-16s : %s\n" "sleuthkit"     "$(mmls -V 2>&1 | head -1)"
printf "  %-16s : %s\n" "autopsy"       "$(dpkg-query -W -f='${Version}' autopsy 2>/dev/null)"
printf "  %-16s : %s\n" "adaptix (C2)"  "$(/usr/local/bin/adaptixserver -h 2>&1 | grep -m1 Adaptix | tr -d '[]=')"
echo
echo "   CyberDragon OS  |  Debian 13 + Kartolo mirror + pinned Kali"
echo "   tools verified $(date '+%Y-%m-%d %H:%M')"
echo
exec bash
