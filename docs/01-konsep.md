# 01 · Konsep & Baseline

## Visi

**CyberDragon OS** adalah remaster Debian 13 bertema **naga-cyber** (dominan teal/biru
pada latar gelap) yang ditujukan untuk kerja **penetration testing & forensik**, tapi tetap
nyaman dipakai harian. Prinsipnya:

- **Basis Debian murni** — stabil, bukan rolling. Kali hanya "tempelan" untuk tool tertentu.
- **Desktop yang khas** — GNOME dikustom berat: dock sendiri, menu kategori ala Kali,
  wallpaper & branding naga di setiap titik (boot → login → desktop).
- **Siap anonim** — Tor + proxychains aktif, VPN siap pakai.
- **Portabel** — hasil akhirnya ISO live + persistence untuk flashdisk.

## Lingkungan kerja

| Komponen | Nilai |
|---|---|
| Host build | VirtualBox VM (nama: `debian-remastering`) |
| OS dasar | Debian 13 (trixie) |
| Desktop | GNOME 48.7 di Wayland |
| Display manager | GDM3 |
| Arsitektur | amd64 |
| Resolusi | 1280×800 |

## Pendekatan: *remaster sistem berjalan*

Alih-alih membangun ISO dari konfigurasi deklaratif (seperti `live-build`), semua kustomisasi
diterapkan **langsung ke sistem yang berjalan**, lalu di tahap akhir sistem itu
"difoto" menjadi `squashfs` dan dibungkus jadi ISO. Kelebihannya: apa yang kamu lihat dan
uji di VM **persis** itulah yang masuk ke ISO.

Hak akses root diberikan lewat **`pkexec`** (dialog PolicyKit yang diisi manual oleh user),
bukan `sudo` langsung — jadi setiap elevasi disetujui secara sadar.

## Baseline (sebelum diubah)

Sebelum menyentuh apa pun, kondisi default dicatat sebagai pembanding "before/after":

- Daftar paket & tools bawaan (`before/tools-before.txt`)
- `sources.list` default (`before/sources.list.default`)
- Screenshot desktop default

![baseline](../assets/screenshots/before-01-system-baseline.png)

> Script terkait: [`scripts/01-baseline.sh`](../scripts/01-baseline.sh)

Lanjut ke → [02 · Repositori APT](02-repositori-apt.md)
