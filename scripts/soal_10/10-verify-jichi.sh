#!/bin/bash
echo "== IP dan route =="; ip -br a; ip route
echo; echo "== Forwarding dan NAT =="
sysctl net.ipv4.ip_forward
iptables -t nat -S POSTROUTING
echo; echo "== Relay =="
cat /etc/default/isc-dhcp-relay
ps -o pid,etime,cmd -C dhcrelay || echo "RELAY MATI"
echo; echo "== DNS =="; cat /etc/resolv.conf
echo; echo "== Konektivitas =="
ping -c 2 192.226.4.10
ping -c 2 8.8.8.8