# 10 · Daftar Script

> Setiap script ditampilkan dengan **judulnya** lalu **isinya** di bawah. File asli ada di [`../scripts/`](../scripts/). Jalankan berurutan (lihat [00 · Prosedur Ringkas](00-prosedur-ringkas.md)). Perintah root lewat `sudo`/`pkexec`.

## 01 — Catat kondisi awal sistem (baseline sebelum remaster)
`scripts/01-baseline.sh`
```bash
#!/bin/bash
# 01-baseline.sh — install baseline utilities (screenshot + prerequisites)
# Run as root via: pkexec bash 01-baseline.sh
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] apt-get update (current/default sources)"
apt-get update -y
echo "[*] Installing baseline utilities"
apt-get install -y --no-install-recommends \
  gnome-screenshot scrot imagemagick fastfetch \
  curl wget gnupg ca-certificates apt-transport-https
echo "[OK] baseline done"
fastfetch --version || true
```

## 02 — Atur repositori APT: Debian (mirror Kartolo) + Kali (pinned prio 50)
`scripts/02-sources.sh`
```bash
#!/bin/bash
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
```

## 04a — Pasang tools dari Debian: nmap, Sleuth Kit, Autopsy
`scripts/04a-debian-tools.sh`
```bash
#!/bin/bash
# 04a — nmap + sleuthkit + autopsy from pure Debian (Kartolo). Probe rustscan deps from Kali.
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing nmap, sleuthkit, autopsy (Debian main)"
apt-get install -y nmap sleuthkit autopsy
echo
echo "[*] Versions:"
nmap --version | head -1
echo "sleuthkit: $(mmls -V 2>&1 | head -1)"
dpkg -s autopsy 2>/dev/null | grep -E '^Version'
echo
echo "[*] PROBE: what would Kali's rustscan pull in? (simulation only, nothing installed)"
apt-get install -y --simulate -t kali-rolling rustscan 2>&1 | grep -E 'Inst|would be|Unable' | head -20 || true
echo "[OK] 04a done"
```

## 04b — Pasang RustScan dari repo Kali (eksplisit, pinned)
`scripts/04b-rustscan.sh`
```bash
#!/bin/bash
# 04b — rustscan from Kali (explicit, pinned). Clean: no extra deps.
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing rustscan from kali-rolling (explicit target release)"
apt-get install -y -t kali-rolling rustscan
echo
echo "[*] rustscan version:"
rustscan --version 2>&1 | head -3 || /usr/bin/rustscan --version 2>&1 | head -3
echo "[OK] 04b done"
```

## 04c — Pasang Metasploit Framework (installer resmi Rapid7)
`scripts/04c-metasploit.sh`
```bash
#!/bin/bash
# 04c — Metasploit Framework via official Rapid7 omnibus (self-contained, no dep mixing)
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Fetching Rapid7 msfinstall"
curl -fsSL https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/config/templates/metasploit-framework-wrappers/msfupdate.erb -o /tmp/msfinstall
chmod 755 /tmp/msfinstall
echo "[*] Running msfinstall (adds Rapid7 apt repo + installs metasploit-framework)"
/tmp/msfinstall
echo
echo "[*] Verifying msfconsole binary"
command -v msfconsole && ls -la /opt/metasploit-framework/bin/ | head -5
echo "[OK] 04c metasploit installed"
```

## 04d — Pasang Caido (web proxy): versi desktop + CLI
`scripts/04d-caido.sh`
```bash
#!/bin/bash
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
```

## 05 — Tambah swap 4 GB sementara (cegah OOM saat build Qt)
`scripts/05-addswap.sh`
```bash
#!/bin/bash
# Temporary 4G swap to prevent OOM during Qt client link. Removed later.
set -e
SW=/swapfile-cyberdragon
if swapon --show | grep -q "$SW"; then echo "[*] swap already on"; free -h; exit 0; fi
echo "[*] Creating 4G swapfile at $SW"
fallocate -l 4G "$SW" || { echo "fallocate failed, trying smaller 2G"; fallocate -l 2G "$SW"; }
chmod 600 "$SW"
mkswap "$SW" >/dev/null
swapon "$SW"
echo "[*] swap enabled:"; free -h; swapon --show
echo "[OK] swap added"
```

