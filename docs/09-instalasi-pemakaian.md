# 09 · Cara Instalasi & Pemakaian

CyberDragon OS dirilis sebagai **live ISO** (`cyberdragon-os.iso`, ~4.5 GB) — jalan langsung
dari flashdisk, dengan opsi **persistence** (perubahan tersimpan).

### Akun (versi sebar/bersih)
ISO distribusi memakai **akun generik** (seperti ISO resmi), **tanpa akun pribadi pembuat**:

- user: **`cyberdragon`** · password: **`cyberdragon`** (anggota `sudo`)
- Tanpa keyring/password tersimpan, tanpa sesi aplikasi, `machine-id` & SSH host key
  dibuat ulang saat boot pertama.

> Ganti password segera setelah boot: `passwd`.

## A. Tes dulu tanpa flashdisk (disarankan)
Pasang ISO sebagai optical disc di VM baru (VirtualBox/VMware) → boot → muncul menu GRUB
CyberDragon (Live / Live+Persistence / failsafe). Cara cepat memastikan ISO jalan.

## B. Flash ke flashdisk

**Linux:**
```bash
# ganti sdX dengan device USB (mis. /dev/sdb) — BUKAN partisi (/dev/sdb1). MENGHAPUS isi USB!
lsblk    # pastikan nama device-nya benar
sudo dd if=cyberdragon-os.iso of=/dev/sdX bs=4M status=progress oflag=sync
sync
```

**Windows:** pakai **Rufus** (mode *DD Image*) atau **Balena Etcher** → pilih ISO → pilih USB → Flash.

## C. Aktifkan Persistence (perubahan tersimpan)

Setelah di-flash, sisa ruang USB dipakai untuk partisi persistensi:
```bash
# buat partisi ext4 baru di sisa USB (pakai GParted / cfdisk), misal jadi /dev/sdX3
sudo mkfs.ext4 -L persistence /dev/sdX3
sudo mount /dev/sdX3 /mnt
echo "/ union" | sudo tee /mnt/persistence.conf
sudo umount /mnt
```
> Label partisi **wajib** `persistence`; isinya file `persistence.conf` = `/ union`.

## D. Boot dari flashdisk
1. Colok USB → nyalakan → masuk boot menu (biasanya `F12`/`F10`/`Esc`, tergantung mainboard).
2. Pilih USB.
3. Di menu GRUB:
   - **CyberDragon OS — Live** → mode amnesia (tidak menyimpan).
   - **CyberDragon OS — Live + Persistence** → perubahan tersimpan ke partisi `persistence`.
   - **failsafe** → kalau layar bermasalah (nomodeset).

## E. Catatan
- **Secure Boot** menolak boot? Matikan Secure Boot di firmware/BIOS.
- **Wi-Fi:** firmware sudah dipaketkan, jadi di laptop asli ikon Wi-Fi muncul & bisa connect
  (di dalam VM tidak ada Wi-Fi — itu normal).
- **Instalasi permanen ke disk:** ISO ini *live* (tanpa installer grafis). Untuk memasang
  permanen ke harddisk diperlukan installer seperti **Calamares** yang ditambahkan ke image
  sebelum build. Jika dibutuhkan, tambahkan `calamares` + konfigurasi branding-nya, lalu
  ulangi tahap `29`–`30`.

Kembali ke → [README](../README.md)
