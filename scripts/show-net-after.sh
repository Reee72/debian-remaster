#!/bin/bash
clear
echo "######  NETWORK CONFIG  -  AFTER (CyberDragon OS)  ######"
echo
echo "=== Anonymity / VPN tools (installed) ==="
printf "  %-12s : %s\n" "tor"        "$(tor --version 2>/dev/null | head -1)"
printf "  %-12s : %s\n" "proxychains" "proxychains4 (ng) -> Tor"
printf "  %-12s : %s\n" "openvpn"    "$(openvpn --version 2>/dev/null | head -1 | cut -d' ' -f1-2)"
printf "  %-12s : %s\n" "wireguard"  "$(wg --version 2>/dev/null)"
printf "  %-12s : %s\n" "nm-openvpn" "$(dpkg-query -W -f='${Version}' network-manager-openvpn-gnome 2>/dev/null)"
echo
echo "=== Tor service ==="; printf "  status: "; systemctl is-active tor
echo "=== proxychains routing ==="; grep -E "^socks5|^dynamic_chain" /etc/proxychains4.conf | sed 's/^/  /'
echo
echo "=== Anonymity proof (real IP vs Tor exit IP) ==="
printf "  Real IP     : "; timeout 12 curl -s https://api.ipify.org || echo "(no net)"; echo
printf "  Via Tor     : "; timeout 30 proxychains4 -q curl -s https://api.ipify.org 2>/dev/null || echo "(tor circuit building)"; echo
echo
exec bash
