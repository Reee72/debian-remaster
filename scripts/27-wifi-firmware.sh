#!/bin/bash
# ============================================================
#  CyberDragon OS · 27 — Pasang firmware Wi-Fi (Intel/Realtek/Atheros/Broadcom/MediaTek)
# ============================================================
# 27 — firmware Wi-Fi agar jalan di laptop asli (dari non-free-firmware, mirror Kartolo).
# Di VirtualBox tidak ada perangkat Wi-Fi, jadi ini efektif di hardware nyata.
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get install -y \
    firmware-iwlwifi firmware-realtek firmware-atheros \
    firmware-brcm80211 firmware-mediatek firmware-misc-nonfree
update-initramfs -u
echo "[OK] firmware Wi-Fi terpasang + initramfs di-regenerate"
