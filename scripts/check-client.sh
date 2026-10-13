#!/bin/sh
ifdown eth0
ifup eth0

LINE=$(ip -4 -o addr show eth0)
IP=$(echo "$LINE" | awk '{print $4}' | cut -d/ -f1)
CIDR=$(echo "$LINE" | awk '{print $4}' | cut -d/ -f2)
BRD=$(echo "$LINE" | awk '{print $6}')
GW=$(ip route | awk '/^default/{print $3}')
N=$(echo "$IP" | cut -d. -f3)

chk() { if [ "$2" = "$3" ]; then echo "OK    $1: $2"; else echo "SALAH $1: $2 (harusnya $3)"; fi; }

echo "IP: $IP"
chk "prefix"    "$CIDR" "24"
chk "broadcast" "$BRD"  "192.226.$N.255"
chk "gateway"   "$GW"   "192.226.$N.1"
grep -q "192.226.1.2"  /etc/resolv.conf && echo "OK    DNS 192.226.1.2"  || echo "SALAH DNS 192.226.1.2 tidak ada"
grep -q "192.226.1.3"  /etc/resolv.conf && echo "OK    DNS 192.226.1.3"  || echo "SALAH DNS 192.226.1.3 tidak ada"
grep -q "K30.com"      /etc/resolv.conf && echo "OK    search K30.com"   || echo "CEK   search K30.com tidak ada di resolv.conf"