## 05b — Pasang AdaptixC2 (hasil build) ke /opt + ikon dock
`scripts/05b-adaptix-install.sh`
```bash
#!/bin/bash
# Install AdaptixC2 (server + client + extenders) to /opt + launchers + dock icon
set -e
SRC=/home/zyr/build/AdaptixC2
DST=/opt/adaptixc2
echo "[*] Installing to $DST"
mkdir -p "$DST"
cp -a "$SRC"/dist/* "$DST"/
cp -f "$SRC"/AdaptixClient/Resources/SyncLogo.png "$DST"/adaptix.png 2>/dev/null || true

echo "[*] Creating symlinks"
ln -sf "$DST"/adaptixserver /usr/local/bin/adaptixserver
ln -sf "$DST"/AdaptixClient /usr/local/bin/adaptixclient

echo "[*] Creating desktop entry (dock icon)"
cat > /usr/share/applications/adaptixc2.desktop <<EOF
[Desktop Entry]
Name=AdaptixC2 Client
GenericName=C2 Framework
Comment=Adaptix Command & Control Framework
Exec=/opt/adaptixc2/AdaptixClient
Icon=/opt/adaptixc2/adaptix.png
Terminal=false
Type=Application
Categories=Security;Network;System;
EOF

echo "[*] Verify"
ls -la "$DST"
echo "--- server version ---"; /usr/local/bin/adaptixserver -h 2>&1 | head -3
echo "--- extenders ---"; ls "$DST"/extenders
echo "[OK] adaptix installed"
```

## 06 — Pasang paket tema & ekstensi (Papirus, Arc Menu, dll)
`scripts/06-theme-pkgs.sh`
```bash
#!/bin/bash
# Install theming packages for CyberDragon GNOME customization
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing core theming packages"
apt-get install -y \
  gnome-shell-extension-dashtodock \
  gnome-shell-extension-desktop-icons-ng \
  papirus-icon-theme \
  librsvg2-bin \
  plymouth plymouth-themes
echo "[*] Optional extras (tolerant)"
apt-get install -y fonts-orbitron gnome-tweaks 2>/dev/null || echo "   (some optional pkgs skipped)"
echo "[OK] theme packages installed"
rsvg-convert --version | head -1
```

## 07 — Terapkan tampilan GNOME: gelap, teal, wallpaper, animasi off
`scripts/07-apply-gnome.sh`
```bash
#!/bin/bash
# Apply CyberDragon GNOME look (run as user zyr, NOT root)
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
WP=file:///home/zyr/Pictures/CyberDragon/wallpaper.png

echo "[*] Wallpaper + dark + accent + icons"
gsettings set org.gnome.desktop.background picture-uri "$WP"
gsettings set org.gnome.desktop.background picture-uri-dark "$WP"
gsettings set org.gnome.desktop.background picture-options 'zoom'
gsettings set org.gnome.desktop.background primary-color '#050a1c'
gsettings set org.gnome.desktop.screensaver picture-uri "$WP"
gsettings set org.gnome.desktop.screensaver picture-options 'zoom'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface accent-color 'teal'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'

echo "[*] Enable extensions (dock + desktop icons) for next login"
gsettings set org.gnome.shell disable-user-extensions false
gsettings set org.gnome.shell enabled-extensions "['dash-to-dock@micxgx.gmail.com', 'ding@rastersoft.com']"

echo "[*] Configure Dash-to-Dock (right side, CyberDragon style)"
dconf write /org/gnome/shell/extensions/dash-to-dock/dock-position "'RIGHT'"
dconf write /org/gnome/shell/extensions/dash-to-dock/extend-height true
dconf write /org/gnome/shell/extensions/dash-to-dock/dash-max-icon-size 42
dconf write /org/gnome/shell/extensions/dash-to-dock/transparency-mode "'FIXED'"
dconf write /org/gnome/shell/extensions/dash-to-dock/background-opacity 0.30
dconf write /org/gnome/shell/extensions/dash-to-dock/custom-theme-shrink true
dconf write /org/gnome/shell/extensions/dash-to-dock/show-apps-at-top true
dconf write /org/gnome/shell/extensions/dash-to-dock/running-indicator-style "'DOTS'"
dconf write /org/gnome/shell/extensions/dash-to-dock/apply-custom-theme true

echo "[*] Configure Desktop Icons (DING)"
dconf write /org/gnome/shell/extensions/ding/show-home true
dconf write /org/gnome/shell/extensions/ding/show-trash true
dconf write /org/gnome/shell/extensions/ding/icon-size "'standard'"

echo "[*] try live-enable (works only if shell already scanned them)"
gnome-extensions enable dash-to-dock@micxgx.gmail.com 2>/dev/null && echo "  dock live-enabled" || echo "  dock will load after re-login"
gnome-extensions enable ding@rastersoft.com 2>/dev/null && echo "  ding live-enabled" || echo "  ding will load after re-login"
echo "[OK] gnome look applied"
```

