#!/bin/bash
# GDM login background (CyberDragon, image 2 look) via gresource. Reversible (keeps .orig backup).
set -e
C=/home/zyr/Pictures/CyberDragon
SH=/usr/share/cyberdragon
install -d "$SH"
cp -f "$C/gdm-bg.png" "$SH/gdm-bg.png"; chmod 644 "$SH/gdm-bg.png"

# ensure compiler present
if ! command -v glib-compile-resources >/dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get install -y libglib2.0-dev-bin >/dev/null 2>&1 || apt-get install -y libglib2.0-dev >/dev/null 2>&1
fi

# clean greeter (no banner/logo) to match image 2
cat > /etc/dconf/db/gdm.d/10-cyberdragon <<'EOF'
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
EOF
dconf update

THEME=/usr/share/gnome-shell/gnome-shell-theme.gresource
WORK=/tmp/gdm-theme
rm -rf "$WORK"; mkdir -p "$WORK"; cd "$WORK"
for r in $(gresource list "$THEME"); do
  rel="${r#/org/gnome/shell/theme/}"
  mkdir -p "$(dirname "$rel")"
  gresource extract "$THEME" "$r" > "$rel"
done
cp -f "$SH/gdm-bg.png" cyberdragon-gdm.png

for css in gnome-shell-dark.css gnome-shell-light.css gnome-shell.css; do
  [ -f "$css" ] && cat >> "$css" <<'CSS'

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

[ -f "${THEME}.cyberdragon.orig" ] || cp -a "$THEME" "${THEME}.cyberdragon.orig"
glib-compile-resources --target="$THEME" --sourcedir=. cyberdragon.gresource.xml
echo "[OK] GDM background installed. Backup: ${THEME}.cyberdragon.orig"
ls -la "$THEME" "${THEME}.cyberdragon.orig"
