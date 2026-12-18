#!/bin/bash
# ============================================================
#  CyberDragon OS · 26 — Pasang Tor Browser resmi (download + verifikasi GPG)
# ============================================================
# Install official Tor Browser (verified) to /opt, owned by zyr for self-update.
set -e
V=16.0.4
BASE=https://dist.torproject.org/torbrowser/$V
F=tor-browser-linux-x86_64-$V.tar.xz
TMP=/tmp/tordl; rm -rf "$TMP"; mkdir -p "$TMP"; cd "$TMP"

echo "[*] Downloading $F + signature"
curl -fL# "$BASE/$F" -o "$F"
curl -fL# "$BASE/$F.asc" -o "$F.asc"

echo "[*] Fetching Tor Browser Developers signing key + verifying"
export GNUPGHOME="$TMP/gnupg"; mkdir -p "$GNUPGHOME"; chmod 700 "$GNUPGHOME"
KEY=EF6E286DDA85EA2A4BA7DE684E2C6E8793298290
ok=0
gpg --auto-key-locate nodefault,wkd --locate-keys torbrowser@torproject.org 2>/dev/null && ok=1
if [ $ok -ne 1 ]; then
  for ks in hkps://keys.openpgp.org hkps://keyserver.ubuntu.com; do
    gpg --keyserver "$ks" --recv-keys "$KEY" 2>/dev/null && ok=1 && break
  done
fi
if [ $ok -eq 1 ] && gpg --verify "$F.asc" "$F" 2>&1 | grep -q "Good signature"; then
  echo "[OK] GPG signature VERIFIED (Good signature)"
else
  echo "[ABORT] Could not verify signature (key fetch/verify failed). Not installing unverified browser."
  exit 2
fi

echo "[*] Extracting to /opt/tor-browser"
rm -rf /opt/tor-browser; mkdir -p /opt/tor-browser
tar -xJf "$F" -C /opt/tor-browser --strip-components=1
chown -R zyr:zyr /opt/tor-browser
echo "[OK] Tor Browser $V installed to /opt/tor-browser"
ls /opt/tor-browser