## 08 — Aktifkan ikon desktop (DING) + atur ikon
`scripts/08-desktop-icons.sh`
```bash
#!/bin/bash
# Create CyberDragon desktop launcher icons (run as zyr)
export XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
DESK=/home/zyr/Desktop
DOCS=/home/zyr/CyberDragon-Docs
mkdir -p "$DESK" "$DOCS"

cat > "$DOCS/README.txt" <<'EOF'
   CYBERDRAGON OS
   Security through the digital frontier

   Toolset:
     - nmap, rustscan        (network scanning)
     - metasploit-framework  (exploitation)
     - caido, caido-cli      (web security proxy)
     - sleuthkit, autopsy    (digital forensics)
     - adaptixc2             (command & control)

   Base: Debian 13 (trixie) via Kartolo mirror + pinned Kali.
EOF

mk() {  # name  exec  icon  file
  cat > "$DESK/$4" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Exec=$2
Icon=$3
Terminal=false
EOF
  chmod +x "$DESK/$4"
  gio set "$DESK/$4" metadata::trusted true 2>/dev/null || true
}

mk "File System" "nautilus /"            "drive-harddisk"      filesystem.desktop
mk "Documentation" "nautilus $DOCS"      "help-contents"       documentation.desktop

echo "[*] Desktop launchers created:"; ls -la "$DESK"
echo "[OK] desktop icons done"
```

## 09 — Pasang tema Plymouth naga (splash saat booting)
`scripts/09-plymouth.sh`
```bash
#!/bin/bash
# Install CyberDragon Plymouth boot splash (run as root via pkexec)
set -e
A=/home/zyr/Pictures/remaster-doc/assets
C=/home/zyr/Pictures/CyberDragon
TH=/usr/share/plymouth/themes/cyberdragon
mkdir -p "$TH"
cp -f "$C/boot-bg.png"  "$TH/bg.png"
cp -f "$C/bootlogo.png" "$TH/logo.png"
cp -f "$C/barfill.png"  "$TH/barfill.png"
cp -f "$C/bartrack.png" "$TH/bartrack.png"
cp -f "$A/cyberdragon.script"   "$TH/"
cp -f "$A/cyberdragon.plymouth" "$TH/"

PREV=$(/usr/sbin/plymouth-set-default-theme 2>/dev/null || echo "(none)")
echo "[*] previous plymouth theme: $PREV" | tee /root/cyberdragon-plymouth-prev.txt
echo "[*] setting cyberdragon theme + rebuilding initramfs (this takes a bit)"
/usr/sbin/plymouth-set-default-theme -R cyberdragon
echo "[*] now default: $(/usr/sbin/plymouth-set-default-theme)"
echo "[OK] plymouth installed"
```

