# 12 — Sistem Update (APT) ala "sudo apt upgrade"

CyberDragon OS mengirim fitur lewat **repositori APT sendiri** yang di-host di
**GitHub Pages**. Jadi fitur baru/perbaikan tidak perlu rebuild ISO 4,8 GB —
cukup `sudo apt update && sudo apt upgrade`, persis seperti update Debian biasa.

## Arsitektur

- Fitur dipaketkan menjadi file `.deb` (lihat folder `packaging/`).
- Paket diindeks menjadi repo APT (`apt/` → `pool/` + `dists/`), di-serve statis
  oleh GitHub Pages di: `https://reee72.github.io/debian-remaster/apt`
- Sistem mendaftarkan repo itu di `/etc/apt/sources.list.d/cyberdragon.list`.

## Paket yang tersedia

| Paket | Isi |
|-------|-----|
| `cyberdragon-launchers` | Launcher dobel-klik tool pentest (nmap, Metasploit, dll) |
| `cyberdragon-dock` | Ekstensi GNOME Shell "CyberDragon Dock" + ikon + emblem |
| `cyberdragon-customs` | Fitur Bea Cukai (pemindai unduhan) |
| `cyberdragon-kernel-dkms` | Modul kernel `cyberdragon` (LKM via DKMS) |
| `cyberdragon-desktop` | Meta paket — menarik semua di atas |

## Cara pakai (user)

Daftarkan repo sekali, lalu update kapan saja:

```bash
echo "deb [trusted=yes] https://reee72.github.io/debian-remaster/apt stable main" \
  | sudo tee /etc/apt/sources.list.d/cyberdragon.list
sudo apt update
sudo apt install cyberdragon-desktop   # pasang semua fitur
sudo apt upgrade                        # update ke versi terbaru
```

Di ISO yang sudah menanam `cyberdragon.list`, langkah pertama tidak perlu.

## Cara rilis update baru (maintainer)

1. Ubah file fitur di `packaging/<paket>/` dan **naikkan `Version:`** di
   `packaging/<paket>/DEBIAN/control` (mis. `1.0.0` → `1.0.1`).
2. Bangun ulang repo:
   ```bash
   bash scripts/40-build-apt-repo.sh
   ```
3. Commit & push folder `apt/` ke `main`. GitHub Pages otomatis men-deploy.
4. User menjalankan `sudo apt update && sudo apt upgrade` → dapat versi baru.

## Catatan keamanan

Repo memakai `[trusted=yes]` (belum ditandatangani GPG), namun transport tetap
lewat HTTPS GitHub. Untuk pengerasan, bisa ditambahkan penandatanganan GPG pada
berkas `Release` dan `signed-by` pada sumber APT.
