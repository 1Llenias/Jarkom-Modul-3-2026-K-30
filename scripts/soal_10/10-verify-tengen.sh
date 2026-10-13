#!/bin/bash
CONF=/etc/dhcp/dhcpd.conf
echo "== IP dan route =="; ip -br a; ip route
echo; echo "== Service DHCP server =="
ps -o pid,etime,cmd -C dhcpd || echo "DHCPD MATI"
ss -ulnp | grep ':67' || echo "port 67 tidak listen"
dhcpd -t
echo; echo "== Kebijakan pada dhcpd.conf =="
grep -nE "range|lease-time|fixed-address|domain-" $CONF
echo "Jumlah subclass (harus 7): $(grep -c '^subclass' $CONF)"
echo; echo "== DNS =="; cat /etc/resolv.conf
echo; echo "== Konektivitas =="
ping -c 2 192.226.4.1
ping -c 2 8.8.8.8