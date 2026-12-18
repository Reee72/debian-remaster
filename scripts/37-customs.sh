#!/bin/bash
# 37 — "Bea Cukai" download scanner: hasil download masuk BrowserStorage (terisolasi),
#      dipindai ClamAV; aman -> Storage utama, bahaya -> Quarantine. Bisa di-ON/OFF user.
set -e
export DEBIAN_FRONTEND=noninteractive

echo "[*] 1. Install ClamAV + inotify + notify + attr (penanda xattr)"
apt-get install -y clamav clamav-freshclam inotify-tools libnotify-bin attr

echo "[*] 2. Update database virus (freshclam) — sekali, biar offline di ISO"
systemctl stop clamav-freshclam 2>/dev/null || true
freshclam || echo "   (freshclam gagal/parsial — DB bisa diupdate lagi saat online)"

echo "[*] 3. Watcher 'bea cukai' -> /usr/local/bin/cyberdragon-customs-watch"
cat > /usr/local/bin/cyberdragon-customs-watch <<'WATCH'
#!/bin/bash
# Pantau BrowserStorage (gerbang) DAN Storage utama (tutup jalur bypass transfer).
# File hanya boleh ada di Storage kalau sudah bercap xattr "sudah discan".
BROWSER="$HOME/BrowserStorage"
MAIN="$HOME/Storage"
QUAR="$HOME/Quarantine"
MARK="user.beacukai"
mkdir -p "$BROWSER" "$MAIN" "$QUAR"
notify(){ command -v notify-send >/dev/null && notify-send -a "Bea Cukai" "$@"; }
is_partial(){ case "$1" in *.part|*.crdownload|*.tmp|*.partial) return 0;; *) return 1;; esac; }

# File di BrowserStorage -> scan -> aman: cap + pindah ke Storage; bahaya: karantina
scan_gate(){
  local f="$1" b; b="$(basename "$f")"; [ -f "$f" ] || return
  is_partial "$b" && return
  sleep 1
  notify "🔍 Memindai" "$b sedang diperiksa…"
  if clamscan --no-summary --infected "$f" | grep -q "FOUND"; then
     mv -f "$f" "$QUAR/" 2>/dev/null
     notify -u critical "⛔ DITAHAN Bea Cukai" "$b berbahaya → dikarantina."
  else
     setfattr -n "$MARK" -v ok "$f" 2>/dev/null
     mv -f "$f" "$MAIN/" 2>/dev/null
     notify "✅ LOLOS Bea Cukai" "$b aman → Storage utama."
  fi
}

# File muncul di Storage TANPA cap (hasil transfer/bypass: USB, scp, copy) -> tarik ke gerbang
pull_back(){
  local f="$1" b; b="$(basename "$f")"; [ -f "$f" ] || return
  is_partial "$b" && return
  getfattr -n "$MARK" "$f" >/dev/null 2>&1 && return   # sudah discan -> biarkan
  notify "↩️ Lewat Bea Cukai dulu" "$b diperiksa sebelum boleh di Storage."
  mv -f "$f" "$BROWSER/" 2>/dev/null                   # memicu scan_gate
}

notify "🛡️ Bea Cukai aktif" "Unduhan & transfer diperiksa sebelum masuk Storage utama."
( inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$BROWSER" | while read -r f; do scan_gate "$f"; done ) &
( inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$MAIN"    | while read -r f; do pull_back "$f"; done ) &
wait
WATCH
chmod +x /usr/local/bin/cyberdragon-customs-watch

echo "[*] 4. Toggle ON/OFF -> /usr/local/bin/cyberdragon-customs"
cat > /usr/local/bin/cyberdragon-customs <<'TOG'
#!/bin/bash
SVC=cyberdragon-customs.service
case "$1" in
  on)  systemctl --user enable --now  $SVC && echo "Bea Cukai: AKTIF";;
  off) systemctl --user disable --now $SVC && echo "Bea Cukai: NONAKTIF";;
  status) systemctl --user is-active $SVC;;
  *) echo "pemakaian: cyberdragon-customs {on|off|status}";;
esac
TOG
chmod +x /usr/local/bin/cyberdragon-customs

echo "[*] 5. Service user systemd (jalan di sesi desktop, bisa notif)"
cat > /etc/systemd/user/cyberdragon-customs.service <<'SVC'
[Unit]
Description=CyberDragon Bea Cukai - pemindai unduhan
After=graphical-session.target

[Service]
ExecStart=/usr/local/bin/cyberdragon-customs-watch
Restart=on-failure

[Install]
WantedBy=default.target
SVC
# aktifkan default untuk semua user (bisa dimatikan: cyberdragon-customs off)
mkdir -p /etc/systemd/user/default.target.wants
ln -sf /etc/systemd/user/cyberdragon-customs.service /etc/systemd/user/default.target.wants/cyberdragon-customs.service

echo "[*] 6. Folder storage + arahkan unduhan browser ke BrowserStorage"
setup_home(){
  local H="$1" OWN="$2"
  mkdir -p "$H/BrowserStorage" "$H/Storage" "$H/Quarantine" "$H/.config"
  cat > "$H/.config/user-dirs.dirs" <<D
XDG_DOWNLOAD_DIR="\$HOME/BrowserStorage"
XDG_DESKTOP_DIR="\$HOME/Desktop"
XDG_DOCUMENTS_DIR="\$HOME/Storage"
D
  [ -n "$OWN" ] && chown -R "$OWN:$OWN" "$H/BrowserStorage" "$H/Storage" "$H/Quarantine" "$H/.config/user-dirs.dirs"
}
setup_home /etc/skel ""
setup_home /home/cyberdragon cyberdragon

echo "[*] 7. Launcher toggle di menu (kategori System)"
cat > /usr/share/applications/cyberdragon-customs.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Bea Cukai (Download Scanner)
Comment=Aktif/nonaktifkan pemindaian unduhan CyberDragon
Exec=bash -c 'if [ "$(cyberdragon-customs status)" = active ]; then cyberdragon-customs off; else cyberdragon-customs on; fi; cyberdragon-customs status | zenity --text-info --title="Bea Cukai" 2>/dev/null || true'
Icon=security-high
Terminal=false
Categories=System;Security;Settings;
DESK

echo "[OK] Fitur Bea Cukai terpasang (default aktif; user bisa: cyberdragon-customs off)"
echo "    DB ClamAV: $(ls -la /var/lib/clamav/*.cvd /var/lib/clamav/*.cld 2>/dev/null | wc -l) berkas"
