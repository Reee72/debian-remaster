#!/bin/bash
# ============================================================
#  CyberDragon OS · 04b — Pasang RustScan dari repo Kali (eksplisit, pinned)
# ============================================================
# 04b — rustscan from Kali (explicit, pinned). Clean: no extra deps.
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[*] Installing rustscan from kali-rolling (explicit target release)"
apt-get install -y -t kali-rolling rustscan
echo
echo "[*] rustscan version:"
rustscan --version 2>&1 | head -3 || /usr/bin/rustscan --version 2>&1 | head -3
echo "[OK] 04b done"
