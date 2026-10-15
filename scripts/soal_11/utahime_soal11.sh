#!/bin/bash
apt update && apt install -y bind9 bind9utils dnsutils
cat > /etc/bind/named.conf.options <<'EOF'
options {
    directory "/var/cache/bind";
    listen-on { any; };
    allow-query { any; };
    recursion no;
    dnssec-validation no;
};
EOF

cat > /etc/bind/named.conf.local << 'EOF'
zone "jujutsu.K30.com" {
    type master;
    file "/etc/bind/db.jujutsu.K30.com";
    allow-transfer { 192.226.1.3; };
    also-notify   { 192.226.1.3; };
    notify yes;
};
EOF

cat > /etc/bind/db.jujutsu.K30.com << 'EOF'
$TTL 604800
@   IN SOA ns1.jujutsu.K30.com. admin.jujutsu.K30.com. (
        2026101401 ; serial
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
EOF

named-checkconf
named-checkzone jujutsu.K30.com /etc/bind/db.jujutsu.K30.com
service named restart
echo "done"