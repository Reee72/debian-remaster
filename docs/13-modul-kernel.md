# 13 — Modul Kernel `cyberdragon` (LKM via DKMS)

CyberDragon OS menyertakan **modul kernel (Loadable Kernel Module) buatan sendiri**
sebagai bukti kustomisasi tingkat kernel. Modul berjalan di **ruang kernel**,
mencetak banner ke log kernel (`dmesg`) dan menyediakan antarmuka `/proc/cyberdragon`.

> Catatan jujur soal istilah: kernel yang dipakai tetap **kernel Debian stok** —
> kita **tidak** meng-compile ulang kernel. Yang dibuat adalah **modul kernel
> tambahan** (kode ruang-kernel), yang secara teknis adalah pemrograman/kustomisasi
> kernel yang sah dan dapat didemonstrasikan.

## Isi modul

Sumber: `packaging/cyberdragon-kernel-dkms/usr/src/cyberdragon-1.0.0/`

- `cyberdragon.c` — modul: `proc_create("cyberdragon", …)` + banner `pr_info` saat
  `init`/`exit`, plus parameter modul `mode` (default `guardian`).
- `Makefile` — kompilasi out-of-tree terhadap header kernel aktif.
- `dkms.conf` — konfigurasi DKMS agar modul di-build otomatis.

## Distribusi via DKMS + APT

Paket `cyberdragon-kernel-dkms` memasang sumber ke `/usr/src/cyberdragon-1.0.0/`
dan menjalankan `dkms add/build/install` di `postinst`, sehingga modul:

- di-compile untuk kernel yang terpasang,
- **otomatis di-rebuild** setiap kernel diperbarui,
- dimuat otomatis saat boot (`/etc/modules-load.d/cyberdragon.conf`).

Pasang:
```bash
sudo apt install -y dkms linux-headers-$(uname -r) cyberdragon-kernel-dkms
```

## Demonstrasi

```bash
modinfo cyberdragon        # metadata: author Reee72, license GPL, version 1.0.0
lsmod | grep cyberdragon   # modul aktif di kernel
dmesg | grep -i cyberdragon
cat /proc/cyberdragon      # banner + info OS dari ruang kernel
```

Contoh keluaran `/proc/cyberdragon`:

```
===============================================
        CyberDragon OS - Kernel Module
===============================================
              __        __
             /  \.----./  \
             \    (oo)    /     >=< CyberDragon
              \__/`--'\__/

  Author  : Reee72
  Version : 1.0.0
  Mode    : guardian
  Kernel  : 6.12.x+deb13-amd64
  Status  : naga menjaga kernel ini.
```

## Bongkar / uninstall

```bash
sudo modprobe -r cyberdragon        # lepas dari kernel
sudo apt remove cyberdragon-kernel-dkms
```
