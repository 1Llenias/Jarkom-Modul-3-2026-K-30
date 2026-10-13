#!/bin/bash
echo "[1/3] Cek konfigurasi relay"
cat /etc/default/isc-dhcp-relay

echo "[2/3] Jalankan kembali relay"
service isc-dhcp-relay restart
sleep 2

echo "[3/3] Verifikasi relay hidup"
pgrep -a dhcrelay || echo "GAGAL: relay belum berjalan"
sysctl net.ipv4.ip_forward