## 11 — Pasang tema GRUB naga (menu boot)
`scripts/11-grub.sh`
```bash
#!/bin/bash
# CyberDragon GRUB theme (reversible; backs up /etc/default/grub)
set -e
C=/home/zyr/Pictures/CyberDragon
TH=/boot/grub/themes/cyberdragon
mkdir -p "$TH"
cp -f "$C/grub-bg.png" "$TH/background.png"

cat > "$TH/theme.txt" <<'EOF'
desktop-image: "background.png"
desktop-color: "#02040c"
title-text: ""
message-color: "#9fb3c8"
terminal-box: "terminal_box_*.png"
+ boot_menu {
  left = 9%
  top = 34%
  width = 48%
  height = 48%
  item_color = "#9fb3c8"
  selected_item_color = "#2ad7ef"
  item_height = 32
  item_spacing = 10
  item_padding = 6
}
EOF

GB=/etc/default/grub
[ -f "$GB.cyberdragon.bak" ] || cp -a "$GB" "$GB.cyberdragon.bak"

setkv(){ key="$1"; val="$2"; if grep -qE "^#?${key}=" "$GB"; then sed -i "s|^#\?${key}=.*|${key}=${val}|" "$GB"; else echo "${key}=${val}" >> "$GB"; fi; }
setkv GRUB_THEME "\"$TH/theme.txt\""
setkv GRUB_GFXMODE "\"1280x800,auto\""
setkv GRUB_GFXPAYLOAD_LINUX "\"keep\""
setkv GRUB_CMDLINE_LINUX_DEFAULT "\"quiet splash\""

echo "[*] /etc/default/grub relevant lines:"; grep -E "GRUB_THEME|GRUB_GFXMODE|GRUB_CMDLINE_LINUX_DEFAULT|GRUB_GFXPAYLOAD" "$GB"
echo "[*] update-grub"
/usr/sbin/update-grub 2>&1 | tail -6
echo "[OK] grub theme installed"
```

## 15 — Buat kategori menu 'Pentest' + launcher tools
`scripts/15-pentest-branding.sh`
```bash
#!/bin/bash
# Pentest menu category + tool launchers + OS rename to CyberDragon OS
set -e
APP=/usr/share/applications
TERM='xterm -fa Monospace -fs 11 -bg black -fg #22d3ee'

# --- Pentest category directory ---
cat > /usr/share/desktop-directories/Pentest.directory <<'EOF'
[Desktop Entry]
Type=Directory
Name=Pentest
Comment=Penetration Testing & Digital Forensics
Icon=security-high
EOF

# --- menu merge so GMenu/Arc Menu shows the Pentest category ---
install -d /etc/xdg/menus/applications-merged
cat > /etc/xdg/menus/applications-merged/cyberdragon-pentest.menu <<'EOF'
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/1.0/menu.dtd">
<Menu>
  <Name>Applications</Name>
  <Menu>
    <Name>Pentest</Name>
    <Directory>Pentest.directory</Directory>
    <Include>
      <And><Category>X-Pentest</Category></And>
    </Include>
  </Menu>
</Menu>
EOF

mklauncher() { # name  icon  termcmd  file
cat > "$APP/$4" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Icon=$2
Exec=$TERM -title "$1" -e bash -c '$3; echo; exec bash'
Terminal=false
Categories=X-Pentest;
EOF
}

mklauncher "Nmap"        "network-wired"     "echo '== Nmap network scanner =='; nmap --version; echo; echo 'Usage: nmap [options] <target>'"  cyberdragon-nmap.desktop
mklauncher "RustScan"    "network-wired"     "echo '== RustScan =='; rustscan --version; echo; echo 'Usage: rustscan -a <target>'"             cyberdragon-rustscan.desktop
mklauncher "Metasploit"  "security-high"     "msfconsole"                                                                                          cyberdragon-metasploit.desktop
mklauncher "Autopsy"     "drive-harddisk"    "echo '== Autopsy forensic browser =='; echo 'Starting... open the shown URL in a browser'; autopsy" cyberdragon-autopsy.desktop
mklauncher "Sleuth Kit"  "drive-harddisk"    "echo '== The Sleuth Kit =='; mmls -V; echo; echo 'Tools: mmls fls icat fsstat blkcat ils istat'"    cyberdragon-sleuthkit.desktop

# --- add Caido + Adaptix (GUI) to Pentest category ---
for d in caido.desktop adaptixc2.desktop; do
  f="$APP/$d"
  [ -f "$f" ] || continue
  if grep -q '^Categories=' "$f"; then
    grep -q 'X-Pentest' "$f" || sed -i 's/^Categories=.*/&X-Pentest;/' "$f"
  else
    echo 'Categories=X-Pentest;' >> "$f"
  fi
done

update-desktop-database "$APP" 2>/dev/null || true

# --- Rename OS to CyberDragon OS ---
OSR=/usr/lib/os-release
[ -f "${OSR}.cyberdragon.bak" ] || cp -a "$OSR" "${OSR}.cyberdragon.bak"
sed -i 's|^PRETTY_NAME=.*|PRETTY_NAME="CyberDragon OS"|' "$OSR"
sed -i 's|^NAME=.*|NAME="CyberDragon OS"|' "$OSR"
grep -q '^VARIANT=' "$OSR" || echo 'VARIANT="CyberDragon OS"' >> "$OSR"

echo "[OK] pentest category + launchers + OS rename done"
echo "--- os-release ---"; grep -E 'PRETTY_NAME|^NAME' "$OSR"
echo "--- pentest launchers ---"; ls "$APP"/cyberdragon-*.desktop
```

