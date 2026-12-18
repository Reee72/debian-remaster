#!/bin/bash
# ============================================================
#  CyberDragon OS · 24 — Ganti background layar login GDM (versi aman anti-lockout)
# ============================================================
# Apply CyberDragon GDM login background (optimized, rebuilt from clean original). Reversible.
set -e
SH=/usr/share/cyberdragon
echo "[*] optimizing background to 1280x800"
convert "$SH/gdm-bg.png" -resize 1280x800^ -gravity center -extent 1280x800 -strip -quality 92 "$SH/gdm-bg-opt.png"
ls -la "$SH/gdm-bg-opt.png"

T=/usr/share/gnome-shell/gnome-shell-theme.gresource
[ -f "${T}.cyberdragon.orig" ] || cp -a "$T" "${T}.cyberdragon.orig"
SRC="${T}.cyberdragon.orig"   # always rebuild from the clean original

WORK=/tmp/gdm-theme2; rm -rf "$WORK"; mkdir -p "$WORK"; cd "$WORK"
for r in $(gresource list "$SRC"); do
  rel="${r#/org/gnome/shell/theme/}"
  mkdir -p "$(dirname "$rel")"
  gresource extract "$SRC" "$r" > "$rel"
done
cp -f "$SH/gdm-bg-opt.png" cyberdragon-gdm.png

for css in gnome-shell-dark.css gnome-shell-light.css gnome-shell.css; do
  [ -f "$css" ] || continue
  cat >> "$css" <<'CSS'

/* CyberDragon login background */
#lockDialogGroup {
  background: #04070f url('resource:///org/gnome/shell/theme/cyberdragon-gdm.png');
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
}
CSS
done

{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<gresources><gresource prefix="/org/gnome/shell/theme">'
  find . -type f | sed 's|^\./||' | while read -r f; do echo "  <file>$f</file>"; done
  echo '</gresource></gresources>'
} > cyberdragon.gresource.xml

glib-compile-resources --target="$T" --sourcedir=. cyberdragon.gresource.xml
echo "[OK] GDM dragon background applied."
ls -la "$T"
gresource list "$T" | grep -i cyberdragon
