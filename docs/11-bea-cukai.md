# 11 · Fitur "Bea Cukai" (Pemindai Unduhan) + Risiko

Fitur pembeda CyberDragon OS: setiap **unduhan** tidak langsung masuk ke penyimpanan utama,
tapi ditahan dulu di **storage browser**, dipindai antivirus, baru diputuskan — persis seperti
**bea cukai** memeriksa barang masuk.

## Konsep

```
  Download (browser/app)
        │
        ▼
  ┌───────────────────┐   aman    ┌──────────────┐
  │  BrowserStorage   │ ────────▶ │   Storage     │  (penyimpanan utama)
  │  (gerbang/karantina│          └──────────────┘
  │   sementara)      │ ──bahaya─▶ ┌──────────────┐
  └───────────────────┘            │  Quarantine   │  (ditahan)
        ▲                          └──────────────┘
   malware/cyber-crime mentok di sini — tidak pernah otomatis ke Storage utama
```

**Tujuan keamanan:** hasil unduhan berbahaya (potensi malware/serangan) **terisolasi** di
`BrowserStorage`. File hanya pindah ke `Storage` utama **setelah lolos pindai**, jadi ancaman
tidak pernah otomatis masuk ke data utama pengguna.

## Cara kerja

1. Unduhan diarahkan ke `~/BrowserStorage` (via `XDG_DOWNLOAD_DIR`).
2. Sebuah service (`inotifywait`) memantau folder itu; begitu unduhan selesai → **ClamAV**
   memindai file.
3. **Aman** → file dipindah ke `~/Storage` + notifikasi "✅ LOLOS Bea Cukai".
4. **Bahaya** → file dipindah ke `~/Quarantine` + notifikasi "⛔ DITAHAN Bea Cukai".

Komponen: `clamav` (clamscan + DB offline), `inotify-tools`, `libnotify-bin`.
Script: watcher `/usr/local/bin/cyberdragon-customs-watch`, service user
`cyberdragon-customs.service`.

## Opsional — bisa di-ON/OFF

```bash
cyberdragon-customs on       # aktifkan
cyberdragon-customs off      # matikan
cyberdragon-customs status   # cek status
```
Juga ada launcher **"Bea Cukai (Download Scanner)"** di menu (kategori System) untuk toggle.
Default: **aktif**.

## ⚠️ Risiko & keterbatasan (penting)

| # | Risiko | Penjelasan | Mitigasi |
|---|--------|-----------|----------|
| 1 | **False positive** | File aman dikira bahaya → masuk Quarantine, user bingung/akses hilang | Cek folder Quarantine; whitelist; update DB |
| 2 | **False negative** | ClamAV berbasis *signature* → malware baru/zero-day bisa lolos ke Storage | Jangan jadikan satu-satunya proteksi; tetap waspada |
| 3 | **Latensi/performa** | `clamscan` memuat DB (~108 MB) tiap pindai → file besar lambat tersedia | Pakai `clamd`/`clamdscan` (daemon) untuk lebih cepat |
| 4 | **Kapasitas tidak keras** | BrowserStorage berupa folder (bukan partisi) → "kecil" hanya logis; bisa penuhi disk | Pakai partisi/quota saat install permanen |
| 5 | **Jalur bypass** | File dari USB/scp/torrent di lokasi lain **tidak** lewat gerbang | Arahkan semua sumber masuk ke BrowserStorage / pindai manual |
| 6 | **DB usang** | DB offline di ISO menua → deteksi menurun | `freshclam` saat online / aktifkan service freshclam |
| 7 | **Alur app rusak** | App/browser yang mengharap file di `Downloads` tak menemukannya (sudah dipindah) | Edukasi user; Tor Browser set download dir manual |
| 8 | **Bukan sandbox** | Malware tidak dieksekusi otomatis, tapi jika user **membuka** file di BrowserStorage/Quarantine tetap berisiko | Jangan buka isi Quarantine; hapus |
| 9 | **Mode live/RAM** | Di live murni, DB + proses scan pakai RAM overlay → berat di RAM kecil (≤4 GB) | Gunakan mode persistence / RAM lebih besar |
| 10 | **File parsial/race** | Download manager yang tak pakai `.part` bisa terpindai sebelum komplit | Watcher skip `*.part/*.crdownload/*.tmp` |
| 11 | **Tergantung service aktif** | Kalau service OFF/headless, file menumpuk **tanpa** dipindai | Indikator status; default aktif |
| 12 | **Karantina tak terenkripsi** | File bahaya di Quarantine masih utuh di disk | Hapus berkala; pertimbangkan enkripsi |

> **Kesimpulan:** fitur ini menambah **lapisan containment** yang bagus (ancaman tertahan di
> gerbang), tapi **bukan pengganti** kewaspadaan pengguna maupun proteksi berlapis. Signature
> antivirus tidak menangkap semua ancaman, dan jalur non-browser tidak terpindai.

Kembali ke → [README](../README.md)
