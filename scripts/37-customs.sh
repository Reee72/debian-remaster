#!/bin/bash
# 37 — "Bea Cukai" download scanner: hasil download masuk BrowserStorage (terisolasi),
#      dipindai ClamAV; aman -> Storage utama, bahaya -> Quarantine. Bisa di-ON/OFF user.
set -e
export DEBIAN_FRONTEND=noninteractive

echo "[*] 1. Install ClamAV + inotify + notify"
apt-get install -y clamav clamav-freshclam inotify-tools libnotify-bin

echo "[*] 2. Update database virus (freshclam) — sekali, biar offline di ISO"
systemctl stop clamav-freshclam 2>/dev/null || true
freshclam || echo "   (freshclam gagal/parsial — DB bisa diupdate lagi saat online)"

echo "[*] 3. Watcher 'bea cukai' -> /usr/local/bin/cyberdragon-customs-watch"
cat > /usr/local/bin/cyberdragon-customs-watch <<'WATCH'
#!/bin/bash
# Pantau BrowserStorage; setiap file download selesai -> scan -> pindah sesuai hasil.
BROWSER="$HOME/BrowserStorage"
MAIN="$HOME/Storage"
QUAR="$HOME/Quarantine"
mkdir -p "$BROWSER" "$MAIN" "$QUAR"
notify(){ command -v notify-send >/dev/null && notify-send -a "Bea Cukai" "$@"; }
scan_one(){
  local f="$1"; local b; b="$(basename "$f")"
  [ -f "$f" ] || return
  case "$b" in *.part|*.crdownload|*.tmp|*.partial) return;; esac   # download belum selesai
  sleep 1
  notify "🔍 Memindai unduhan" "$b sedang diperiksa…"
  if clamscan --no-summary --infected "$f" | grep -q "FOUND"; then
     local v; v="$(clamscan --no-summary "$f" | awk '/FOUND/{print $2}' | head -1)"
     mv -f "$f" "$QUAR/" 2>/dev/null
     notify -u critical "⛔ DITAHAN Bea Cukai" "$b terdeteksi ancaman ($v) → dikarantina."
  else
     mv -f "$f" "$MAIN/" 2>/dev/null
     notify "✅ LOLOS Bea Cukai" "$b aman → dipindah ke Storage utama."
  fi
}
notify "🛡️ Bea Cukai aktif" "Unduhan akan diperiksa sebelum masuk Storage utama."
inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$BROWSER" | while read -r file; do
  scan_one "$file"
done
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