## 15b — Perbaiki launcher Pentest (skrip pembungkus terminal)
`scripts/15b-fix-launchers.sh`
```bash
#!/bin/bash
set -e
APP=/usr/share/applications
BIN=/usr/local/bin

# wrapper scripts (quoting lives here, not in .desktop)
cat > $BIN/cd-nmap <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Nmap" -e bash -c 'echo "== Nmap network scanner =="; nmap --version; echo; echo "Usage: nmap [options] <target>"; echo; exec bash'
EOF
cat > $BIN/cd-rustscan <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "RustScan" -e bash -c 'echo "== RustScan =="; rustscan --version; echo; echo "Usage: rustscan -a <target>"; echo; exec bash'
EOF
cat > $BIN/cd-metasploit <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#ff5555" -title "Metasploit" -e bash -c 'msfconsole; exec bash'
EOF
cat > $BIN/cd-autopsy <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Autopsy" -e bash -c 'echo "== Autopsy forensic browser =="; echo "Open the shown URL in a browser:"; autopsy; exec bash'
EOF
cat > $BIN/cd-sleuthkit <<'EOF'
#!/bin/bash
exec xterm -fa Monospace -fs 11 -bg black -fg "#22d3ee" -title "Sleuth Kit" -e bash -c 'echo "== The Sleuth Kit =="; mmls -V; echo; echo "Tools: mmls fls icat fsstat blkcat ils istat"; echo; exec bash'
EOF
chmod +x $BIN/cd-nmap $BIN/cd-rustscan $BIN/cd-metasploit $BIN/cd-autopsy $BIN/cd-sleuthkit

mkentry() { # name icon exec file
cat > "$APP/$4" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Icon=$2
Exec=$3
Terminal=false
Categories=X-Pentest;
EOF
}
mkentry "Nmap"       "network-wired"  "$BIN/cd-nmap"       cyberdragon-nmap.desktop
mkentry "RustScan"   "network-wired"  "$BIN/cd-rustscan"   cyberdragon-rustscan.desktop
mkentry "Metasploit" "security-high"  "$BIN/cd-metasploit" cyberdragon-metasploit.desktop
mkentry "Autopsy"    "drive-harddisk" "$BIN/cd-autopsy"    cyberdragon-autopsy.desktop
mkentry "Sleuth Kit" "drive-harddisk" "$BIN/cd-sleuthkit"  cyberdragon-sleuthkit.desktop

update-desktop-database "$APP" 2>/dev/null || true
echo "[*] validation:"
for f in $APP/cyberdragon-*.desktop; do printf "%s: " "$(basename $f)"; desktop-file-validate "$f" && echo OK; done
echo "[OK] launchers fixed"
```

## 16 — Masukkan Caido & AdaptixC2 ke kategori Pentest
`scripts/16-fix-caido-adaptix-cat.sh`
```bash
#!/bin/bash
set -e
APP=/usr/share/applications
# make Caido + Adaptix appear ONLY under Pentest (like the other tools)
sed -i 's/^Categories=.*/Categories=X-Pentest;/' "$APP/caido.desktop"
sed -i 's/^Categories=.*/Categories=X-Pentest;/' "$APP/adaptixc2.desktop"
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] categories fixed:"
grep ^Categories "$APP/caido.desktop" "$APP/adaptixc2.desktop"
```

## 21 — Hapus aplikasi konsumer yang tak dibutuhkan
`scripts/21-remove-consumer-apps.sh`
```bash
#!/bin/bash
# Remove consumer apps not needed for pentest (core DE kept intact)
set -e
export DEBIAN_FRONTEND=noninteractive
PKGS="gnome-calendar gnome-contacts gnome-maps gnome-text-editor gnome-music totem shotwell gnome-snapshot gnome-sound-recorder gnome-weather gnome-clocks gnome-characters loupe gnome-tour evolution simple-scan gnome-font-viewer malcontent-gui"
echo "[*] removing: $PKGS"
apt-get remove -y $PKGS 2>&1 | tail -15
echo "[OK] consumer apps removed"
```

