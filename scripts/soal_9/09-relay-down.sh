#!/bin/bash
echo "[1/3] Hentikan DHCP Relay"
service isc-dhcp-relay stop || true
sleep 1

# Fallback bila init script tidak benar-benar menghentikan proses
if pgrep dhcrelay >/dev/null; then
    echo "Proses masih hidup, hentikan paksa"
    pkill dhcrelay
    sleep 1
fi

echo "[2/3] Verifikasi relay mati"
if pgrep -a dhcrelay; then
    echo "GAGAL: dhcrelay masih berjalan"
else
    echo "OK: tidak ada proses dhcrelay"
fi

echo "[3/3] IP forwarding dan interface tetap normal (hanya relay yang mati)"
sysctl net.ipv4.ip_forward
ip -br a