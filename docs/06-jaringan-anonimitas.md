# 06 · Jaringan & Anonimitas

Tiga lapis: **anonimitas (Tor + proxychains)**, **VPN**, dan **konfigurasi manual** —
plus firmware Wi-Fi agar jalan di hardware asli.

## 1. Tor + proxychains

- **Tor** (`0.4.9.x`) aktif sebagai service, SOCKS di `127.0.0.1:9050`.
- **proxychains4** dikonfigurasi `dynamic_chain` → Tor.

`config/proxychains4.conf` (bagian aktif):
```conf
dynamic_chain
proxy_dns
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
socks5 127.0.0.1 9050
```

Pakai: `proxychains4 curl https://check.torproject.org` — trafik lewat Tor.

**Terverifikasi:** IP asli ≠ IP exit Tor (IP publik asli berganti menjadi IP exit Tor saat lewat proxychains).

## 2. VPN

Terpasang `openvpn`, `wireguard`, dan `network-manager-openvpn-gnome` sehingga VPN bisa
diatur lewat GUI NetworkManager maupun CLI.

## 3. Konfigurasi IP/DNS manual — *diserahkan ke pengguna*

Daripada hard-code sebuah IP, disediakan launcher **"Network Configuration (Manual IP/DNS)"**
(= `nm-connection-editor`) di kategori Network. Pengguna tinggal: pilih koneksi → tab IPv4 →
ubah *Method* ke **Manual** → isi Address/Netmask/Gateway/DNS sendiri.

> Script: [`scripts/23-network-config.sh`](../scripts/23-network-config.sh)

## 4. Browser aman: Tor Browser

Tor Browser **resmi** dari Tor Project dipasang ke `/opt/tor-browser` (milik user agar bisa
self-update). Tarball **diverifikasi tanda tangan GPG** (kunci *Tor Browser Developers*
`EF6E…8290`) — kalau verifikasi gagal, instalasi dibatalkan.

> Script: [`scripts/26-torbrowser.sh`](../scripts/26-torbrowser.sh)

## 5. Firmware Wi-Fi (untuk hardware asli)

Di VirtualBox tidak ada perangkat Wi-Fi (hanya ethernet virtual `enp0s3`), jadi ikon Wi-Fi
tidak muncul di VM — itu **normal**. Agar Wi-Fi jalan di laptop asli, dipasang firmware:

```
firmware-iwlwifi (Intel)   firmware-realtek   firmware-atheros
firmware-brcm80211 (Broadcom)   firmware-mediatek   firmware-misc-nonfree
```

Semua dari komponen `non-free-firmware` (mirror Kartolo), lalu `initramfs` di-regenerate.
Software pendukung (`network-manager`, `wpasupplicant`, `wireless-tools`, `iw`) sudah ada.

![network](../assets/screenshots/after-03-network-after.png)

Lanjut ke → [07 · Branding](07-branding.md)
