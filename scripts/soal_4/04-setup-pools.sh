#!/bin/bash
set -e

# ISI DENGAN MAC ASLI (hasil: cat /sys/class/net/eth0/address)
MAC_ITADORI="02:42:ba:a1:15:00"
MAC_FUSHIGURO="02:42:49:25:0e:00"
MAC_ZENIN="02:42:04:ee:12:00"
MAC_OKKOTSU="02:42:a0:51:6f:00"

CONF=/etc/dhcp/dhcpd.conf

echo "[1/5] Validasi MAC"
for v in MAC_ITADORI MAC_FUSHIGURO MAC_ZENIN MAC_OKKOTSU; do
    val="${!v}"
    if ! [[ "$val" =~ ^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$ ]]; then
        echo "ERROR: $v belum diisi atau formatnya salah"
        exit 1
    fi
done
MAC_ITADORI="${MAC_ITADORI,,}"
MAC_FUSHIGURO="${MAC_FUSHIGURO,,}"
MAC_ZENIN="${MAC_ZENIN,,}"
MAC_OKKOTSU="${MAC_OKKOTSU,,}"

echo "[2/5] Backup konfigurasi lama"
cp $CONF $CONF.bak

echo "[3/5] Tulis dhcpd.conf"
cat > $CONF <<EOF
# ===== DHCP Class berdasarkan MAC Address =====
class "pool1" {
    match hardware;
}
subclass "pool1" 1:$MAC_ITADORI;
subclass "pool1" 1:$MAC_FUSHIGURO;

class "pool2" {
    match hardware;
}
subclass "pool2" 1:$MAC_ZENIN;
subclass "pool2" 1:$MAC_OKKOTSU;

# ===== Network 4: subnet lokal tengen, tanpa pool dinamis =====
subnet 192.226.4.0 netmask 255.255.255.0 {
}

# ===== Network 2: dua pool, dipisah berdasarkan class =====
subnet 192.226.2.0 netmask 255.255.255.0 {
    option routers 192.226.2.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.2.255;
    option domain-name-servers 192.168.122.1;

    default-lease-time 600;
    max-lease-time 3600;

    # Pool 1: itadori, fushiguro
    pool {
        range 192.226.2.10 192.226.2.35;
        allow members of "pool1";
    }

    # Pool 2: zenin, okkotsu
    pool {
        range 192.226.2.70 192.226.2.95;
        allow members of "pool2";
    }
    # 192.226.2.36 - 192.226.2.69 sengaja tidak dideklarasikan (tidak dialokasikan)
}

# ===== Network 3 =====
subnet 192.226.3.0 netmask 255.255.255.0 {
    range 192.226.3.100 192.226.3.200;
    option routers 192.226.3.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.3.255;
    option domain-name-servers 192.168.122.1;

    default-lease-time 600;
    max-lease-time 3600;
}
EOF

echo "[4/5] Validasi konfigurasi"
dhcpd -t

echo "[5/5] Restart service"
service isc-dhcp-server restart
service isc-dhcp-server status || true

echo "=== Verifikasi ==="
pgrep -a dhcpd
ss -ulnp | grep ':67' || true