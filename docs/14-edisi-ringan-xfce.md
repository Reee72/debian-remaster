# 14 — Edisi Ringan (XFCE)

Tujuan: ISO kecil dan boot cepat, tampilan CyberDragon tetap sama.

- **Dirakit dari nol** dengan `debootstrap`, bukan menyalin VM. Akun dan file pribadi pembuat tidak ikut.
- **XFCE menggantikan GNOME**, GDM diganti LightDM bertema naga.
- **Dock** ditulis ulang untuk XFCE: `cyberdragon-dock-xfce` (tidak memakai CPU saat tersembunyi).
- **Modul kernel** dibangun saat perakitan, lalu compiler-nya dibuang supaya ISO tetap kecil.
- **Database virus Bea Cukai** tidak ada di ISO. Diunduh saat `cyberdragon-customs on`. Selama database belum ada, file **ditahan**, tidak dianggap aman.
- Tool pentest belum disertakan.

## Merakit
```bash
# folder berisi cyberdragon-xfce_*.deb, cyberdragon-customs_*.deb, modul/cyberdragon.c
sudo bash scripts/50-build-live-xfce.sh /folder/paket
```
Hasil: `cyberdragon-os-xfce.iso`, `.sha256`, dan `build.log` di folder yang sama.

## Memasang tampilan XFCE di sistem yang sudah ada
```bash
sudo apt update && sudo apt install cyberdragon-xfce
```
GNOME tidak dihapus. Pilih sesi XFCE di layar login.