## 22 — Buat dock kategori (launcher per kategori)
`scripts/22-dock-categories.sh`
```bash
#!/bin/bash
set -e
install -m755 /home/zyr/Pictures/remaster-doc/scripts/cd-catmenu /usr/local/bin/cd-catmenu
APP=/usr/share/applications
mkcat(){ cat > "$APP/$4" <<EOF
[Desktop Entry]
Type=Application
Name=$1
Icon=$2
Exec=/usr/local/bin/cd-catmenu "$3" "$1"
Terminal=false
EOF
}
mkcat "Pentest"   "security-high"          "X-Pentest"                cyberdragon-cat-pentest.desktop
mkcat "Internet"  "applications-internet"  "Network"                  cyberdragon-cat-internet.desktop
mkcat "Office"    "applications-office"    "Office"                   cyberdragon-cat-office.desktop
mkcat "System"    "applications-system"    "System|Settings|Security" cyberdragon-cat-system.desktop
mkcat "Utilities" "applications-accessories" "Utility"                cyberdragon-cat-utility.desktop
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] category launchers created"; ls "$APP"/cyberdragon-cat-*.desktop
```

## 23 — Atur jaringan: Tor + proxychains, VPN, IP/DNS manual
`scripts/23-network-config.sh`
```bash
#!/bin/bash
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
```

## 24 — Ganti background layar login GDM (versi aman anti-lockout)
`scripts/24-gdm-bg-safe.sh`
```bash
#!/bin/bash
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
```

## 25 — Pasang ikon kustom pada dock kategori
`scripts/25-dock-icons.sh`
```bash
#!/bin/bash
set -e
APP=/usr/share/applications
ICO=/home/zyr/Pictures/CyberDragon/icons
si(){ sed -i "s|^Icon=.*|Icon=$2|" "$APP/$1"; }
si cyberdragon-cat-pentest.desktop  "$ICO/cybersecurity.png"
si cyberdragon-cat-internet.desktop "$ICO/network.png"
si cyberdragon-cat-office.desktop   "$ICO/applications.png"
si cyberdragon-cat-system.desktop   "$ICO/system.png"
si cyberdragon-cat-utility.desktop  "$ICO/utilities.png"
update-desktop-database "$APP" 2>/dev/null || true
echo "[OK] dock category icons set:"
grep -H '^Icon=' "$APP"/cyberdragon-cat-*.desktop
```

## 26 — Pasang Tor Browser resmi (download + verifikasi GPG)
`scripts/26-torbrowser.sh`
```bash
#!/bin/bash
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
```

## 27 — Pasang firmware Wi-Fi (Intel/Realtek/Atheros/Broadcom/MediaTek)
`scripts/27-wifi-firmware.sh`
```bash
#!/bin/bash
# 27 — firmware Wi-Fi agar jalan di laptop asli (dari non-free-firmware, mirror Kartolo).
# Di VirtualBox tidak ada perangkat Wi-Fi, jadi ini efektif di hardware nyata.
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get install -y \
    firmware-iwlwifi firmware-realtek firmware-atheros \
    firmware-brcm80211 firmware-mediatek firmware-misc-nonfree
update-initramfs -u
echo "[OK] firmware Wi-Fi terpasang + initramfs di-regenerate"
```

## 28 — Pasang tools build ISO + live-boot
`scripts/28-isobuild-tools.sh`
```bash
#!/bin/bash
# Install ISO build tools + live-boot, back up current initrd, make a live initrd.
set -e
KVER="$(uname -r)"

echo "[*] Backing up current initrd ($KVER)"
cp -a "/boot/initrd.img-$KVER" "/boot/initrd.img-$KVER.pre-live.bak" 2>/dev/null || true

echo "[*] Installing build tools + live-boot"
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    squashfs-tools xorriso live-boot live-boot-initramfs-tools \
    grub-efi-amd64-bin mtools

echo "[*] Rebuilding initramfs (now live-capable)"
update-initramfs -u

echo "[OK] Build tools + live-boot installed; initrd updated."
for t in mksquashfs xorriso grub-mkrescue mkfs.vfat; do
    command -v "$t" >/dev/null 2>&1 && echo "  $t: ok" || echo "  $t: MISSING"
done
```

