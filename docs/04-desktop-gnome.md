# 04 · Kustomisasi Desktop GNOME

Target: tampilan gelap bertema naga, menu kategori ala Kali (tanpa animasi *zoom overview*
yang mengganggu), dan bersih dari aplikasi konsumer yang tak relevan untuk pentest.

## Tema & tampilan

Diterapkan via `gsettings`/`dconf` (dump lengkap: `config/dconf-cyberdragon.ini`):

| Setting | Nilai |
|---|---|
| `color-scheme` | `prefer-dark` |
| `accent-color` | `teal` |
| `icon-theme` | `Papirus-Dark` |
| `enable-animations` | `false` (hilangkan zoom overview) |
| `enable-hot-corners` | `false` |
| wallpaper | artwork naga (`assets/logos` tema) |
| window buttons | `appmenu:minimize,maximize,close` |

> Script: [`scripts/06-theme-pkgs.sh`](../scripts/06-theme-pkgs.sh),
> [`07-apply-gnome.sh`](../scripts/07-apply-gnome.sh),
> [`08-desktop-icons.sh`](../scripts/08-desktop-icons.sh)

## Arc Menu (gaya Kali)

Ekstensi **Arc Menu** dipasang dengan layout **Whisker** — kategori di kiri, aplikasi di
kanan, tanpa efek zoom. Ini menggantikan "Show Applications" bawaan yang tidak disukai.

![arcmenu](../assets/screenshots/after-04-arcmenu-pentest.png)

## Hapus aplikasi konsumer

Aplikasi yang tidak relevan untuk workstation pentest di-*uninstall* (foto, video, maps,
kalender, kontak, editor teks ringan, kalkulator, dll) agar menu bersih dan image lebih
ramping.

> Script: [`scripts/21-remove-consumer-apps.sh`](../scripts/21-remove-consumer-apps.sh)

Lanjut ke → [05 · CyberDragon Dock](05-cyberdragon-dock.md)
