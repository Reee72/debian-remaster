#!/bin/bash
clear
echo "######  PACKAGE MANAGER  -  BEFORE (Default Debian 13 trixie)  ######"
echo
echo "=== /etc/apt/sources.list  (stock) ==="
grep -vE '^$' /home/zyr/Pictures/remaster-doc/before/sources.list.default
echo
echo "   Mirror : deb.debian.org  (default)"
echo "   Kali   : (none)"
echo "   Pinning: (none)"
echo
exec bash
