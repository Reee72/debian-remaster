#!/bin/bash
# ============================================================
#  CyberDragon OS · 23 — Atur jaringan: Tor + proxychains, VPN, IP/DNS manual
# ============================================================
# Network config: VPN (OpenVPN/WireGuard) + Anonymity (Tor + proxychains) + manual-config prereqs
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing packages"
apt-get install -y \
  tor proxychains4 torsocks \
  openvpn wireguard wireguard-tools network-manager-openvpn-gnome \
  net-tools dnsutils 2>&1 | tail -12

echo "[*] Configuring proxychains4 -> route via Tor (socks5 127.0.0.1:9050)"
PC=/etc/proxychains4.conf
[ -f "$PC.cyberdragon.bak" ] || cp -a "$PC" "$PC.cyberdragon.bak"
# enable dynamic_chain (comment strict), ensure tor socks5 proxy
sed -i 's/^strict_chain/#strict_chain/' "$PC"
grep -q '^dynamic_chain' "$PC" || sed -i 's/^#dynamic_chain/dynamic_chain/' "$PC"
# replace default socks4 9050 with socks5 (Tor)
sed -i 's|^socks4\s*127.0.0.1\s*9050|socks5 127.0.0.1 9050|' "$PC"
grep -q '^socks5 127.0.0.1 9050' "$PC" || echo 'socks5 127.0.0.1 9050' >> "$PC"

echo "[*] Enabling Tor service"
systemctl enable --now tor 2>&1 | tail -2 || true
sleep 2
systemctl is-active tor && echo "tor active" || echo "tor not active yet"

echo
echo "[*] Verify:"
echo "  tor:        $(tor --version 2>/dev/null | head -1)"
echo "  proxychains:$(proxychains4 2>&1 | head -1)"
echo "  openvpn:    $(openvpn --version 2>/dev/null | head -1)"
echo "  wireguard:  $(wg --version 2>/dev/null)"
echo "  proxychains tail:"; tail -3 "$PC"
echo "[OK] network config done"
