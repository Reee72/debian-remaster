# 02 · Repositori APT (Debian murni + Kali pinned)

Konsep repo CyberDragon OS: **Debian tetap jadi raja**, Kali hanya pelengkap. Ini dicapai
dengan dua hal — mirror Debian Kartolo sebagai basis, dan repo Kali yang **di-pin prioritas
sangat rendah** supaya tidak pernah meng-upgrade paket Debian.

## 1. Mirror utama: Kartolo (Surabaya, ID)

`config/sources.list`:

```sources.list
deb http://kartolo.sby.datautama.net.id/debian/ trixie main contrib non-free non-free-firmware
deb http://kartolo.sby.datautama.net.id/debian-security/ trixie-security main contrib non-free non-free-firmware
deb http://kartolo.sby.datautama.net.id/debian/ trixie-updates main contrib non-free non-free-firmware
```

Komponen `non-free-firmware` penting — dari sinilah firmware Wi-Fi diambil (lihat
[docs/06](06-jaringan-anonimitas.md)).

## 2. Repo Kali (ditandatangani)

`config/sources.list.d/kali.list`:

```kali.list
deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
```

Kunci Kali dipasang ke `/usr/share/keyrings/kali-archive-keyring.gpg` dan dipakai lewat
`signed-by=` (praktik aman, tidak mencampur keyring global).

## 3. APT Pinning — inti "Debian murni"

`config/preferences.d/kali.pref`:

```kali.pref
Package: *
Pin: release o=Kali
Pin-Priority: 50
```

Prioritas **50** (< 100) artinya:

- Paket Kali **tidak akan** menggantikan paket Debian yang sudah ada.
- Kali **tidak** auto-pull sebagai dependensi.
- Kali hanya dipakai kalau kamu **eksplisit** memintanya, mis:
  `apt install -t kali-rolling rustscan`.

### Verifikasi pinning
```bash
apt-cache policy nmap
#  Candidate: 7.95 (Debian, prio 500)   ← menang
#  Kali 50                               ← kalah
```

> Script terkait: [`scripts/02-sources.sh`](../scripts/02-sources.sh)

![sources configured](../assets/screenshots/process-03-sources-configured.png)

Lanjut ke → [03 · Tools Pentest](03-tools-pentest.md)
