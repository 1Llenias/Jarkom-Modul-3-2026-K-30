#!/bin/bash
set -e

# ISI DENGAN MAC ASLI (cat /sys/class/net/eth0/address)
MAC_KUGISAKI="02:42:3b:07:2b:00"
FIXED_IP="192.226.3.99"

CONF=/etc/dhcp/dhcpd.conf

echo "[1/5] Validasi MAC"
if ! [[ "$MAC_KUGISAKI" =~ ^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$ ]]; then
    echo "ERROR: MAC_KUGISAKI belum diisi atau formatnya salah"
    exit 1
fi
MAC_KUGISAKI="${MAC_KUGISAKI,,}"

echo "[2/5] Backup konfigurasi"
cp $CONF $CONF.bak6

echo "[3/5] Tambah reservasi (hapus blok lama jika ada)"
sed -i '/# BEGIN kugisaki/,/# END kugisaki/d' $CONF
cat >> $CONF <<EOF

# BEGIN kugisaki
# Fixed address (VIP): di luar pool short lease (.10-.89) dan long lease (.100-.199)
host kugisaki {
    hardware ethernet $MAC_KUGISAKI;
    fixed-address $FIXED_IP;
}
# END kugisaki
EOF

echo "[4/5] Validasi konfigurasi"
echo "Pool dinamis Network 3:"
grep -n "range 192.226.3" $CONF
dhcpd -t

echo "[5/5] Restart service"
service isc-dhcp-server restart
service isc-dhcp-server status || true

echo "=== Verifikasi ==="
pgrep -a dhcpd
sed -n '/# BEGIN kugisaki/,/# END kugisaki/p' $CONF