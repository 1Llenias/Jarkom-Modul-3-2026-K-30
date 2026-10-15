#!/bin/bash
echo "=================testing================"

cat > /etc/bind/db.jujutsu.K30.com << 'EOF'
$TTL 604800
@   IN SOA ns1.jujutsu.K30.com. admin.jujutsu.K30.com. (
        2026101402 ; serial
        604800     ; refresh
        86400      ; retry
        2419200    ; expire
        604800 )   ; negative TTL
@       IN NS   ns1.jujutsu.K30.com.
@       IN NS   ns2.jujutsu.K30.com.
ns1     IN A    192.226.1.2
ns2     IN A    192.226.1.3
utahime IN A    192.226.1.2
shoko   IN A    192.226.1.3
gojo    IN A    192.226.1.4
test IN A 192.226.1.99
EOF

rndc reload