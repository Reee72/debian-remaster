#!/bin/bash
# 39 — Ganti nama kategori (tema Cyber Dragon), pasang attr, update watcher anti-bypass.
set -e
export DEBIAN_FRONTEND=noninteractive
EXT=/usr/share/gnome-shell/extensions/cyberdragon-dock@cyberdragon.os/extension.js

echo "[*] 1. Pasang attr (xattr untuk cap scan)"
apt-get install -y attr

echo "[*] 2. Ganti label kategori dock (tema Cyber Dragon)"
sed -i \
 -e "s/label: 'Cybersecurity'/label: 'Cyber Destruction'/" \
 -e "s/label: 'Network'/label: 'Cyber Eksploring'/" \
 -e "s/label: 'Applications'/label: 'Cyber Fusion'/" \
 -e "s/label: 'System'/label: 'Cyber RevySystem'/" \
 -e "s/label: 'Utilities'/label: 'Cyber Repair'/" \
 "$EXT"
echo "   label sekarang:"; grep -oE "label: '[^']+'" "$EXT"

echo "[*] 3. Ganti nama kategori Pentest (Arc Menu) -> Cyber Destruction"
for D in /usr/share/desktop-directories/Pentest.directory; do
  [ -f "$D" ] && sed -i "s/^Name=.*/Name=Cyber Destruction/" "$D" && echo "   $D -> Cyber Destruction"
done

echo "[*] 4. Update watcher Bea Cukai (anti-bypass: pantau Storage + cap xattr)"
cat > /usr/local/bin/cyberdragon-customs-watch <<'WATCH'
#!/bin/bash
BROWSER="$HOME/BrowserStorage"; MAIN="$HOME/Storage"; QUAR="$HOME/Quarantine"; MARK="user.beacukai"
mkdir -p "$BROWSER" "$MAIN" "$QUAR"
notify(){ command -v notify-send >/dev/null && notify-send -a "Bea Cukai" "$@"; }
is_partial(){ case "$1" in *.part|*.crdownload|*.tmp|*.partial) return 0;; *) return 1;; esac; }
scan_gate(){
  local f="$1" b; b="$(basename "$f")"; [ -f "$f" ] || return
  is_partial "$b" && return; sleep 1
  notify "🔍 Memindai" "$b sedang diperiksa…"
  if clamscan --no-summary --infected "$f" | grep -q "FOUND"; then
     mv -f "$f" "$QUAR/" 2>/dev/null; notify -u critical "⛔ DITAHAN Bea Cukai" "$b berbahaya → dikarantina."
  else
     setfattr -n "$MARK" -v ok "$f" 2>/dev/null; mv -f "$f" "$MAIN/" 2>/dev/null
     notify "✅ LOLOS Bea Cukai" "$b aman → Storage utama."
  fi
}
pull_back(){
  local f="$1" b; b="$(basename "$f")"; [ -f "$f" ] || return
  is_partial "$b" && return
  getfattr -n "$MARK" "$f" >/dev/null 2>&1 && return
  notify "↩️ Lewat Bea Cukai dulu" "$b diperiksa sebelum boleh di Storage."
  mv -f "$f" "$BROWSER/" 2>/dev/null
}
notify "🛡️ Bea Cukai aktif" "Unduhan & transfer diperiksa sebelum masuk Storage utama."
( inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$BROWSER" | while read -r f; do scan_gate "$f"; done ) &
( inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$MAIN"    | while read -r f; do pull_back "$f"; done ) &
wait
WATCH
chmod +x /usr/local/bin/cyberdragon-customs-watch

echo "[OK] rename + attr + watcher anti-bypass selesai."
