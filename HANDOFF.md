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
- **VM utama masih GNOME**, tidak diubah. Titik pulih: snapshot `gnome-final` (dan `sebelum-xfce`).
- **Edisi Ringan XFCE** dirakit terpisah oleh `scripts/50-build-live-xfce.sh`, lihat `docs/14`.
- ISO GNOME lama tetap ada sebagai Edisi Lengkap.

## Fitur yang sudah selesai
- **Modul kernel `cyberdragon`** (LKM via DKMS) → `cat /proc/cyberdragon`, `dmesg | grep cyberdragon`. Paket: `cyberdragon-kernel-dkms`.
- **Bea Cukai** (pemindai unduhan, inotify+ClamAV) → `cyberdragon-customs on|off|status`. Paket: `cyberdragon-customs`.
- **Sistem update APT** → `sudo apt update && sudo apt upgrade`. 6 paket: `cyberdragon-xfce`, `cyberdragon-desktop` (meta), `-launchers`, `-dock`, `-customs`, `-kernel-dkms`.
- **Dock GNOME** (magnifikasi + flyout kategori), branding (GRUB/Plymouth/GDM/os-release), tools pentest (nmap, rustscan, Metasploit, Caido, AdaptixC2, Sleuth Kit, Autopsy), Tor Browser + proxychains.
- Dokumentasi lengkap di `docs/00`–`13`.

## Kredensial & akun
- User sudo: **`zyr`** (password: _password sudo-mu yang biasa — jangan ditulis di tempat publik_).
- User generik di ISO: **`cyberdragon`**.
- GitHub: **Reee72**.

## Yang BELUM selesai (lanjutkan nanti)
1. Unggah `cyberdragon-os-xfce.iso` ke Google Drive (oleh pemilik).
2. Tool pentest belum disertakan di Edisi Ringan.
3. `scripts/41-build-slim-iso.sh` jangan dipakai: belum teruji dan ikut membawa akun pribadi.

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
