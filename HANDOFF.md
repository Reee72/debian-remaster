# CyberDragon OS — BACKUP / HANDOFF (status proyek)

_Dokumen pegangan untuk melanjutkan di sesi/chat Claude mana pun. Update: 2026-12-24._

## Ringkasan
CyberDragon OS = **remaster Debian 13 (trixie)** bertema naga-cyber untuk pentest & forensik.
Dibangun di VM VirtualBox **"Debian-remastering"** (user `zyr`). Repo ini berisi
seluruh resep build, dokumentasi, dan paket update.

- **Repo GitHub:** https://github.com/Reee72/debian-remaster
- **Repo APT update (live):** https://reee72.github.io/debian-remaster/apt
- **ISO final (GNOME, ~4,8 GB):** di VM `~/Downloads/cyberdragon-os.iso` + **Google Drive** (link tombol di README)

## Status SEKARANG
- **GNOME CyberDragon: JALAN & lengkap** — semua fitur sudah teruji (dipakai untuk presentasi).
- **XFCE**: terinstall sebagai eksperimen (belum selesai). **GNOME sudah dipulihkan sebagai default** (GDM).
- **Snapshot VirtualBox `sebelum-xfce`** = titik pulih VM yang aman.

### Bug yang perlu diperbaiki (efek samping eksperimen XFCE)
Plank nyasar muncul di bawah GNOME. Perbaiki:
```bash
pkill plank
sudo rm -f /etc/xdg/autostart/cyberdragon-xfce.desktop /etc/xdg/autostart/plank.desktop
```

## Fitur yang sudah selesai
- **Modul kernel `cyberdragon`** (LKM via DKMS) → `cat /proc/cyberdragon`, `dmesg | grep cyberdragon`. Paket: `cyberdragon-kernel-dkms`.
- **Bea Cukai** (pemindai unduhan, inotify+ClamAV) → `cyberdragon-customs on|off|status`. Paket: `cyberdragon-customs`.
- **Sistem update APT** → `sudo apt update && sudo apt upgrade`. 5 paket: `cyberdragon-desktop` (meta), `-launchers`, `-dock`, `-customs`, `-kernel-dkms`.
- **Dock GNOME** (magnifikasi + flyout kategori), branding (GRUB/Plymouth/GDM/os-release), tools pentest (nmap, rustscan, Metasploit, Caido, AdaptixC2, Sleuth Kit, Autopsy), Tor Browser + proxychains.
- Dokumentasi lengkap di `docs/00`–`13`.

## Kredensial & akun
- User sudo: **`zyr`** (password: _password sudo-mu yang biasa — jangan ditulis di tempat publik_).
- User generik di ISO: **`cyberdragon`**.
- GitHub: **Reee72**.

## Yang BELUM selesai (lanjutkan nanti)
1. **ISO ringan + toRAM (boot cepat)** — skrip siap: `scripts/41-build-slim-iso.sh`.
   Hasil ~3 GB (tanpa Metasploit/Caido/AdaptixC2/DB ClamAV; tools ditarik via `apt`),
   default boot `toram` (salin ke RAM → cepat). **Perlu dijalankan + diuji di VM:**
   ```bash
   sudo bash scripts/41-build-slim-iso.sh   # hasil: ~/isobuild/cyberdragon-os-slim.iso
   ```
2. **Migrasi XFCE penuh (opsional)** — XFCE sudah terinstall. Perlu: theming (wallpaper/Arc-Dark/Papirus),
   Plank kanan+zoom, copot GNOME, rebuild. **PENTING:** autostart XFCE harus `OnlyShowIn=XFCE;` biar
   tidak bocor ke sesi GNOME (penyebab bug Plank di atas).

## Cheat-sheet demo (di VM)
```bash
bash ~/cyberdragon-demo.sh all        # profil, repo, kernel, lokasi (format banner)
cat /proc/cyberdragon                 # bukti modul kernel
bash ~/cyberdragon-nmap-demo.sh       # uji pentest
sudo apt update                       # sistem update
cyberdragon-customs on                # Bea Cukai
```

## Cara melanjutkan di chat Claude baru
1. `git clone https://github.com/Reee72/debian-remaster` (atau `git pull`).
2. Baca **HANDOFF.md** (file ini) + folder `docs/`.
3. Lanjutkan tugas yang tersisa di atas.
