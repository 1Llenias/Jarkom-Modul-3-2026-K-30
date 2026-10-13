#!/bin/bash
PCAP=/root/dora.pcap
DURASI=40

if ! command -v tcpdump >/dev/null; then
    apt update || true
    apt install -y tcpdump
fi

echo "Capture dimulai selama $DURASI detik pada eth0."
echo ">>> SEKARANG di client jalankan: ifdown eth0; ifup eth0"
timeout $DURASI tcpdump -ni eth0 -s 0 -w $PCAP port 67 or port 68 2>/dev/null
echo "Capture selesai, file: $PCAP"

echo
echo "=== Urutan pesan DHCP ==="
tcpdump -nvvv -r $PCAP 2>/dev/null | grep -E "DHCP-Message|BOOTP/DHCP" | grep -oE "(Discover|Offer|Request|Ack|Nak)" | nl

echo
echo "=== Detail paket (field penting) ==="
tcpdump -nvvv -r $PCAP 2>/dev/null | grep -E "^[0-9:.]+ IP|BOOTP/DHCP|Gateway-IP|Your-IP|Client-Ethernet|DHCP-Message|Server-ID|Requested-IP|Lease-Time|Domain-Name-Server|Domain-Search|Subnet-Mask|Default-Gateway|Broadcast"