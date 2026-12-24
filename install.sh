#!/bin/bash
# ==================================================================
#  CyberDragon OS - Installer via terminal (dari GitHub)
#  Memasang fitur CyberDragon ke Debian 13 (trixie) yang sudah ada:
#  dock, launcher tool, Bea Cukai, dan modul kernel - lewat repo APT.
#
#  Pemakaian (salah satu):
#    curl -fsSL https://raw.githubusercontent.com/Reee72/debian-remaster/main/install.sh | sudo bash
#    wget -qO- https://raw.githubusercontent.com/Reee72/debian-remaster/main/install.sh | sudo bash
# ==================================================================
set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "Jalankan sebagai root. Contoh:"
  echo "  curl -fsSL https://raw.githubusercontent.com/Reee72/debian-remaster/main/install.sh | sudo bash"
  exit 1
fi

REPO_URL="https://reee72.github.io/debian-remaster/apt"
LIST="/etc/apt/sources.list.d/cyberdragon.list"

echo ">> [1/4] Mendaftarkan repo APT CyberDragon ..."
echo "deb [trusted=yes] $REPO_URL stable main" > "$LIST"
echo "    $LIST"

echo ">> [2/4] apt update ..."
apt-get update

echo ">> [3/4] Memasang fitur CyberDragon (dock, launcher, Bea Cukai) ..."
apt-get install -y cyberdragon-desktop

echo ">> [4/4] Memasang modul kernel (DKMS) ..."
if apt-get install -y dkms "linux-headers-$(uname -r)" 2>/dev/null \
   || apt-get install -y dkms linux-headers-amd64 2>/dev/null; then
  apt-get install -y cyberdragon-kernel-dkms || \
    echo "    (modul kernel dilewati - header kernel belum cocok)"
else
  echo "    (lewati modul kernel - gagal memasang linux-headers)"
fi

echo
echo "=================================================================="
echo "  SELESAI. Fitur CyberDragon terpasang."
echo "  - Logout/login agar CyberDragon Dock (GNOME Shell) termuat."
echo "  - Update berikutnya cukup:  sudo apt update && sudo apt upgrade"
echo "  - Aktifkan Bea Cukai:        cyberdragon-customs on"
echo "  - Cek modul kernel:          cat /proc/cyberdragon"
echo "=================================================================="
