#!/bin/bash
set -e

SERVER=192.226.4.10

echo "[1/5] IP forwarding (permanen)"
sysctl -w net.ipv4.ip_forward=1
grep -q '^net.ipv4.ip_forward=1' /etc/sysctl.conf || echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -p || true
sysctl net.ipv4.ip_forward

echo "[2/5] Cek koneksi ke DHCP server (tengen)"
ping -c 3 $SERVER

echo "[3/5] Install isc-dhcp-relay"
apt update
DEBIAN_FRONTEND=noninteractive apt install -y isc-dhcp-relay

echo "[4/5] Konfigurasi relay"
cat > /etc/default/isc-dhcp-relay <<EOF
SERVERS="$SERVER"
INTERFACES="eth2 eth3 eth4"
OPTIONS=""
EOF
cat /etc/default/isc-dhcp-relay

echo "[5/5] Jalankan relay"
service isc-dhcp-relay restart
service isc-dhcp-relay status || true

echo "=== Verifikasi ==="
ip -br a
ip route
pgrep -a dhcrelay