#!/bin/bash
# ============================================================
#  CyberDragon OS · 01 — Catat kondisi awal sistem (baseline sebelum remaster)
# ============================================================
# 01-baseline.sh — install baseline utilities (screenshot + prerequisites)
# Run as root via: pkexec bash 01-baseline.sh
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] apt-get update (current/default sources)"
apt-get update -y
echo "[*] Installing baseline utilities"
apt-get install -y --no-install-recommends \
  gnome-screenshot scrot imagemagick fastfetch \
  curl wget gnupg ca-certificates apt-transport-https
echo "[OK] baseline done"
fastfetch --version || true
