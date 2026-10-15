#!/bin/bash

cat > /etc/bind/db.jujutsu.K30.com << 'EOF'
$TTL 604800
@   IN SOA ns1.jujutsu.K30.com. admin.jujutsu.K30.com. (
        2026101403 ; serial
        604800     ; refresh
        86400      ; retry
        2419200    ; expire
        604800 )   ; negative TTL
@       IN NS   	ns1.jujutsu.K30.com.
@       IN NS   	ns2.jujutsu.K30.com.
ns1     IN A    	192.226.1.2
ns2     IN A    	192.226.1.3
utahime IN A    	192.226.1.2
shoko   IN A    	192.226.1.3
gojo    IN A    	192.226.1.4
test 	IN A 		192.226.1.99
@	IN A		192.226.1.4
www	IN CNAME 	jujutsu.K30.com.
EOF

rndc reload

cat > /etc/bind/named.conf.local << 'EOF'
zone "jujutsu.K30.com" {
    type master;
    file "/etc/bind/db.jujutsu.K30.com";
    allow-transfer { 192.226.1.3; };
    also-notify   { 192.226.1.3; };
    notify yes;
};

zone "1.226.192.in-addr.arpa" {
    type master;
    file "/etc/bind/db.192.226.1";
    allow-transfer { 192.226.1.3; };
    also-notify   { 192.226.1.3; };
    notify yes;
};
EOF

cat > /etc/bind/db.192.226.1 << 'EOF'
$TTL 604800
@   IN SOA ns1.jujutsu.K01.com. admin.jujutsu.K01.com. (
        2026101401 ; serial
        604800
        86400
        2419200
        604800 )
@   IN NS   ns1.jujutsu.K01.com.
@   IN NS   ns2.jujutsu.K01.com.
2   IN PTR  ns1.jujutsu.K01.com.
3   IN PTR  ns2.jujutsu.K01.com.
4   IN PTR  jujutsu.K01.com.
EOF

cat > /etc/bind/named.conf.options << 'EOF'
options {
    directory "/var/cache/bind";
    listen-on { any; };
    allow-query { any; };
    recursion yes;
    allow-recursion { any; };
    forwarders { 192.168.122.1; };
    forward only;
    dnssec-validation no;
};
EOF

named-checkconf
named-checkzone jujutsu.K01.com /etc/bind/db.jujutsu.K01.com
named-checkzone 1.226.192.in-addr.arpa /etc/bind/db.192.226.1
rndc reload