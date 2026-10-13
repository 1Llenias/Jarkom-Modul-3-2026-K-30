# Setup Tutorial

### Jalankan secara berurutan file script dengan penomoran paling kecil hingga paling besar:

Urutan eksekusi file:

1. `02-setup-dhcp.sh` pada node `tengen`
2. `03-setup-relay.sh` pada node `jichi`
3. `04-setup-pools.sh` pada node `tengen`
4. `05-setup-lease.sh` pada node `tengen`
5. `06-setup-fixed.sh` pada node `tengen`
6. `07-update-options.sh` pada node `tengen`
   
Setelah ini, jalankan dulu `check-client.sh` pada setiap node di subnet 2 dan subnet 3

7. `check-client.sh` pada node `itadori`, `fushiguro`, `zenin`, `okkotsu`, serta `ino`, `kusakabe`, `kugisaki`, `miwa`

untuk script 8-10 tidak perlu dijalankan tidak apa-apa karena itu hanya script untuk checking saja