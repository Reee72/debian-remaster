#!/bin/bash
# ============================================================
#  CyberDragon OS · 04d — Pasang Caido (web proxy): versi desktop + CLI
# ============================================================
# 04d — Caido (web security proxy): desktop .deb (GUI + dock icon) + CLI binary
set -e
export DEBIAN_FRONTEND=noninteractive
VER=0.60.0
BASE=https://caido.download/releases/v${VER}
TMP=/tmp/caido-dl
mkdir -p "$TMP"; cd "$TMP"

echo "[*] Downloading Caido desktop .deb (v${VER})"
curl -fL# "${BASE}/caido-desktop-v${VER}-linux-x86_64.deb" -o caido-desktop.deb
echo "[*] Installing caido-desktop"
apt-get install -y ./caido-desktop.deb

echo "[*] Downloading Caido CLI (v${VER})"
curl -fL# "${BASE}/caido-cli-v${VER}-linux-x86_64.tar.gz" -o caido-cli.tgz
tar xzf caido-cli.tgz
CLIBIN=$(find "$TMP" -maxdepth 2 -name 'caido-cli' -type f | head -1)
install -m755 "$CLIBIN" /usr/local/bin/caido-cli

echo
echo "[*] Verify:"
dpkg -s caido-desktop 2>/dev/null | grep -E '^Package|^Version' || echo "(desktop pkg name may differ)"
command -v caido caido-desktop caido-cli 2>/dev/null
/usr/local/bin/caido-cli --version 2>&1 | head -2 || true
echo "[OK] 04d caido done"
