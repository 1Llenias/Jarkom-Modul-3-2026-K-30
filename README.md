# Jarkom-Modul-3-2026-K-30

| Nama | NRP |
| --- | --- |
| Yuan Banny Albyan | 5027241027 |
| Akbar Reyhan Fabian Susanto | 5027251053 |

---

## 1. Konfigurasi Default Gateway

Topologi menggunakan `jichi` sebagai router utama yang terhubung ke NAT dan empat jaringan internal. Setiap interface pada `jichi` digunakan untuk satu jaringan/subnet. Node `jichi`, `utahime`, `shoko`, `gojo`, dan `geto` menggunakan image **Debinet**, sedangkan node lainnya menggunakan **Alpinet**.

### Konfigurasi Interface Jichi

| Interface | Terhubung ke | IP Jichi | Subnet |
|---|---|---|---|
| `eth0` | NAT1 | DHCP | Internet |
| `eth1` | Switch1 | `192.226.1.1/24` | `192.226.1.0/24` |
| `eth2` | Switch2 | `192.226.2.1/24` | `192.226.2.0/24` |
| `eth3` | Switch5 | `192.226.3.1/24` | `192.226.3.0/24` |
| `eth4` | Switch8 | `192.226.4.1/24` | `192.226.4.0/24` |

Konfigurasi pada `Edit config` node `jichi` (`/etc/network/interfaces`):

```
auto eth0
iface eth0 inet dhcp
    up sysctl -w net.ipv4.ip_forward=1
    up iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

auto eth1
iface eth1 inet static
    address 192.226.1.1
    netmask 255.255.255.0

auto eth2
iface eth2 inet static
    address 192.226.2.1
    netmask 255.255.255.0

auto eth3
iface eth3 inet static
    address 192.226.3.1
    netmask 255.255.255.0

auto eth4
iface eth4 inet static
    address 192.226.4.1
    netmask 255.255.255.0
```

IPv4 forwarding diaktifkan dengan `sysctl -w net.ipv4.ip_forward=1`, dan source NAT dengan aturan `MASQUERADE` pada interface `eth0` sehingga seluruh subnet internal dapat mengakses internet melalui NAT1.

### Konfigurasi IP Static Host

| Subnet | Host | OS | IP Address | Gateway |
|---|---|---|---|---|
| Subnet 1 | utahime | Debinet | `192.226.1.2/24` | `192.226.1.1` |
| | shoko | Debinet | `192.226.1.3/24` | `192.226.1.1` |
| | gojo | Debinet | `192.226.1.4/24` | `192.226.1.1` |
| Subnet 2 | itadori | Alpinet | `192.226.2.2/24` | `192.226.2.1` |
| | fushiguro | Alpinet | `192.226.2.3/24` | `192.226.2.1` |
| | zenin | Alpinet | `192.226.2.4/24` | `192.226.2.1` |
| | okkotsu | Alpinet | `192.226.2.5/24` | `192.226.2.1` |
| Subnet 3 | ino | Alpinet | `192.226.3.2/24` | `192.226.3.1` |
| | kusakabe | Alpinet | `192.226.3.3/24` | `192.226.3.1` |
| | kugisaki | Alpinet | `192.226.3.4/24` | `192.226.3.1` |
| | miwa | Alpinet | `192.226.3.5/24` | `192.226.3.1` |
| Subnet 4 | geto | Debinet | `192.226.4.2/24` | `192.226.4.1` |
| | maki | Alpinet | `192.226.4.3/24` | `192.226.4.1` |
| | panda | Alpinet | `192.226.4.4/24` | `192.226.4.1` |
| | nanami | Alpinet | `192.226.4.5/24` | `192.226.4.1` |
| | todo | Alpinet | `192.226.4.6/24` | `192.226.4.1` |
| | kirara | Alpinet | `192.226.4.7/24` | `192.226.4.1` |
| | tengen | Alpinet | `192.226.4.8/24` | `192.226.4.1` |
| | yaga | Alpinet | `192.226.4.9/24` | `192.226.4.1` |
| | inumaki | Alpinet | `192.226.4.10/24` | `192.226.4.1` |

Contoh konfigurasi pada `Edit config` (utahime, Subnet 1):

