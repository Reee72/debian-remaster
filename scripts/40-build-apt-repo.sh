#!/bin/bash
# ============================================================================
# Bangun paket .deb CyberDragon + APT repo (untuk sudo apt update/upgrade)
# Jalankan dari root repo: bash scripts/40-build-apt-repo.sh
# Output: apt/  (pool + dists)  -> di-serve lewat GitHub Pages
# ============================================================================
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
PKG="$REPO/packaging"
OUT="$REPO/apt"
POOL="$OUT/pool/main"
DIST="$OUT/dists/stable"
BIN="$DIST/main/binary-amd64"
EXTID="cyberdragon-dock@cyberdragon.os"

echo ">> Bersihkan output lama"
rm -rf "$OUT"
mkdir -p "$POOL" "$BIN"

echo ">> Rakit paket cyberdragon-dock (ekstensi + ikon, path sistem)"
DEXT="$PKG/cyberdragon-dock/usr/share/gnome-shell/extensions/$EXTID"
mkdir -p "$DEXT" "$PKG/cyberdragon-dock/usr/share/cyberdragon/icons"
cp "$REPO/extension/$EXTID/"{extension.js,metadata.json,stylesheet.css} "$DEXT/"
# perbaiki path pribadi -> path sistem
sed -i "s#/home/zyr/Pictures/CyberDragon/icons#/usr/share/cyberdragon/icons#g" "$DEXT/extension.js"
sed -i "s#/home/zyr/Pictures/CyberDragon/emblem-logo.png#/usr/share/cyberdragon/emblem-logo.png#g" "$DEXT/extension.js"
cp "$REPO/assets/icons/"*.png "$PKG/cyberdragon-dock/usr/share/cyberdragon/icons/"
cp "$REPO/assets/logos/emblem-logo.png" "$PKG/cyberdragon-dock/usr/share/cyberdragon/emblem-logo.png"

echo ">> Set izin file"
# executable: wrapper launcher + binary customs
chmod 0755 "$PKG/cyberdragon-launchers/usr/local/bin/"* \
           "$PKG/cyberdragon-customs/usr/local/bin/"*
# maintainer scripts harus executable
find "$PKG" \( -path '*/DEBIAN/postinst' -o -path '*/DEBIAN/prerm' -o -path '*/DEBIAN/postrm' -o -path '*/DEBIAN/preinst' \) -exec chmod 0755 {} +
chmod 0755 "$PKG/cyberdragon-xfce/usr/bin/"*
# non-executable lainnya
find "$PKG" -path '*/DEBIAN/control' -exec chmod 0644 {} +
find "$PKG" -name '*.desktop' -exec chmod 0644 {} +
find "$PKG" -name '*.service' -exec chmod 0644 {} +
find "$PKG" -path '*/usr/share/*' -type f -exec chmod 0644 {} +

echo ">> Build tiap paket .deb"
for d in cyberdragon-launchers cyberdragon-dock cyberdragon-xfce cyberdragon-customs cyberdragon-kernel-dkms cyberdragon-caido cyberdragon-adaptix cyberdragon-desktop; do
  ver=$(awk -F': ' '/^Version:/{print $2}' "$PKG/$d/DEBIAN/control")
  out="$POOL/${d}_${ver}_all.deb"
  # versi yang sudah pernah terbit tidak dibuat ulang, supaya hash-nya tetap
  if ! git -C "$REPO" show "HEAD:apt/pool/main/${out##*/}" > "$out" 2>/dev/null; then
    dpkg-deb --root-owner-group --build "$PKG/$d" "$out"
  fi
  echo "   -> $out"
done

echo ">> Index paket (Packages / Packages.gz)"
cd "$OUT"
dpkg-scanpackages --arch amd64 pool/main /dev/null > "$BIN/Packages"
gzip -9c "$BIN/Packages" > "$BIN/Packages.gz"

echo ">> Buat Release (dengan hash)"
cd "$DIST"
{
  echo "Origin: CyberDragon OS"
  echo "Label: CyberDragon OS"
  echo "Suite: stable"
  echo "Codename: stable"
  echo "Architectures: amd64"
  echo "Components: main"
  echo "Description: CyberDragon OS - repo update resmi"
  echo "Date: $(date -Ru | sed 's/+0000/GMT/')"
  echo "MD5Sum:"
  for f in main/binary-amd64/Packages main/binary-amd64/Packages.gz; do
    printf " %s %16d %s\n" "$(md5sum "$f" | cut -d' ' -f1)" "$(stat -c%s "$f")" "$f"
  done
  echo "SHA256:"
  for f in main/binary-amd64/Packages main/binary-amd64/Packages.gz; do
    printf " %s %16d %s\n" "$(sha256sum "$f" | cut -d' ' -f1)" "$(stat -c%s "$f")" "$f"
  done
} > Release

echo ">> SELESAI. Isi repo:"
find "$OUT" -type f | sed "s#$REPO/##"
