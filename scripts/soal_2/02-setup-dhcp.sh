#!/bin/bash
set -e
CONF=/etc/dhcp/dhcpd.conf
IFACE=eth0

echo "[1/6] Cek internet"
ping -c 3 8.8.8.8

echo "[2/6] Install isc-dhcp-server"
apt update
apt install isc-dhcp-server -y
dhcpd --version

echo "[3/6] Tentukan interface"
sed -i "s/^INTERFACESv4=.*/INTERFACESv4=\"$IFACE\"/" /etc/default/isc-dhcp-server

echo "[4/6] Tulis dhcpd.conf"
cat > $CONF <<'EOF'
# Network 4: subnet lokal tengen, tanpa pool dinamis
subnet 192.226.4.0 netmask 255.255.255.0 {
}

# Network 2
subnet 192.226.2.0 netmask 255.255.255.0 {
    range 192.226.2.100 192.226.2.200;
    option routers 192.226.2.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.2.255;
    option domain-name-servers 8.8.8.8;

    default-lease-time 600;
    max-lease-time 3600;
}

# Network 3
subnet 192.226.3.0 netmask 255.255.255.0 {
    range 192.226.3.100 192.226.3.200;
    option routers 192.226.3.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.3.255;
    option domain-name-servers 8.8.8.8;

    default-lease-time 600;
    max-lease-time 3600;
}
EOF

echo "[5/6] Validasi konfigurasi"
dhcpd -t

echo "[6/6] Jalankan service dan aktifkan saat boot"
service isc-dhcp-server restart
service isc-dhcp-server status || true

echo "=== Verifikasi ==="
ip -br a
pgrep -a dhcpd
ss -ulnp | grep ':67' || true