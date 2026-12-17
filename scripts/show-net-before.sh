#!/bin/bash
clear
echo "######  NETWORK CONFIG  -  BEFORE (default)  ######"
echo
echo "=== Anonymity / VPN tools ==="
for t in tor proxychains4 openvpn wg macchanger; do printf "  %-12s : " "$t"; command -v "$t" || echo "NOT INSTALLED"; done
echo
echo "=== Tor service ==="
systemctl is-active tor 2>/dev/null || echo "  inactive / not present"
echo
echo "=== Current network ==="
echo "  Interface/IP:"; ip -brief addr show 2>/dev/null | grep -v "^lo"
echo "  DNS servers:"; grep -E "^nameserver" /etc/resolv.conf 2>/dev/null | sed 's/^/    /'
echo "  Default route:"; ip route 2>/dev/null | grep default | sed 's/^/    /'
echo
exec bash
