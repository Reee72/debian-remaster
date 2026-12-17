# 08 · Build ISO Live + Persistence

Tahap akhir: "memfoto" sistem berjalan menjadi **live ISO** yang bisa dijalankan dari
flashdisk, lengkap dengan **persistence**.

## Alur

```
sistem berjalan ──mksquashfs──▶ filesystem.squashfs ──grub-mkrescue──▶ cyberdragon-os.iso
                 (+ live-boot)                        (+ kernel/initrd/GRUB)
```

### 1. Tools + live-boot
Dipasang: `squashfs-tools`, `xorriso`, `live-boot`, `grub-efi-amd64-bin`, `mtools`
(`grub-mkrescue` sudah ada). **live-boot** membuat initrd mampu boot dari squashfs dan
mendukung parameter `persistence`.

> Script: [`scripts/28-isobuild-tools.sh`](../scripts/28-isobuild-tools.sh)

### 2. Squashfs (zstd)
`mksquashfs /` dengan kompresi **zstd**, mempertahankan mountpoint kosong lewat `-p`, dan
**meng-exclude** data volatil/sensitif (cache, log, `apt/archives`, **sesi aplikasi**,
`bash_history`, `machine-id`). Hasil: **4.6 GB** (≈37% dari 12.8 GB).

> Script: [`scripts/29-mksquashfs.sh`](../scripts/29-mksquashfs.sh)

### 3. Rakit ISO (BIOS + UEFI)
`grub-mkrescue` menghasilkan ISO hybrid dengan dua boot image (BIOS eltorito + UEFI efi.img)
dan isohybrid MBR untuk `dd` ke USB. Menu GRUB berisi **Live / Live+Persistence / failsafe**.

> **Gotcha:** squashfs 4.6 GB > 4 GiB melebihi batas file ISO9660 default. Solusinya
> menyisipkan **`-iso-level 3`** ke pemanggilan `mkisofs` internal grub-mkrescue (lewat
> wrapper `--xorriso`).

> Script: [`scripts/30-makeiso.sh`](../scripts/30-makeiso.sh)

## grub.cfg (menu ISO)

```cfg
menuentry "CyberDragon OS  --  Live" {
    linux /live/vmlinuz boot=live components quiet splash
    initrd /live/initrd.img
}
menuentry "CyberDragon OS  --  Live + Persistence" {
    linux /live/vmlinuz boot=live components persistence quiet splash
    initrd /live/initrd.img
}
```

## Hasil

```
cyberdragon-os.iso  — 4.7 GB — ISO 9660 hybrid (BIOS+UEFI), volid CYBERDRAGON
 └─ /live/filesystem.squashfs (4.87 GB, zstd)
 └─ /live/{vmlinuz,initrd.img}
 └─ /boot/grub/{grub.cfg, cyberdragon-bg.png}
```

## Pakai di flashdisk

```bash
# flash (ganti sdX — MENGHAPUS isi USB)
sudo dd if=cyberdragon-os.iso of=/dev/sdX bs=4M status=progress oflag=sync

# aktifkan persistence: partisi ext4 berlabel "persistence"
sudo mkfs.ext4 -L persistence /dev/sdX3
sudo mount /dev/sdX3 /mnt
echo "/ union" | sudo tee /mnt/persistence.conf
sudo umount /mnt
```
Boot USB → pilih **"CyberDragon OS — Live + Persistence"**. Semua perubahan tersimpan.

### Tips
- Mau tes tanpa flashdisk? Pasang ISO sebagai optical disc di VM baru dan boot.
- UEFI + Secure Boot menolak? Matikan Secure Boot di firmware.
- Label partisi persistence **wajib** `persistence`, isi `persistence.conf` = `/ union`.

Kembali ke → [README](../README.md)
