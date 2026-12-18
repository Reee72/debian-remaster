# 05 · CyberDragon Dock (ekstensi GNOME Shell kustom)

Fitur andalan CyberDragon OS: **dock kategori buatan sendiri** di tepi kanan layar. Awalnya
dibangun di atas dash-to-dock, lalu diganti total dengan **ekstensi GNOME Shell native**
(`cyberdragon-dock@cyberdragon.os`) agar perilakunya persis sesuai keinginan.

Sumber: [`extension/cyberdragon-dock@cyberdragon.os/`](../extension/cyberdragon-dock@cyberdragon.os/)
(`extension.js`, `metadata.json`, `stylesheet.css`).

## Perilaku akhir

1. **Auto-hide.** Saat istirahat, dock tersembunyi; ada **handle emblem naga** kecil di
   tepi kanan sebagai penanda. Senggol tepi kanan layar (hot-edge 4px) atau handle → dock
   **meluncur masuk**.
2. **Magnifikasi "maju" ala macOS.** Saat kursor bergerak di dock, ikon yang paling dekat
   kursor **membesar paling besar** (hingga 1.6×) dan menonjol ke kiri; tetangganya membesar
   menurun mengikuti kurva **cosinus** (wave). Gerakan dihaluskan (lerp).
3. **Flyout kategori.** Kategori terdekat kursor memunculkan **daftar aplikasinya** ke kiri
   (rata kiri), dan berganti otomatis saat kursor pindah kategori.
4. **Pinned apps.** Di bawah separator ada akses cepat (mis. file manager) yang selalu tampil.

## Kategori & ikon

Lima kategori memakai ikon kustom di `assets/icons/`, dengan nama bertema **Yu-Gi-Oh — deck
Cyber Dragon** (semua diawali "Cyber"):

| Kategori (tampil) | Ikon | Cocokkan `Categories=` |
|---|---|---|
| **Cyber Destruction** (pentest) | `cybersecurity.png` | `X-Pentest` |
| **Cyber Eksploring** (network) | `network.png` | `Network` |
| **Cyber Fusion** (aplikasi) | `applications.png` | `Office` |
| **Cyber RevySystem** (system) | `system.png` | `System`, `Settings` |
| **Cyber Repair** (utilitas) | `utilities.png` | `Utility`, `Accessories` |

> Kategori **Pentest** di Arc Menu juga dinamai **Cyber Destruction**.

## Detail teknis

- Ditulis untuk **GNOME Shell 48** (ESM / `gi://`), posisi dock **center vertikal** di
  tepi kanan, menyesuaikan tinggi otomatis.
- Magnifikasi dihitung tiap frame dari posisi pointer (`global.get_pointer()`), skala
  per-ikon = `1 + (MAX-1)·falloff(jarak)`.
- Tekstur ikon **di-preload** saat login (dock tampil sekejap lalu auto-hide) supaya reveal
  pertama tidak "blank/glitch".
- Konstanta mudah disetel di atas `extension.js`: `MAX_SCALE`, `RADIUS`, `LERP`, `SLIDE`,
  `TRIGGER_W`.

### Pasang / aktifkan
```bash
cp -r "extension/cyberdragon-dock@cyberdragon.os" ~/.local/share/gnome-shell/extensions/
gsettings set org.gnome.shell enabled-extensions \
  "['ding@rastersoft.com', 'arcmenu@arcmenu.com', 'cyberdragon-dock@cyberdragon.os']"
# Wayland: logout → login agar ekstensi ter-load
```

> Script pendukung: [`scripts/22-dock-categories.sh`](../scripts/22-dock-categories.sh),
> [`25-dock-icons.sh`](../scripts/25-dock-icons.sh)

![dock](../assets/screenshots/after-05-dock-custom-icons.png)

Lanjut ke → [06 · Jaringan & Anonimitas](06-jaringan-anonimitas.md)
