# 00 · Prosedur Ringkas (urut, minim error)

> Ini **urutan bersih** untuk membangun CyberDragon OS dari Debian 13 segar — sudah dirapikan
> dari proses asli yang banyak lompat/balik. Ikuti **berurutan** dari atas ke bawah; jangan
> lompat, karena tiap tahap bergantung pada tahap sebelumnya. Semua perintah root via
> `sudo`/`pkexec`.

## Ringkasan alur
```
Repo → Tools → Desktop → Kategori Pentest → Bersih-bersih → Dock → Jaringan → Branding → ISO
```

## Langkah

| # | Tahap | Script | Hasil |
|---|---|---|---|
| 1 | (ops.) Catat baseline | `01-baseline.sh` | snapshot "before" |
| 2 | **Repositori APT** | `02-sources.sh` | Debian (Kartolo) + Kali pinned 50 |
| 3 | Tools Debian | `04a-debian-tools.sh` | nmap, sleuthkit, autopsy |
| 4 | RustScan | `04b-rustscan.sh` | dari Kali (pinned) |
| 5 | Metasploit | `04c-metasploit.sh` | omnibus Rapid7 |
| 6 | Caido | `04d-caido.sh` | desktop + CLI |
| 7 | Swap 4 GB | `05-addswap.sh` | cegah OOM saat build |
| 8 | AdaptixC2 | `05b-adaptix-install.sh` | build from source → `/opt` |
| 9 | Paket tema | `06-theme-pkgs.sh` | Papirus, Arc Menu, dll |
| 10 | Terapkan GNOME | `07-apply-gnome.sh` | dark, teal, wallpaper, no-zoom |
| 11 | Ikon desktop | `08-desktop-icons.sh` | DING + ikon |
| 12 | Kategori Pentest | `15-pentest-branding.sh` → `15b` → `16` | kategori X-Pentest terisi |
| 13 | Hapus app konsumer | `21-remove-consumer-apps.sh` | menu bersih |
| 14 | Dock: kategori | `22-dock-categories.sh` | launcher kategori |
| 15 | Dock: ikon | `25-dock-icons.sh` | ikon kustom |
| 16 | Dock: ekstensi | pasang `extension/` + relogin | CyberDragon Dock aktif |
| 17 | Jaringan/anonim | `23-network-config.sh` | Tor, proxychains, VPN, IP manual |
| 18 | Firmware Wi-Fi | `27-wifi-firmware.sh` | Wi-Fi jalan di HW asli |
| 19 | Tor Browser | `26-torbrowser.sh` | browser resmi (verifikasi GPG) |
| 20 | Branding: Plymouth | `09-plymouth.sh` | splash boot naga |
| 21 | Branding: GRUB | `11-grub.sh` | menu boot bertema |
| 22 | Branding: GDM | `24-gdm-bg-safe.sh` | login naga (versi aman) |
| 23 | ISO: tools+live-boot | `28-isobuild-tools.sh` | squashfs-tools, xorriso, live-boot |
| 24 | ISO: squashfs | `29-mksquashfs.sh` | `filesystem.squashfs` (zstd) |
| 25 | ISO: rakit | `30-makeiso.sh` | `cyberdragon-os.iso` (BIOS+UEFI) |
| 26 | Flash + persistence | lihat [docs/09](09-instalasi-pemakaian.md) | USB live + persistence |

## Catatan anti-error (pelajaran dari proses asli)

- **Wayland:** ekstensi GNOME baru (CyberDragon Dock) **hanya ter-load setelah logout/login** —
  bukan reload live. Jangan bingung kalau belum muncul sebelum relogin.
- **GDM gresource (langkah 22) berisiko lockout.** Selalu simpan backup `.orig` dan siap
  pulih via TTY `Ctrl+Alt+F3`. Pakai versi *safe* (`24-`), bukan eksperimen awal.
- **Root:** pakai `pkexec` (dialog PolicyKit) — auth ter-cache ±5 menit, jadi batch perintah
  root berdekatan.
- **Build AdaptixC2:** aktifkan swap (langkah 7) **sebelum** build klien, atau OOM.
- **ISO > 4 GiB:** squashfs besar perlu `-iso-level 3` di `grub-mkrescue` (lihat `30-makeiso.sh`).

Lanjut ke → [01 · Konsep](01-konsep.md)
