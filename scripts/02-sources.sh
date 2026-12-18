#!/bin/bash
# ============================================================
#  CyberDragon OS · 02 — Atur repositori APT: Debian (mirror Kartolo) + Kali (pinned prio 50)
# ============================================================
# 02-sources.sh — CyberDragon OS sources: Kartolo (pure Debian base) + Kali (pinned low)
# Run as root via: pkexec bash 02-sources.sh
set -e
export DEBIAN_FRONTEND=noninteractive
TS=$(date +%Y%m%d-%H%M%S)

echo "[*] Backing up current sources.list -> /etc/apt/sources.list.pre-cyberdragon.$TS"
cp -a /etc/apt/sources.list /etc/apt/sources.list.pre-cyberdragon.$TS

echo "[*] Writing Kartolo-based sources.list (pure Debian 13 trixie)"
cat > /etc/apt/sources.list <<'EOF'
# ============================================================
#  CyberDragon OS  —  Base: Pure Debian 13 (trixie)
#  Mirror: Kartolo / Data Utama (Surabaya, ID)
# ============================================================
deb http://kartolo.sby.datautama.net.id/debian/ trixie main contrib non-free non-free-firmware
deb http://kartolo.sby.datautama.net.id/debian-security/ trixie-security main contrib non-free non-free-firmware
deb http://kartolo.sby.datautama.net.id/debian/ trixie-updates main contrib non-free non-free-firmware
EOF

echo "[*] Installing Kali archive keyring"
if curl -fsSL https://archive.kali.org/archive-key.asc -o /tmp/kali-key.asc; then
  gpg --dearmor < /tmp/kali-key.asc > /usr/share/keyrings/kali-archive-keyring.gpg
  echo "    [OK] kali keyring installed"
else
  echo "    [WARN] could not fetch kali key"
fi

echo "[*] Writing Kali repo (sources.list.d/kali.list)"
cat > /etc/apt/sources.list.d/kali.list <<'EOF'
# Kali Rolling — pinned LOW (priority 50). Pure Debian always preferred.
# Only pulls packages explicitly requested (apt install X) or Kali-only tools.
deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
EOF

echo "[*] Writing APT pinning (preferences.d/kali.pref)"
cat > /etc/apt/preferences.d/kali.pref <<'EOF'
# Keep the system pure Debian. Kali has very low priority so it never
# upgrades Debian packages or auto-pulls deps; it only serves packages
# you explicitly install.
Package: *
Pin: release o=Kali
Pin-Priority: 50
EOF

echo "[*] apt-get update"
apt-get update

echo
echo "[*] Verification — candidate sources for a Debian pkg (nmap) and pin summary:"
apt-cache policy nmap | head -n 12
echo "[OK] sources configured"
