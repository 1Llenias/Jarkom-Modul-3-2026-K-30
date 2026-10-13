#!/bin/bash
set -e

CONF=/etc/dhcp/dhcpd.conf
DNS="192.226.1.2, 192.226.1.3, 192.168.122.1"
SEARCH="K30.com"

echo "[1/4] Backup"
cp $CONF $CONF.bak7

echo "[2/4] Samakan DNS, domain-search, dan domain-name di semua subnet"
sed -i '/option domain-search/d' $CONF
sed -i '/option domain-name "/d' $CONF
sed -i "s/^\([[:space:]]*\)option domain-name-servers .*;/\1option domain-name-servers $DNS;\n\1option domain-search \"$SEARCH\";\n\1option domain-name \"$SEARCH\";/" $CONF

N=$(grep -c 'option domain-search' $CONF || true)
if [ "$N" -ne 2 ]; then
    echo "ERROR: domain-search seharusnya ada 2 (Network 2 dan 3), ditemukan $N"
    cp $CONF.bak7 $CONF
    exit 1
fi

echo "[3/4] Validasi"
dhcpd -t
grep -n "domain" $CONF

echo "[4/4] Restart service"
service isc-dhcp-server restart
sleep 1
pgrep -a dhcpd