## 29 — Bungkus sistem jadi filesystem.squashfs (kompresi zstd)
`scripts/29-mksquashfs.sh`
```bash
#!/bin/bash
# Build filesystem.squashfs from the running system (zstd), keeping empty mountpoints.
# Excludes volatile/sensitive data (Claude session, bridge logs, history, machine-id).
set -e
BUILD=/home/zyr/isobuild
IMG="$BUILD/image"
mkdir -p "$IMG/live" "$IMG/boot/grub"
rm -f "$IMG/live/filesystem.squashfs"

echo "[*] Free space before:"; df -h / | tail -1

echo "[*] Building squashfs (zstd level 12)..."
mksquashfs / "$IMG/live/filesystem.squashfs" \
    -comp zstd -Xcompression-level 12 \
    -processors 2 -mem 1500M -noappend \
    -e proc sys dev run tmp var/tmp var/cache/apt/archives \
       home/zyr/.cache root/.cache home/zyr/isobuild \
       swapfile-cyberdragon swap.img lost+found media mnt \
       home/zyr/.config/Claude home/zyr/.claude-server-commander \
       home/zyr/.bash_history root/.bash_history etc/machine-id \
    -p "proc d 555 0 0" \
    -p "sys d 555 0 0" \
    -p "dev d 755 0 0" \
    -p "run d 755 0 0" \
    -p "tmp d 1777 0 0" \
    -p "mnt d 755 0 0" \
    -p "media d 755 0 0" \
    -p "var/tmp d 1777 0 0" \
    -p "var/cache/apt/archives d 755 0 0"

echo "[*] Done. squashfs size:"
ls -lh "$IMG/live/filesystem.squashfs"
echo "[*] Free space after:"; df -h / | tail -1
chown -R zyr:zyr "$BUILD"
echo DONE_SQUASHFS
```

## 30 — Rakit ISO live hybrid (BIOS+UEFI) dengan grub-mkrescue
`scripts/30-makeiso.sh`
```bash
#!/bin/bash
# Assemble the bootable hybrid ISO (BIOS+UEFI) from the squashfs image tree.
set -e
BUILD=/home/zyr/isobuild
IMG="$BUILD/image"
KVER="$(uname -r)"

echo "[*] Copying kernel + live initrd"
cp -v "/boot/vmlinuz-$KVER" "$IMG/live/vmlinuz"
cp -v "/boot/initrd.img-$KVER" "$IMG/live/initrd.img"

echo "[*] GRUB background"
cp -v /home/zyr/Pictures/CyberDragon/grub-bg.png "$IMG/boot/grub/cyberdragon-bg.png" 2>/dev/null || true

echo "[*] Writing grub.cfg"
cat > "$IMG/boot/grub/grub.cfg" <<'EOF'
set default=0
set timeout=10

insmod all_video
insmod gfxterm
insmod png
if background_image /boot/grub/cyberdragon-bg.png ; then
  set color_normal=cyan/black
  set color_highlight=black/cyan
fi

menuentry "CyberDragon OS  --  Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live + Persistence" {
    linux /live/vmlinuz boot=live components persistence quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live (failsafe / no splash)" {
    linux /live/vmlinuz boot=live components nomodeset noapic nolapic nosplash
    initrd /live/initrd.img
}
EOF

echo "[*] Building ISO with grub-mkrescue (BIOS+UEFI hybrid)"
chmod +x "$BUILD/xorriso-wrap.sh"
grub-mkrescue --xorriso="$BUILD/xorriso-wrap.sh" -o "$BUILD/cyberdragon-os.iso" "$IMG" -- -volid CYBERDRAGON

echo "[*] Done:"
ls -lh "$BUILD/cyberdragon-os.iso"
echo "[*] Verify bootability (isohybrid MBR + El Torito):"
file "$BUILD/cyberdragon-os.iso"
df -h / | tail -1
echo DONE_ISO
```

Kembali ke → [README](../README.md)