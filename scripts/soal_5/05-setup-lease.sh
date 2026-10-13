#!/bin/bash
set -e

# ISI DENGAN MAC ASLI (cat /sys/class/net/eth0/address)
MAC_INO="02:42:3f:b4:7f:00"
MAC_KUSAKABE="02:42:92:66:31:00"
MAC_MIWA="02:42:82:74:5b:00"

CONF=/etc/dhcp/dhcpd.conf

echo "[1/6] Validasi MAC"
for v in MAC_INO MAC_KUSAKABE MAC_MIWA; do
    val="${!v}"
    if ! [[ "$val" =~ ^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$ ]]; then
        echo "ERROR: $v belum diisi atau formatnya salah"
        exit 1
    fi
done
MAC_INO="${MAC_INO,,}"
MAC_KUSAKABE="${MAC_KUSAKABE,,}"
MAC_MIWA="${MAC_MIWA,,}"

echo "[2/6] Ambil subclass pool1/pool2 dari soal 4 dan backup"
SUB_N2=$(grep -E '^subclass "pool[12]"' $CONF || true)
if [ "$(echo "$SUB_N2" | grep -c subclass)" -ne 4 ]; then
    echo "ERROR: subclass pool1/pool2 (soal 4) tidak ditemukan 4 baris di $CONF"
    exit 1
fi
cp $CONF $CONF.bak5

echo "[3/6] Tulis dhcpd.conf"
cat > $CONF <<EOF
# ===== Class Network 2 (soal 4) =====
class "pool1" {
    match hardware;
}
class "pool2" {
    match hardware;
}
$SUB_N2

# ===== Class Network 3: short lease dan long lease =====
class "short-lease" {
    match hardware;
    default-lease-time 1800;
    max-lease-time 1800;
}
subclass "short-lease" 1:$MAC_INO;
subclass "short-lease" 1:$MAC_KUSAKABE;

class "long-lease" {
    match hardware;
    default-lease-time 43200;
    max-lease-time 43200;
}
subclass "long-lease" 1:$MAC_MIWA;

# ===== Network 4: subnet lokal tengen, tanpa pool dinamis =====
subnet 192.226.4.0 netmask 255.255.255.0 {
}

# ===== Network 2: dua pool (soal 4) =====
subnet 192.226.2.0 netmask 255.255.255.0 {
    option routers 192.226.2.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.2.255;
    option domain-name-servers 192.168.122.1, 192.226.1.2, 192.226.1.3;
    option domain-search "K30.com";

    default-lease-time 600;
    max-lease-time 3600;

    pool {
        range 192.226.2.10 192.226.2.35;
        allow members of "pool1";
    }
    pool {
        range 192.226.2.70 192.226.2.95;
        allow members of "pool2";
    }
}

# ===== Network 3: short lease dan long lease =====
subnet 192.226.3.0 netmask 255.255.255.0 {
    option routers 192.226.3.1;
    option subnet-mask 255.255.255.0;
    option broadcast-address 192.226.3.255;
    option domain-name-servers 192.168.122.1, 192.226.1.2, 192.226.1.3;
    option domain-search "K30.com";

    # Short lease: ino, kusakabe
    pool {
        range 192.226.3.10 192.226.3.89;
        allow members of "short-lease";
    }

    # Long lease: miwa
    pool {
        range 192.226.3.100 192.226.3.199;
        allow members of "long-lease";
    }
}
EOF

echo "[4/6] Validasi konfigurasi"
dhcpd -t

echo "[5/6] Restart service"
service isc-dhcp-server restart
service isc-dhcp-server status || true

echo "[6/6] Verifikasi"
pgrep -a dhcpd
ss -ulnp | grep ':67' || true