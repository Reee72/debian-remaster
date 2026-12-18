# 07 · Branding (boot → login → desktop)

Identitas "CyberDragon OS" ditanam di setiap titik yang dilihat pengguna.

## 1. `os-release`

`config/os-release`:
```ini
PRETTY_NAME="CyberDragon OS"
NAME="CyberDragon OS"
VERSION="13 (trixie)"
VARIANT="CyberDragon OS"
ID=debian
```
Efeknya: nama OS muncul di `neofetch`/`fastfetch`, dialog *Authentication Required*
(PolicyKit), dan About.

## 2. GRUB (menu boot)

Tema GRUB kustom di `/boot/grub/themes/cyberdragon/` (background naga + `theme.txt`) dan
`GRUB_THEME` di `config/default-grub`, resolusi 1280×800, `quiet splash`.

> Script: [`scripts/11-grub.sh`](../scripts/11-grub.sh)

## 3. Plymouth (splash saat boot)

Tema Plymouth kustom (modul `script`) dengan emblem naga menggantikan tema bawaan.

> Script: [`scripts/09-plymouth.sh`](../scripts/09-plymouth.sh) (jalankan `update-initramfs -u` setelahnya)

## 4. GDM (layar login)

Background naga pada layar login lewat *surgery* `gnome-shell-theme.gresource`
(`#lockDialogGroup`). Versi pertama sempat menyebabkan greeter freeze; versi **aman**
memakai gambar yang dioptimasi dan dibangun dari backup bersih.

> ⚠️ Mengutak-atik `gresource` GDM berisiko lockout. Selalu simpan backup
> `gnome-shell-theme.gresource.cyberdragon.orig` dan siapkan pemulihan via TTY
> (`Ctrl+Alt+F3`).

> Script: [`scripts/24-gdm-bg-safe.sh`](../scripts/24-gdm-bg-safe.sh) (versi aman, dari backup bersih)

## Aset branding

- `assets/logos/emblem-logo.png` — emblem kepala naga (dipakai juga sebagai handle dock & logo repo)

Lanjut ke → [08 · Build ISO Live + Persistence](08-build-iso-live-persistence.md)
