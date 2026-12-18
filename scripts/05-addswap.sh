#!/bin/bash
# ============================================================
#  CyberDragon OS · 05 — Tambah swap 4 GB sementara (cegah OOM saat build Qt)
# ============================================================
# Temporary 4G swap to prevent OOM during Qt client link. Removed later.
set -e
SW=/swapfile-cyberdragon
if swapon --show | grep -q "$SW"; then echo "[*] swap already on"; free -h; exit 0; fi
echo "[*] Creating 4G swapfile at $SW"
fallocate -l 4G "$SW" || { echo "fallocate failed, trying smaller 2G"; fallocate -l 2G "$SW"; }
chmod 600 "$SW"
mkswap "$SW" >/dev/null
swapon "$SW"
echo "[*] swap enabled:"; free -h; swapon --show
echo "[OK] swap added"
