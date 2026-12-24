<div align="center">

<img src="assets/logos/emblem-logo.png" width="140" alt="CyberDragon OS"/>

# 🐉 CyberDragon OS

**Remaster Debian 13 (trixie) bertema naga-cyber untuk kerja pentest & forensik**
dengan desktop GNOME kustom, dock magnifikasi ala macOS, anonimitas Tor, dan
**live ISO + persistence** yang bisa dijalankan dari flashdisk.

<br/>

[![Download CyberDragon OS ISO](https://img.shields.io/badge/⬇%20Download%20CyberDragon%20OS%20ISO-Google%20Drive-4285F4?style=for-the-badge&logo=googledrive&logoColor=white)](https://drive.google.com/drive/folders/1y8OA3-vmN1Un2ud0crL7ew4U9vbjAv6F)

<sub>Edisi Ringan (XFCE) ~0,7 GB · Edisi Lengkap (GNOME) ~4,8 GB · klik tombol → Google Drive</sub>

</div>

---

> ⚠️ **Disclaimer.** CyberDragon OS memaketkan alat keamanan ofensif (nmap, Metasploit,
> Caido, AdaptixC2, dll). Alat-alat ini hanya untuk **pengujian yang kamu punya izin sah**
> atau lingkungan lab milikmu sendiri. Penyalahgunaan adalah tanggung jawab penggunanya.

## Apa ini?

CyberDragon OS **bukan distro yang dibangun dari nol**, melainkan hasil **remaster** sebuah
sistem Debian 13 yang diinstal di VirtualBox, lalu dikustomisasi penuh *secara langsung*
(install tools, theming, konfigurasi), dan akhirnya **dibungkus ulang menjadi ISO live**
pakai `mksquashfs` + `grub-mkrescue`.

Basisnya **Debian murni** — repo utama memakai mirror **Kartolo (Surabaya, ID)**, dan repo
**Kali** ditambahkan tapi **di-pin prioritas rendah** supaya sistem tetap Debian dan Kali
hanya dipakai untuk tool yang memang tidak ada di Debian.

## ✨ Fitur utama

| Area | Isi |
|------|-----|
| **Basis** | Debian 13 (trixie), GNOME 48.7 / Wayland, GDM3 |
| **Repo** | Debian murni (mirror Kartolo) + Kali Rolling *pinned* prioritas 50 |
| **Tools pentest** | nmap, RustScan, Metasploit, Caido, AdaptixC2 (build from source), Sleuth Kit, Autopsy |
| **Kategori menu** | Kategori baru **Pentest** (Arc Menu gaya Kali, tanpa zoom overview) |
| **Dock kustom** | **CyberDragon Dock** — auto-hide, ikon magnifikasi "maju" ala macOS, flyout kategori |
| **Anonimitas** | Tor + proxychains (terverifikasi), OpenVPN/WireGuard, IP/DNS manual |
| **Browser** | Tor Browser resmi (diverifikasi GPG) |
| **Branding** | GRUB, Plymouth, GDM, `os-release` → "CyberDragon OS" |
| **Wi-Fi** | Firmware Intel/Realtek/Atheros/Broadcom/MediaTek (siap di hardware asli) |
| **Bea Cukai** | Pemindai unduhan: file masuk storage browser → scan ClamAV → aman ke storage utama, bahaya ke karantina (opsional, bisa ON/OFF) |
| **Distribusi** | **Live ISO hybrid (BIOS+UEFI)** + **persistence** di flashdisk; akun generik `cyberdragon` (tanpa data pribadi) |
| **Update** | Repo APT resmi (GitHub Pages) → `sudo apt update && sudo apt upgrade`; fitur dikirim lewat paket `.deb` tanpa rebuild ISO |
| **Kernel** | Kernel Debian stok + **modul kernel kustom** `cyberdragon` (LKM via DKMS): banner di `dmesg` + `/proc/cyberdragon` |

## 📸 Sekilas

| Sebelum (default Debian) | Sesudah (CyberDragon) |
|---|---|
| ![baseline](assets/screenshots/before-01-system-baseline.png) | ![arcmenu](assets/screenshots/after-04-arcmenu-pentest.png) |
| ![pkg-before](assets/screenshots/before-02-pkgmgr-before.png) | ![dock](assets/screenshots/after-05-dock-custom-icons.png) |

## 🗂️ Struktur repo

```
cyberdragon-os/
├── README.md                     ← kamu di sini
├── docs/                         ← dokumentasi berurutan
│   ├── 00-prosedur-ringkas.md    ← ⭐ alur urut "sekali jalan, minim error"
│   ├── 01-konsep.md
│   ├── 02-repositori-apt.md
│   ├── 03-tools-pentest.md       ← cara instalasi per tool
│   ├── 04-desktop-gnome.md
│   ├── 05-cyberdragon-dock.md
│   ├── 06-jaringan-anonimitas.md
│   ├── 07-branding.md
│   ├── 08-build-iso-live-persistence.md
│   ├── 09-instalasi-pemakaian.md ← flash USB, persistence, boot, akun generik
│   ├── 10-daftar-script.md       ← tiap script: judul + isinya
│   ├── 11-bea-cukai.md           ← fitur pemindai unduhan + RISIKO
│   ├── 12-update-apt.md          ← sistem update APT (sudo apt upgrade)
│   └── 13-modul-kernel.md        ← modul kernel cyberdragon (LKM via DKMS)
├── config/                       ← konfigurasi ASLI dari sistem
│   ├── sources.list              ← mirror Kartolo (Debian murni)
│   ├── sources.list.d/kali.list  ← repo Kali (signed-by)
│   ├── preferences.d/kali.pref   ← APT pinning (prio 50)
│   ├── proxychains4.conf          ← dynamic_chain → Tor :9050
│   ├── os-release                ← identitas "CyberDragon OS"
│   ├── default-grub              ← konfigurasi GRUB
│   └── dconf-cyberdragon.ini     ← dump setting GNOME
├── extension/
│   └── cyberdragon-dock@cyberdragon.os/   ← ekstensi GNOME Shell kustom
│       ├── extension.js
│       ├── metadata.json
│       └── stylesheet.css
├── packaging/                    ← sumber paket .deb (launchers, dock, customs, kernel, meta)
├── apt/                          ← repo APT siap-serve (pool + dists) → GitHub Pages
├── scripts/                      ← script build berurutan (01 → 40)
└── assets/                       ← logo, ikon kategori, screenshot
```

## 🧭 Alur pembangunan (ringkas, berurutan)

⭐ **Panduan urut lengkap ("sekali jalan, minim error"): [`docs/00-prosedur-ringkas.md`](docs/00-prosedur-ringkas.md)** — 26 langkah berurutan dengan catatan anti-error.

Rincian tiap tahap ada di folder [`docs/`](docs/). Urutan besarnya:

1. **Baseline & snapshot awal** — catat kondisi default sebelum diubah. → [`docs/01`](docs/01-konsep.md)
2. **Repositori APT** — ganti ke mirror Kartolo + tambah Kali (pinned). → [`docs/02`](docs/02-repositori-apt.md)
3. **Install tools pentest** — nmap, RustScan, Metasploit, Caido, AdaptixC2, Sleuth Kit, Autopsy. → [`docs/03`](docs/03-tools-pentest.md)
4. **Kustomisasi desktop GNOME** — tema gelap, wallpaper naga, Arc Menu, kategori Pentest, hapus app konsumer. → [`docs/04`](docs/04-desktop-gnome.md)
5. **CyberDragon Dock** — ekstensi GNOME Shell kustom (auto-hide + magnifikasi + flyout). → [`docs/05`](docs/05-cyberdragon-dock.md)
6. **Jaringan & anonimitas** — Tor + proxychains, VPN, IP/DNS manual, firmware Wi-Fi. → [`docs/06`](docs/06-jaringan-anonimitas.md)
7. **Branding** — GRUB, Plymouth, GDM, `os-release`. → [`docs/07`](docs/07-branding.md)
8. **Build ISO live + persistence** — `mksquashfs` + `grub-mkrescue`. → [`docs/08`](docs/08-build-iso-live-persistence.md)
9. **Instalasi & pemakaian** — flash ke USB, atur persistence, boot. → [`docs/09`](docs/09-instalasi-pemakaian.md)
10. **Fitur Bea Cukai** — pemindai unduhan (storage browser → scan → storage utama/karantina) + **risiko**. → [`docs/11`](docs/11-bea-cukai.md)
11. **Sistem update APT** — repo `.deb` di GitHub Pages, update lewat `sudo apt upgrade`. → [`docs/12`](docs/12-update-apt.md)
12. **Modul kernel** — LKM `cyberdragon` via DKMS (bukti kustomisasi kernel). → [`docs/13`](docs/13-modul-kernel.md)

## ⬇️ Download ISO

| | **Edisi Ringan (XFCE)** | Edisi Lengkap (GNOME) |
|---|---|---|
| File | `cyberdragon-os-xfce.iso` | `cyberdragon-os.iso` |
| Ukuran | **~0,7 GB** | ~4,8 GB |
| Desktop | XFCE, top bar + menu + dock naga | GNOME |
| Bea Cukai, modul kernel, Tor + proxychains | ada | Bea Cukai & Tor (modul kernel lewat APT) |
| Tool pentest | **belum disertakan** | ada |

**Tool berat opsional (opsional, lewat repo):** Caido dan AdaptixC2 tidak ikut
di ISO agar kecil. Setelah masuk desktop, pasang dari repo CyberDragon:

```bash
sudo apt update
sudo apt install cyberdragon-caido     # proxy keamanan web (unduh dari caido.download)
sudo apt install cyberdragon-adaptix   # AdaptixC2 (unduh paket Kali)
```
Keduanya paket *pemasang*: tool aslinya diunduh dari sumber resmi saat install,
jadi butuh internet. Hanya untuk pengujian yang kamu punya izin sah.

Keduanya **Live OS**: jalan langsung dari ISO/flashdisk, tanpa installer ke SSD. Edisi
Ringan dirakit dari Debian bersih oleh `scripts/50-build-live-xfce.sh`. Login:
`cyberdragon` / `cyberdragon`. File di-host di **Google Drive**:

> ### 👉 [**Download CyberDragon OS ISO (Google Drive)**](https://drive.google.com/drive/folders/1y8OA3-vmN1Un2ud0crL7ew4U9vbjAv6F)

Setelah download, tulis ke flashdisk pakai **Rufus** (mode *DD Image*) di Windows, atau `dd`
di Linux — lihat [Cara pakai singkat](#cara-pakai-singkat) di bawah.

## 💻 Install via terminal (dari GitHub)

Selain dari ISO, fitur CyberDragon (dock, launcher tool, Bea Cukai, modul kernel) bisa
dipasang ke **Debian 13 yang sudah ada** lewat satu baris perintah — menarik dari repo APT
CyberDragon di GitHub:

```bash
curl -fsSL https://raw.githubusercontent.com/Reee72/debian-remaster/main/install.sh | sudo bash
```

Installer akan mendaftarkan repo APT, memasang `cyberdragon-desktop` (dock + launcher +
Bea Cukai) dan modul kernel `cyberdragon` (DKMS). Setelah itu update cukup dengan
`sudo apt update && sudo apt upgrade`. (Ini memasang **fitur**-nya, bukan OS dasar; untuk OS
penuh gunakan ISO di atas.)

## 🚀 Hasil akhir

- **`cyberdragon-os.iso`** — 4,8 GB, ISO 9660 hybrid (boot **BIOS + UEFI**, bisa `dd` ke USB).
- Isi: `/live/filesystem.squashfs` (zstd), initrd live, GRUB bertema, menu
  **Live / Live+Persistence / failsafe**.
- Login live: user generik **`cyberdragon`** (tanpa data pribadi).

### Cara pakai singkat
```bash
# 1) flash ke flashdisk (ganti sdX — ini menghapus isi USB!)
sudo dd if=cyberdragon-os.iso of=/dev/sdX bs=4M status=progress oflag=sync

# 2) aktifkan persistence: buat partisi ext4 berlabel "persistence" di sisa USB
sudo mkfs.ext4 -L persistence /dev/sdX3
sudo mount /dev/sdX3 /mnt && echo "/ union" | sudo tee /mnt/persistence.conf && sudo umount /mnt

# 3) boot USB → pilih menu "CyberDragon OS — Live + Persistence"
```
Detail lengkap: [`docs/08-build-iso-live-persistence.md`](docs/08-build-iso-live-persistence.md).

---

<div align="center">
Dibangun di atas <b>Debian</b> · GNOME · live-boot · Kali tooling<br/>
🐉 <i>CyberDragon OS</i>
</div>
