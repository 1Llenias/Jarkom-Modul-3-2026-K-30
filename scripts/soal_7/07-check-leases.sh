#!/bin/bash
CONF=/etc/dhcp/dhcpd.conf
LEASES=/var/lib/dhcp/dhcpd.leases

declare -A CLASS NET LO HI
NET[pool1]=2;        LO[pool1]=10;         HI[pool1]=35
NET[pool2]=2;        LO[pool2]=70;         HI[pool2]=95
NET[short-lease]=3;  LO[short-lease]=10;   HI[short-lease]=89
NET[long-lease]=3;   LO[long-lease]=100;   HI[long-lease]=199

# MAC -> class, diambil dari subclass di dhcpd.conf
while read -r cls mac; do
    CLASS[$mac]=$cls
done < <(sed -nE 's/^subclass "([^"]+)" 1:([0-9a-fA-F:]+);.*/\1 \2/p' $CONF | tr 'A-F' 'a-f')

# Lease aktif terakhir per IP (entri terakhir di file menang)
ACTIVE=$(awk '
/^lease /{ip=$2; st=""; en=""; mac=""; bs=""}
/^  starts /{st=$3" "$4; sub(";","",st)}
/^  ends /{en=$3" "$4; sub(";","",en)}
/binding state/{bs=$3; sub(";","",bs)}
/hardware ethernet/{mac=$3; sub(";","",mac)}
/^}/{ if(ip!=""){S[ip]=bs; M[ip]=mac; ST[ip]=st; EN[ip]=en}; ip="" }
END{ for(i in S) if(S[i]=="active") print i, M[i], ST[i], EN[i] }
' $LEASES | sort -t. -k3,3n -k4,4n)

NOW=$(date -u +%s)
FAIL=0

echo "=== Lease aktif (belum kedaluwarsa) ==="
printf "%-15s %-18s %-12s %-8s %s\n" IP MAC KELAS DURASI HASIL
while read -r ip mac sd stm ed etm; do
    [ -z "$ip" ] && continue
    endep=$(date -u -d "$ed $etm" +%s)
    [ "$endep" -lt "$NOW" ] && continue          # sudah kedaluwarsa, lewati
    dur=$(( endep - $(date -u -d "$sd $stm" +%s) ))
    cls=${CLASS[$mac]:-unknown}
    third=$(echo "$ip" | cut -d. -f3); last=${ip##*.}
    res=OK
    if [ "$cls" = "unknown" ]; then
        res="DI LUAR KEBIJAKAN (MAC tidak terdaftar di class)"
    elif [ "$third" != "${NET[$cls]}" ] || [ "$last" -lt "${LO[$cls]}" ] || [ "$last" -gt "${HI[$cls]}" ]; then
        res="DI LUAR POOL $cls"
    fi
    [ "$res" != "OK" ] && FAIL=1
    printf "%-15s %-18s %-12s %-8s %s\n" "$ip" "$mac" "$cls" "${dur}s" "$res"
done <<< "$ACTIVE"

echo
echo "=== Cek tabrakan ==="
DUPIP=$(echo "$ACTIVE" | awk 'NF{print $1}' | sort | uniq -d)
DUPMAC=$(echo "$ACTIVE" | awk 'NF{print $2}' | sort | uniq -d)
[ -n "$DUPIP" ]  && { echo "IP ganda: $DUPIP";   FAIL=1; } || echo "Tidak ada IP ganda"
[ -n "$DUPMAC" ] && { echo "MAC dengan lebih dari satu lease aktif: $DUPMAC"; FAIL=1; } || echo "Tidak ada MAC dengan lease ganda"

echo
echo "=== Fixed address kugisaki (tidak ada di file leases) ==="
sed -n '/# BEGIN kugisaki/,/# END kugisaki/p' $CONF
echo "$ACTIVE" | awk '$1=="192.226.3.99"{f=1} END{ if(f) print "PERINGATAN: 192.226.3.99 muncul sebagai lease pool"; else print "OK: 192.226.3.99 tidak ada di lease pool" }'

echo
[ $FAIL -eq 0 ] && echo "HASIL: semua lease sesuai kebijakan pool" || echo "HASIL: ADA PELANGGARAN, lihat baris di atas"