```
auto eth0
iface eth0 inet static
    address 192.226.1.2
    netmask 255.255.255.0
    gateway 192.226.1.1
    up echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

Host lain menggunakan format yang sama dengan `address` dan `gateway` sesuai tabel di atas.

**Topology**

![](./assets/1-1-topologi.png)

**Test Ping Jichi ke Internet**

![](./assets/1-2-test-ping-jichi.png)

**Test Ping Host ke Gateway**

![](./assets/1-3-test-ping-subnet-1.png)

![](./assets/1-4-test-ping-subnet-2.png)

![](./assets/1-5-test-ping-subnet-3.png)

![](./assets/1-6-test-ping-subnet-4.png)

![](./assets/1-7-test-ping-subnet-4.png)

**Test Ping Host ke Internet**

![](./assets/1-8-test-ping-internet.png)

![](./assets/1-9-test-ping-internet.png)

![](./assets/1-10-test-ping-internet.png)

![](./assets/1-11-test-ping-internet.png)

![](./assets/1-12-test-ping-internet.png)

---

## 2. Konfigurasi DHCP Server (Tengen)

`tengen` (`192.226.4.10`) dikonfigurasi sebagai DHCP server menggunakan `isc-dhcp-server`. Network 4 dideklarasikan sebagai subnet lokal tanpa pool dinamis, sedangkan Network 2 dan Network 3 disiapkan scope DHCP-nya.

### Konfigurasi

| Network | Subnet | Range DHCP | Router | DNS | Lease (default/max) |
|---|---|---|---|---|---|
| Network 4 | `192.226.4.0/24` | - (tanpa pool) | - | - | - |
| Network 2 | `192.226.2.0/24` | `192.226.2.100 - 192.226.2.200` | `192.226.2.1` | `8.8.8.8` | 600 / 3600 |
| Network 3 | `192.226.3.0/24` | `192.226.3.100 - 192.226.3.200` | `192.226.3.1` | `8.8.8.8` | 600 / 3600 |

Langkah yang dilakukan:

1. Memastikan `tengen` memiliki akses internet (`ping 8.8.8.8`).
2. Menginstal `isc-dhcp-server` dengan `apt install isc-dhcp-server -y`.
3. Menentukan interface DHCP pada `/etc/default/isc-dhcp-server` dengan `INTERFACESv4="eth0"`.
4. Menulis `/etc/dhcp/dhcpd.conf` yang berisi tiga deklarasi subnet di atas.
5. Memvalidasi konfigurasi dengan `dhcpd -t`, lalu menjalankan service dan mengaktifkannya saat boot.

Seluruh langkah dijalankan menggunakan script `setup-dhcp.sh`.

### Penjelasan

Subnet Network 4 harus dideklarasikan karena `isc-dhcp-server` mewajibkan adanya deklarasi subnet yang cocok dengan IP interface tempat service listen (`eth0` = `192.226.4.10`). Tanpa deklarasi tersebut, service gagal berjalan dengan error "No subnet declaration for eth0". Subnet ini dibiarkan tanpa `range` karena Network 4 menggunakan IP statis dan tidak dialokasikan secara dinamis. Scope Network 2 dan Network 3 disiapkan lengkap dengan range, gateway, DNS, dan lease time agar siap melayani client pada subnet tersebut.

### Verifikasi

**IP tengen**

![](./assets/2-1-ip-tengen.png)

**Isi dhcpd.conf**

![](./assets/2-2-dhcpd-conf.png)

**Interface DHCP**

![](./assets/2-3-interfaces.png)

**Validasi konfigurasi (`dhcpd -t`)**

![](./assets/2-4-dhcpd-test.png)

**Status service dan enable saat boot**

![](./assets/2-5-service-status.png)

---

## 3. Konfigurasi DHCP Relay (Jichi)

Client pada Network 2 dan Network 3 mengirim permintaan DHCP berupa broadcast yang tidak diteruskan router ke subnet lain, sehingga tidak dapat mencapai DHCP server `tengen` (`192.226.4.10`) di Network 4. Untuk mengatasinya, `jichi` dikonfigurasi sebagai DHCP Relay yang meneruskan permintaan tersebut ke `tengen`.

### Konfigurasi Relay

| Parameter | Nilai |
|---|---|
| Node relay | `jichi` |
| Package | `isc-dhcp-relay` |
| `SERVERS` | `192.226.4.10` (tengen) |
| `INTERFACES` | `eth2 eth3 eth4` |
| IP forwarding | Aktif (`net.ipv4.ip_forward=1`) |

| Interface | Peran | Network |
|---|---|---|
| `eth2` | Menuju client | Network 2 (`192.226.2.0/24`) |
| `eth3` | Menuju client | Network 3 (`192.226.3.0/24`) |
| `eth4` | Menuju DHCP server | Network 4 (`192.226.4.0/24`) |

Langkah yang dilakukan:

1. Mengaktifkan IP forwarding dan menyimpannya pada `/etc/sysctl.conf`.
2. Memastikan `jichi` dapat menjangkau `tengen` (`ping 192.226.4.10`).
3. Menginstal `isc-dhcp-relay` dengan `apt install isc-dhcp-relay -y`.
4. Mengatur `/etc/default/isc-dhcp-relay` seperti pada tabel di atas.
5. Menjalankan relay dengan `service isc-dhcp-relay restart` dan menambahkannya pada `up` di `/etc/network/interfaces` agar aktif otomatis saat node dinyalakan.

Seluruh langkah dijalankan menggunakan script `setup-relay.sh`.

### Konfigurasi Client

Client yang diuji diubah dari IP static menjadi DHCP:

| Subnet | Client | Peran |
|---|---|---|
| Network 2 | itadori | Klien DHCP Pool 1 |
| Network 2 | zenin | Klien DHCP Pool 2 |
| Network 3 | ino | Klien short lease |
| Network 3 | miwa | Klien long lease |

```
auto eth0
iface eth0 inet dhcp
```

### Penjelasan

Relay menerima broadcast `DHCPDISCOVER` dari client pada `eth2` atau `eth3`, lalu meneruskannya secara unicast ke `tengen` dengan mencantumkan alamat interface asal (`192.226.2.1` atau `192.226.3.1`). Berdasarkan alamat tersebut, `tengen` memilih subnet yang sesuai, yaitu scope Network 2 atau Network 3, dan mengirim penawaran balik melalui relay hingga client menerima konfigurasinya. Interface `eth4` dimasukkan karena relay juga harus berkomunikasi dengan server di Network 4.

### Verifikasi

**Konfigurasi relay pada jichi**

![](./assets/3-1-relay-config.png)

**IP forwarding, status service, dan proses relay**

![](./assets/3-2-relay-status.png)

**Client Network memperoleh lease** (`ip -br a`, `ip route`)

![](./assets/3-3-client.png)

**Lease tercatat pada DHCP server tengen** (`cat /var/lib/dhcp/dhcpd.leases`)

![](./assets/3-4-tengen-leases.png)

---

## 4. Konfigurasi Dua Pool DHCP pada Network 2 (Tengen)

Network 2 memiliki dua kelompok client yang harus menerima jatah alamat berbeda, sedangkan semuanya berada pada subnet yang sama. Karena itu, pemisahan dilakukan dengan **DHCP class berdasarkan MAC Address** pada `tengen`.

### Rencana Pool

| Pool | Range | Client | Peran |
|---|---|---|---|
| Pool 1 | `192.226.2.10 - 192.226.2.35` | itadori, fushiguro | Klien DHCP Pool 1 |
| Pool 2 | `192.226.2.70 - 192.226.2.95` | zenin, okkotsu | Klien DHCP Pool 2 |
| Tidak dialokasikan | `192.226.2.36 - 192.226.2.69` | - | Tidak dideklarasikan pada pool mana pun |

### MAC Address Client

| Client | Class | MAC Address |
|---|---|---|
| itadori | pool1 | `02:42:ba:a1:15:00` |
| fushiguro | pool1 | `02:42:49:25:0e:00` |
| zenin | pool2 | `02:42:04:ee:12:00` |
| okkotsu | pool2 | `02:42:a0:51:6f:00` |

Langkah yang dilakukan:

1. Mengambil MAC Address tiap client dengan `cat /sys/class/net/eth0/address`.
2. Mengubah client menjadi DHCP (`iface eth0 inet dhcp`).
3. Mendeklarasikan class `pool1` dan `pool2` dengan `match hardware`, lalu mendaftarkan MAC setiap client sebagai `subclass`.
4. Membuat dua blok `pool` pada subnet Network 2, masing-masing dengan `range` dan `allow members of` sesuai class.
5. Memvalidasi dengan `dhcpd -t` lalu merestart service.

Seluruh langkah dijalankan menggunakan script `04-setup-pools.sh`.

### Penjelasan

Dua pool pada satu subnet tidak dapat dibedakan hanya dari alamat jaringan, karena permintaan semua client datang dari subnet yang sama. Dengan class berbasis MAC, `dhcpd` mencocokkan MAC pengirim ke `subclass` yang sesuai, lalu hanya memberikan alamat dari pool yang mengizinkan class tersebut (`allow members of`). Rentang `192.226.2.36 - 192.226.2.69` tidak dimasukkan ke `range` pool mana pun, sehingga tidak pernah dialokasikan.

### Verifikasi

**Konfigurasi dhcpd.conf**

![](./assets/4-1-dhcpd-conf.png)

**itadori dan fushiguro (Pool 1)**

![](./assets/4-2-pool.png)

**Lease pada tengen**

![](./assets/4-3-leases.png)

---

## 5. Short Lease dan Long Lease pada Network 3 (Tengen)

Tim lapangan pada Network 3 memiliki durasi operasi berbeda, sehingga `tengen` dikonfigurasi memberikan lease time yang berbeda per kelompok client. Pemisahan dilakukan dengan **DHCP class berdasarkan MAC Address**, karena seluruh client berada pada subnet yang sama.

### Rencana Pool dan Lease Time

| Kelas | Client | Range | Default lease | Max lease |
|---|---|---|---|---|
| `short-lease` | ino, kusakabe | `192.226.3.10 - 192.226.3.89` | 1800 detik (30 menit) | 1800 detik |
| `long-lease` | miwa | `192.226.3.100 - 192.226.3.199` | 43200 detik (12 jam) | 43200 detik |

### DHCP Options Network 3

| Option | Nilai |
|---|---|
| `routers` | `192.226.3.1` |
| `domain-name-servers` | `192.226.1.2`, `192.226.1.3` |
| `domain-search` | `K30.com` |

### MAC Address Client

| Client | Class | MAC Address |
|---|---|---|
| ino | short-lease | `02:42:3f:b4:7f:00` |
| kusakabe | short-lease | `02:42:92:66:31:00` |
| miwa | long-lease | `02:42:82:74:5b:00` |

Langkah yang dilakukan:

1. Mengambil MAC Address ino, kusakabe, dan miwa dengan `cat /sys/class/net/eth0/address`.
2. Mendeklarasikan class `short-lease` dan `long-lease` dengan `match hardware`, masing-masing dengan `default-lease-time` dan `max-lease-time` sesuai kebutuhan, lalu mendaftarkan MAC client sebagai `subclass`.
3. Mengganti range tunggal Network 3 dengan dua blok `pool` yang dibatasi `allow members of`.
4. Menambahkan `option domain-name-servers 192.226.1.2, 192.226.1.3;` dan `option domain-search "K30.com";` pada subnet Network 3.
5. Memvalidasi dengan `dhcpd -t` lalu merestart service.

Seluruh langkah dijalankan menggunakan script `05-setup-lease.sh`.

### Penjelasan

Lease time dipasang pada class, bukan pada subnet, sehingga client yang cocok dengan class tersebut menerima durasi sesuai kelasnya, sedangkan pool dibatasi agar masing-masing class hanya mendapat alamat dari rentangnya sendiri. Nilai `default-lease-time` dan `max-lease-time` dibuat sama agar durasi lease persis 30 menit untuk short lease dan 12 jam untuk long lease. DNS dan domain-search dipasang pada subnet sehingga diterima semua client Network 3.

### Verifikasi

**Konfigurasi dhcpd.conf**

![](./assets/5-1-dhcpd-conf.png)

**clients**

![](./assets/5-2-short-long-leases.png)

**Lease pada tengen (starts dan ends)**

![](./assets/5-3-leases.png)

---

## 6. DHCP Static Lease (Fixed Address) untuk Kugisaki

Kugisaki ditetapkan sebagai personel VIP yang harus selalu memperoleh alamat yang sama. Untuk itu `tengen` dikonfigurasi dengan reservasi berdasarkan MAC Address (fixed address), sehingga alamat ditentukan oleh DHCP server berdasarkan identitas client, bukan diatur manual pada client.

### Reservasi

| Parameter | Nilai |
|---|---|
| Client | kugisaki |
| MAC Address | `02:42:3b:07:2b:00` |
| Fixed address | `192.226.3.99` |
| Network | Network 3 (`192.226.3.0/24`) |

### Posisi Alamat terhadap Pool Dinamis

| Kelompok | Range |
|---|---|
| Short lease | `192.226.3.10 - 192.226.3.89` |
| Fixed address kugisaki | `192.226.3.99` |
| Long lease | `192.226.3.100 - 192.226.3.199` |

Alamat `192.226.3.99` berada di luar seluruh pool dinamis sehingga tidak akan dialokasikan kepada client lain.

Langkah yang dilakukan:

1. Mengambil MAC Address kugisaki dengan `cat /sys/class/net/eth0/address`.
2. Menambahkan blok `host kugisaki` dengan `hardware ethernet` dan `fixed-address 192.226.3.99` pada `/etc/dhcp/dhcpd.conf`.
3. Memvalidasi konfigurasi dengan `dhcpd -t` lalu merestart service.
4. Me-renew lease pada kugisaki dengan `ifdown eth0` dan `ifup eth0`.

Seluruh langkah dijalankan menggunakan script `06-setup-fixed.sh`.

### Penjelasan

Pada fixed address, DHCP server mencocokkan MAC Address client dengan deklarasi `host`, lalu memberikan IP yang telah ditentukan. Berbeda dengan static IP, client tetap menggunakan DHCP, sehingga opsi lain seperti gateway dan DNS tetap diterima otomatis dari server. Karena alamat reservasi berada di luar range pool mana pun, tidak ada risiko alamat tersebut dialokasikan kepada client lain.

### Verifikasi

**Konfigurasi reservasi dan validasi**

![](./assets/6-1-host-config.png)

**Kugisaki memperoleh alamat sesuai reservasi**

![](./assets/6-2-kugisaki-ip.png)

**Kugisaki setelah renew kedua (alamat tetap)**

![](./assets/6-3-kugisaki-renew.png)

**Lease pada tengen**

![](./assets/6-4-leases.png)

---

## 7. Verifikasi Konfigurasi Jaringan Client dan Lease

Setelah seluruh aturan alokasi diterapkan, dilakukan verifikasi bahwa setiap client Divisi A (Network 2) dan Divisi B (Network 3) menerima konfigurasi sesuai wilayahnya, dan bahwa lease pada `tengen` sesuai kebijakan pool tanpa tabrakan alamat.

### Konfigurasi yang Diterapkan

| Parameter | Network 2 (Divisi A) | Network 3 (Divisi B) |
|---|---|---|
| Subnet mask | `255.255.255.0` (/24) | `255.255.255.0` (/24) |
| Gateway | `192.226.2.1` | `192.226.3.1` |
| Broadcast | `192.226.2.255` | `192.226.3.255` |
| DNS | `192.226.1.2`, `192.226.1.3`, `192.168.122.1` | `192.226.1.2`, `192.226.1.3`, `192.168.122.1` |
| Domain-search | `K30.com` | `K30.com` |

Opsi DNS dan domain-search pada subnet Network 2 disamakan dengan Network 3 menggunakan script `07-update-options.sh`.

### Hasil Pemeriksaan Client

| Divisi | Client | Peran | IP diterima | Gateway | Broadcast | Sesuai pool |
|---|---|---|---|---|---|---|
| A | itadori | Pool 1 | `192.226.2.10` | `192.226.2.1` | `192.226.2.255` | `.2.10 - .2.35` |
| A | fushiguro | Pool 1 | `192.226.2.11` | `192.226.2.1` | `192.226.2.255` | `.2.10 - .2.35` |
| A | zenin | Pool 2 | `192.226.2.70` | `192.226.2.1` | `192.226.2.255` | `.2.70 - .2.95` |
| A | okkotsu | Pool 2 | `192.226.2.71` | `192.226.2.1` | `192.226.2.255` | `.2.70 - .2.95` |
| B | ino | Short lease | `192.226.3.10` | `192.226.3.1` | `192.226.3.255` | `.3.10 - .3.89` |
| B | kusakabe | Short lease | `192.226.3.11` | `192.226.3.1` | `192.226.3.255` | `.3.10 - .3.89` |
| B | miwa | Long lease | `192.226.3.101` | `192.226.3.1` | `192.226.3.255` | `.3.100 - .3.199` |
| B | kugisaki | Fixed address | `192.226.3.99` | `192.226.3.1` | `192.226.3.255` | Di luar pool (reservasi) |

### Pencocokan Lease pada Tengen

Lease dicocokkan dengan `/var/lib/dhcp/dhcpd.leases` menggunakan script `07-check-leases.sh`, yang memeriksa bahwa setiap lease aktif berada pada pool kelasnya, tidak ada alamat atau MAC ganda, serta alamat `192.226.3.99` tidak muncul sebagai lease pool. Rentang `192.226.2.36 - 192.226.2.69` tidak dialokasikan kepada client mana pun. Alamat kugisaki tidak tercatat pada file leases karena merupakan reservasi `fixed-address`, bukan lease dinamis.

### Verifikasi

**Konfigurasi opsi DHCP pada tengen**

![](./assets/7-1-options.png)

**Divisi A: itadori, fushiguro, zenin, okkotsu** (`ip -br a`, `ip route`, `cat /etc/resolv.conf`)

![](./assets/7-2-divisi-a.png)

**Divisi B: ino, kusakabe, miwa, kugisaki** (`ip -br a`, `ip route`, `cat /etc/resolv.conf`)

![](./assets/7-3-divisi-b.png)

**Hasil pencocokan lease pada tengen**

![](./assets/7-4-check-leases.png)

**Isi dhcpd.leases**

![](./assets/7-5-leases.png)

---

## 8. Packet Capture Proses DHCP (DORA)

Untuk membuktikan proses pemberian alamat berjalan sesuai protokol, dilakukan packet capture menggunakan `tcpdump` pada `tengen` saat client `ino` (Network 3) meminta lease baru melalui DHCP Relay `jichi`.

Capture dijalankan dengan script `08-capture-dora.sh` pada interface `eth0` tengen (filter port 67 dan 68), sementara pada `ino` dijalankan `ifdown eth0` dan `ifup eth0`.

### Urutan Pesan DHCP

| No | Pesan | Arah | Keterangan |
|---|---|---|---|
| 1 | DHCPDISCOVER | jichi (`192.226.4.1`) → tengen (`192.226.4.10`) | Permintaan client yang diteruskan relay |
| 2 | DHCPOFFER | tengen (`192.226.4.10`) → jichi (`192.226.3.1`) | Penawaran alamat |
| 3 | DHCPREQUEST | jichi (`192.226.4.1`) → tengen (`192.226.4.10`) | Client meminta alamat yang ditawarkan |
| 4 | DHCPACK | tengen (`192.226.4.10`) → jichi (`192.226.3.1`) | Konfirmasi lease |

### Field yang Diidentifikasi

| Field | Nilai |
|---|---|
| Server identifier | `192.226.4.10` (tengen) |
| Client MAC | `02:42:3f:b4:7f:00` |
| Alamat diberikan (Your-IP) | `192.226.3.10` |
| Lease time | `1800 detik` |
| giaddr (Gateway-IP) | `192.226.3.1` |
| Hops | `1` |
| xid | `0xf719b78` |

### Penjelasan

Client belum memiliki alamat dan hanya dapat melakukan broadcast pada subnetnya, sehingga request tidak dapat menyeberang ke Network 4. `jichi` yang berperan sebagai relay menerima broadcast tersebut pada `eth3`, lalu meneruskannya secara unicast ke `tengen` sambil mengisi field **giaddr** dengan alamat interface penerima, yaitu `192.226.3.1`. Berdasarkan giaddr, `tengen` memilih subnet Network 3 dan class yang sesuai, lalu membalas ke alamat giaddr tersebut. Nilai giaddr `192.226.3.1` sesuai dengan IP `eth3` jichi yang menerima request dari subnet client. Lease time `1800` detik sesuai kebijakan short lease untuk `ino`, dan keempat pesan memiliki `xid` yang sama sehingga merupakan satu transaksi yang utuh.

### Verifikasi

**Urutan DORA pada tengen**

![](./assets/8-1-dora-urutan.png)

**Detail field (giaddr, Your-IP, Server-ID, Lease-Time)**

![](./assets/8-2-dora-detail.png)

**Client memperoleh alamat**

![](./assets/8-3-client-ip.png)

---

## 9. Simulasi Gangguan DHCP Relay dan Pemulihan

Untuk menunjukkan peran DHCP Relay, service relay pada `jichi` dihentikan, lalu client `ino` (Network 3) dipaksa meminta lease baru. Setelah gejala dicatat, relay dipulihkan dan permintaan diulang.

### Kondisi Normal

| Parameter | Nilai |
|---|---|
| Client | ino (Network 3) |
| IP | `192.226.3.10` |
| Gateway | `192.226.3.1` |

![](./assets/9-1-kondisi-normal.png)

### Gangguan: Relay Dihentikan

Relay dihentikan dengan `service isc-dhcp-relay stop` menggunakan script `09-relay-down.sh`. Proses `dhcrelay` tidak lagi berjalan, sementara IP forwarding dan interface `jichi` tetap aktif.

![](./assets/9-2-relay-stop.png)

### Gejala pada Client

Pada `ino` dijalankan `ifdown eth0` dan `ifup eth0`.

| Pengamatan | Hasil |
|---|---|
| Proses `ifup eth0` | udhcpc mengirim discover berulang dan gagal |
| `ip -br a` | tidak ada alamat IPv4 |
| `ip route` | tidak ada default route |
| Capture `eth3` jichi | DHCPDISCOVER berulang tanpa DHCPOFFER |
| Capture `eth4` jichi / tengen | Tidak ada paket DHCP yang diteruskan |

![](./assets/9-3-gejala-client.png)

![](./assets/9-4-capture-gangguan.png)

### Pemulihan: Relay Dijalankan Kembali

Relay dijalankan kembali dengan `service isc-dhcp-relay restart` menggunakan script `09-relay-up.sh`.

![](./assets/9-5-relay-up.png)

### Hasil Setelah Pemulihan

| Parameter | Nilai |
|---|---|
| IP diterima | `192.226.3.10` (pool short lease `192.226.3.10 - 192.226.3.89`) |
| Gateway | `192.226.3.1` |

![](./assets/9-6-client-pulih.png)

![](./assets/9-7-lease-tengen.png)

### Penjelasan

Client yang belum memiliki alamat hanya dapat mengirim DHCPDISCOVER secara broadcast, dan broadcast tidak diteruskan oleh router antar-subnet. Saat relay mati, request berhenti di `eth3` jichi dan tidak pernah sampai ke `tengen` di Network 4, sehingga tidak ada OFFER dan client tidak memperoleh alamat maupun gateway. Setelah relay dipulihkan, request kembali diteruskan ke `tengen` dengan giaddr `192.226.3.1`, dan client memperoleh alamat dari pool yang benar dengan gateway semula.

---

## 10. Persistence: Autostart DHCP Server dan DHCP Relay

Agar pemulihan bertahan setelah node direstart, `isc-dhcp-server` pada `tengen` dan `isc-dhcp-relay` pada `jichi` diaktifkan agar berjalan otomatis saat node dinyalakan. Image yang digunakan tidak menyediakan `systemctl`, sehingga autostart dilakukan melalui baris `up` pada `/etc/network/interfaces` (Edit config), yang dijalankan setelah interface aktif.

### Konfigurasi Autostart

| Node | Layanan | Baris pada Edit config |
|---|---|---|
| tengen | DHCP Server | `up service isc-dhcp-server restart` pada blok `eth0` |
| jichi | DHCP Relay | `up service isc-dhcp-relay restart` pada blok `eth4` |

Baris relay ditempatkan pada blok `eth4` karena merupakan interface terakhir yang aktif, sehingga `eth2`, `eth3`, dan `eth4` sudah siap saat relay berjalan. IP forwarding dan source NAT pada `jichi` juga tetap diaktifkan melalui baris `up` pada `eth0`.

### Kondisi Sebelum Restart

![](./assets/10-1-jichi-tengen-sebelum.png)

### Restart Node

Node `jichi` dan `tengen` di-stop lalu di-start dari GNS3. Layanan tidak dijalankan manual setelah node menyala.

### Verifikasi Setelah Restart

**jichi: IP, forwarding, NAT, dan relay**

![](./assets/10-2-jichi-sesudah.png)

**tengen: IP, service DHCP, dan konfigurasi**

![](./assets/10-3-tengen-sesudah.png)

Kolom `etime` pada `ps` menunjukkan proses `dhcpd` dan `dhcrelay` baru berjalan setelah node dinyalakan, sehingga autostart berfungsi.

**Client Network 2 (Divisi A)**

![](./assets/10-4-client-network2.png)

**Client Network 3 (Divisi B)**

![](./assets/10-5-client-network3.png)

**Pencocokan lease dan kebijakan pool pada tengen**

![](./assets/10-6-check-leases.png)

### Hasil Pemeriksaan Kebijakan

| Kebijakan | Hasil |
|---|---|
| Pool 1 (`192.226.2.10 - 35`): itadori, fushiguro | `192.226.2.10 dan 192.226.2.11` |
| Pool 2 (`192.226.2.70 - 95`): zenin, okkotsu | `192.226.2.70 dan 192.226.2.71` |
| Short lease 1800 detik (`192.226.3.10 - 89`): ino, kusakabe | `192.226.3.11 dan 192.226.3.10` |
| Long lease 43200 detik (`192.226.3.100 - 199`): miwa | `192.226.3.101` |
| Fixed address `192.226.3.99`: kugisaki | `192.226.3.99` |
| Gateway client | `192.226.2.1` dan `192.226.3.1` |

### Kesimpulan

Setelah kedua node direstart, DHCP Server dan DHCP Relay berjalan kembali tanpa intervensi manual. Seluruh client Network 2 dan 3 memperoleh alamat sesuai kebijakan pool, gateway semula, dan konektivitas eksternal, sementara fixed address kugisaki tetap `192.226.3.99`.

---

## 11. DNS Master dan Slave untuk `jujutsu.K30.com`

Utahime (`192.226.1.2`) menjadi DNS Master dan Shoko (`192.226.1.3`) menjadi DNS Slave agar nama pos dapat di-resolve tanpa menghafal alamat IP. Konfigurasi menggunakan BIND9 dan domain `jujutsu.K30.com` (`<xxxx>` pada soal diisi `K30`).

### Konfigurasi

| Node | Script | Peran dan pengaturan utama |
|---|---|---|
| utahime | [`utahime_soal11.sh`](scripts/soal_11/utahime_soal11.sh) | Membuat zona master di `/etc/bind/db.jujutsu.K30.com`; `allow-transfer` hanya ke `192.226.1.3`, serta `notify` ke Shoko. |
| shoko | [`shoko_soal11.sh`](scripts/soal_11/shoko_soal11.sh) | Membuat zona slave dengan `masters { 192.226.1.2; }`; hasil transfer disimpan di `/var/cache/bind/db.jujutsu.K30.com`. |

Zona master memiliki SOA dengan server utama `ns1.jujutsu.K30.com`, kontak `admin.jujutsu.K30.com`, dan serial awal `2026101401`. Record NS menunjuk `ns1` (Utahime) dan `ns2` (Shoko), dengan record A masing-masing `192.226.1.2` dan `192.226.1.3`. Record A untuk `utahime`, `shoko`, dan `gojo` juga dibuat; `gojo.jujutsu.K30.com` mengarah ke `192.226.1.4`. Kedua server mengizinkan query dari client dan tidak menyediakan recursion.

Script master memeriksa konfigurasi dengan `named-checkconf` dan file zona dengan `named-checkzone`, lalu me-restart layanan. Pada script Shoko, perintah `named-checkzone` masih menunjuk `/etc/bind/db.jujutsu.K30.com` (path master), sedangkan file zona slave sebenarnya berada di `/var/cache/bind/db.jujutsu.K30.com` setelah transfer. Karena itu, pemeriksaan zona slave dilakukan setelah file tersebut terbentuk.

### Sinkronisasi dan pengujian

1. Jalankan script konfigurasi pada Utahime, lalu pada Shoko. Periksa file zona hasil transfer di Shoko dengan `ls -l /var/cache/bind/`.
2. Jalankan [`utahime_soal11_test.sh`](scripts/soal_11/utahime_soal11_test.sh) di Utahime. Script ini menaikkan serial menjadi `2026101402`, menambahkan `test.jujutsu.K30.com A 192.226.1.99`, lalu menjalankan `rndc reload`. Pengaturan `notify` membuat Shoko memeriksa serial dan mengambil zona terbaru dari master.
3. Jalankan [`shoko_soal11_test.sh`](scripts/soal_11/shoko_soal11_test.sh) di Shoko untuk melihat file zona serta meng-query SOA dan record `test`. Dari client, misalnya Itadori, bandingkan jawaban kedua server:

   ```sh
   dig @192.226.1.2 jujutsu.K30.com SOA +short
   dig @192.226.1.3 jujutsu.K30.com SOA +short
   dig @192.226.1.2 test.jujutsu.K30.com A +short
   dig @192.226.1.3 test.jujutsu.K30.com A +short
   ```

Serial SOA `2026101402` pada kedua server menunjukkan bahwa Shoko sudah menerima versi zona terbaru; record `test` seharusnya menghasilkan `192.226.1.99` dari keduanya. Query A untuk nama pos dan NS untuk zona juga dapat memastikan nama serta kedua server DNS terdaftar.

### Bukti query dari Itadori

**SOA di Utahime dan Shoko memiliki serial `2026101402`**

![](./assets/11-1-evidence_from_itadori.png)

**`gojo.jujutsu.K30.com` dijawab sebagai `192.226.1.4` oleh kedua server**

![](./assets/11-2-annother_evidence_from%20_itadori.png)

**Record NS di Shoko menunjuk `ns1` dan `ns2` beserta alamatnya**

![](./assets/11-3-another_evidence_from_itadori.png)

---

## 12. A Record, CNAME, Reverse DNS, dan DNS Forwarder

Pintu masuk utama domain `jujutsu.K30.com` diarahkan ke Gojo (`192.226.1.4`). Nama `www.jujutsu.K30.com` dibuat sebagai alias domain utama. Zona reverse DNS untuk subnet `192.226.1.0/24` digunakan agar alamat IP dapat dicari kembali melalui PTR. BIND9 juga meneruskan query domain internet ke gateway `192.168.122.1`.

### Konfigurasi pada script

| Node | Script | Pengaturan |
|---|---|---|
| Utahime | [`utahime_soal12.sh`](scripts/soal_12/utahime_soal12.sh) | Menambahkan `@ IN A 192.226.1.4` dan `www IN CNAME jujutsu.K30.com.` pada zona forward dengan serial `2026101403`; membuat zona master `1.226.192.in-addr.arpa` dan mengizinkan transfer ke Shoko. |
| Shoko | [`shoko_soal12.sh`](scripts/soal_12/shoko_soal12.sh) | Menjadi slave untuk zona forward dan reverse, dengan Utahime (`192.226.1.2`) sebagai master. |
| Keduanya | Kedua script di atas | Mengaktifkan recursion dan `forward only` ke `192.168.122.1`, sehingga query di luar zona lokal dikirim ke DNS gateway. |

Record `4 IN PTR` pada zona reverse mewakili IP `192.226.1.4`. Setelah perubahan zona dan `rndc reload`, Shoko dapat menerima pembaruan melalui mekanisme transfer zona yang telah disiapkan pada Soal 11.

### Pengujian dari Itadori

Script [`itadori_soal12_test.sh`](scripts/soal_12/itadori_soal12_test.sh) menjalankan query CNAME pada kedua server, A record domain utama, PTR IP Gojo pada kedua server, serta query dan `ping` ke `google.com`. Perintah inti yang dapat dijalankan langsung:

```sh
dig @192.226.1.2 www.jujutsu.K30.com CNAME +noall +answer
dig @192.226.1.3 www.jujutsu.K30.com CNAME +noall +answer
dig @192.226.1.2 jujutsu.K30.com A +short
dig @192.226.1.2 -x 192.226.1.4 +noall +answer
dig @192.226.1.3 -x 192.226.1.4 +noall +answer
dig @192.226.1.2 google.com +short
dig @192.226.1.3 google.com +short
ping -c3 google.com
```

Hasil pada gambar menunjukkan CNAME `www` menuju `jujutsu.K30.com`, A record domain utama menuju `192.226.1.4`, kedua DNS menjawab query PTR, dan `google.com` berhasil di-resolve serta di-ping (3 paket diterima).

![](./assets/12-1-evidence_from_itadori.png)

**Catatan ketidaksesuaian:** PTR dalam [`utahime_soal12.sh`](scripts/soal_12/utahime_soal12.sh) saat ini menunjuk `jujutsu.K01.com.`; hasil `dig` pada gambar juga menunjukkan `K01`, sehingga syarat reverse DNS kembali ke domain resmi `jujutsu.K30.com` belum terpenuhi. SOA dan NS zona reverse memakai `K01` pula. Selain itu, baris `named-checkzone` untuk zona forward mengacu pada file `db.jujutsu.K01.com` yang tidak dibuat oleh script. Sebelum menganggap konfigurasi selesai, ubah referensi tersebut menjadi `K30`, jalankan validasi zona yang benar, lalu ulangi query PTR hingga jawabannya `jujutsu.K30.com.`.

---

## 13. Replikasi MariaDB Master–Slave

Yaga (`192.226.4.9`) menjadi DB-Master dan Inumaki (`192.226.4.10`) menjadi DB-Slave untuk database `db_shibuya_K30` (`<xxxx>` diisi `K30`). Tabel `request_logs` menyimpan `id`, `client_ip`, `request_path`, dan `created_at`.

### Konfigurasi

| Node | Script | Pengaturan utama |
|---|---|---|
| yaga | [`yaga_soal_13.sh`](scripts/soal_13/yaga_soal_13.sh) | MariaDB mendengarkan pada `0.0.0.0`, memakai `server-id=1`, `log_bin=mysql-bin`, dan `binlog_format=MIXED`; membuat database dan tabel. |
| inumaki | [`inumaki_soal_13.sh`](scripts/soal_13/inumaki_soal_13.sh) | MariaDB memakai `server-id=2`, `relay_log=relay-bin`, dan `read_only=1`; menjalankan `CHANGE MASTER TO` menuju Yaga dengan `MASTER_USE_GTID=slave_pos`, lalu `START SLAVE`. |

Pada master, akun `repl`@`192.226.4.%` diberi hak `REPLICATION SLAVE`. Akun `shibuya`@`192.226.4.%` diberi hak pada `db_shibuya_K30.*` agar node Network 4 dapat mengakses database dari jarak jauh. Pola host ini membatasi asal koneksi ke Network 4; alamat `bind-address=0.0.0.0` membuat MariaDB menerima koneksi pada interface jaringan.

### Pengujian dan bukti

1. Jalankan script konfigurasi Yaga, lalu Inumaki. Script Inumaki memeriksa `SHOW SLAVE STATUS\G` dan isi `request_logs`.
2. Jalankan [`yaga_soal_13_test.sh`](scripts/soal_13/yaga_soal_13_test.sh) untuk memeriksa binary log dan `server_id`, lalu menyisipkan baris baru ke `request_logs`.
3. Jalankan [`inumaki_soal_13_test.sh`](scripts/soal_13/inumaki_soal_13_test.sh) **setelah** insert untuk memastikan `Slave_IO_Running` dan `Slave_SQL_Running` bernilai `Yes`, `Seconds_Behind_Master` kembali `0`, serta baris baru tampil pada slave. [`geto_soal_13_test.sh`](scripts/soal_13/geto_soal_13_test.sh) menguji koneksi remote dari node Network 4 ke kedua server menggunakan akun `shibuya`.

Gambar pertama menunjukkan `log_bin=ON`, `server_id=1`, insert baris `id=6` dengan path `/test-154025` pada Yaga, hak akses kedua akun, dan query remote dari Geto ke Inumaki (`192.226.4.8`) yang sudah menampilkan baris `id=6` tersebut. Gambar kedua menunjukkan Inumaki terhubung ke `192.226.4.9`, kedua thread replikasi berjalan, `Seconds_Behind_Master=0`, serta lima baris pertama tersedia pada slave saat pemeriksaan itu diambil.

![](./assets/13-1-evidence1.png)

![](./assets/13-2-evicdeence2.png)

Query Geto ke alamat slave pada gambar pertama membuktikan baris baru di master telah tersalin ke Inumaki. Tangkapan layar terminal Inumaki di gambar kedua diambil sebelum baris `id=6` tampil, sehingga jumlah barisnya berbeda.

---

## 14. Web Worker, API Worker, dan Pembatasan Akses

Network 4 menempatkan Maki (`192.226.4.3`) dan Panda (`192.226.4.4`) sebagai web worker, serta Nanami (`192.226.4.5`), Todo (`192.226.4.6`), dan Kirara (`192.226.4.7`) sebagai API worker. Web worker ditujukan untuk virtual host `www.jujutsu.K30.com` yang menampilkan hostname masing-masing melalui Nginx dan PHP-FPM. API worker ditujukan untuk `api.jujutsu.K30.com` dan mencatat request ke tabel `db_shibuya_K30.request_logs` pada Yaga (`192.226.4.9`).

### Alur akses yang diuji

| Layanan | Worker | Jalur yang diizinkan | Akses langsung dari client |
|---|---|---|---|
| Web | Maki dan Panda | Proxy web yang ditentukan | Ditolak |
| API | Nanami, Todo, dan Kirara | Geto (`192.226.4.2`) | Ditolak |

Script [`itadori_geto_soal_14_test.sh`](scripts/soal_14/itadori_geto_soal_14_test.sh) mengirim `curl` ke kelima IP worker dengan header `Host` sesuai virtual host. Untuk membandingkan pembatasan sumber, perintah yang sama dijalankan dari client Itadori dan dari jalur yang diizinkan. Kode HTTP `403` menunjukkan permintaan ditolak oleh worker, sedangkan `200` menunjukkan layanan merespons.

### Hasil dan bukti

Tangkapan layar pertama memperlihatkan permintaan Itadori ke Maki, Panda, dan Nanami mendapat `403 Forbidden`. Dari Geto, Maki dan Panda menjawab `200 OK` dengan halaman frontend yang menyebut nama worker; Nanami menjawab `200 OK` dengan respons JSON API. Tangkapan layar kedua memperlihatkan baris log baru di Yaga dengan `client_ip=192.226.4.2`, sesuai alamat Geto.

![](./assets/14-1-evidence(curl_ok_in_geto_forbidden_in_itadori).png)

![](./assets/14-2-yaga-db-log.png)

**Batas bukti:** [`maki_panda_soal_14.sh`](scripts/soal_14/maki_panda_soal_14.sh) dan [`nanami_kirara_todo_soal_14.sh`](scripts/soal_14/nanami_kirara_todo_soal_14.sh) masih kosong, sehingga konfigurasi Nginx, PHP-FPM, virtual host, dan aturan pembatasan IP belum dapat diverifikasi dari script di repo. Gambar juga belum memperlihatkan hasil Todo dan Kirara atau permintaan client melalui reverse proxy web. Uji dari Geto pada gambar adalah `curl` langsung ke IP worker, sehingga belum membuktikan alur reverse proxy dari client. Untuk melengkapi verifikasi, simpan konfigurasi worker dan uji `curl` melalui domain proxy serta akses langsung ke kelima worker dari client.

---

## 15. Load Balancer API Internal pada Geto

Geto (`192.226.4.2`) menggunakan Nginx sebagai load balancer internal untuk API. Upstream `api_cluster` pada [`geto_soal_15.sh`](scripts/soal_15/geto_soal_15.sh) berisi Nanami (`192.226.4.5:80`) dengan `weight=3` dan Todo (`192.226.4.6:80`) dengan `weight=1`. Dengan Weighted Round Robin, dari setiap empat request yang diteruskan, sekitar tiga diarahkan ke Nanami dan satu ke Todo ketika kedua worker tersedia.

Virtual host `api.jujutsu.K30.com` mendengarkan pada port 80 dan meneruskan request ke `http://api_cluster`. Header `Host` disetel ke domain API, sedangkan `X-Real-IP` dan `X-Forwarded-For` membawa alamat client yang mengakses Geto. Script memvalidasi konfigurasi dengan `nginx -t`, menjalankan Nginx, lalu mencoba endpoint lokal `/uji-geto`.

### Pengujian distribusi

Dari Maki (`192.226.4.3`) di Network 4, [`maki_soal_15_test.sh`](scripts/soal_15/maki_soal_15_test.sh) mengirim 40 request ke `http://192.226.4.2/lb-1` sampai `/lb-40` dengan header `Host: api.jujutsu.K30.com`. Respons JSON dikelompokkan berdasarkan nilai `worker`:

| Worker | Bobot | Respons dari 40 request | Persentase |
|---|---:|---:|---:|
| Nanami | 3 | 30 | 75% |
| Todo | 1 | 10 | 25% |

Hasil tersebut menunjukkan rasio respons **30:10 = 3:1**, sesuai bobot upstream. [`yaga_soal_15_test.sh`](scripts/soal_15/yaga_soal_15_test.sh) memeriksa sepuluh log `/lb-*` terbaru pada database Yaga; tangkapan layar memperlihatkan path `/lb-31` sampai `/lb-40` tercatat dengan `client_ip=192.226.4.3` (Maki). Log ini membuktikan request API juga tersimpan di database, sementara rasio beban dibuktikan oleh hitungan respons worker.

![](./assets/15-1-Load_balancer_RR3:1.png)
