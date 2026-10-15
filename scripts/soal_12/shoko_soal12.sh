#!/bin/bash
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

cat > /etc/bind/named.conf.local << 'EOF'
zone "jujutsu.K30.com" {
    type slave;
    file "/var/cache/bind/db.jujutsu.K30.com";
    masters { 192.226.1.2; };
};

zone "1.226.192.in-addr.arpa" {
    type slave;
    file "/var/cache/bind/db.192.226.1";
    masters { 192.226.1.2; };
};
EOF

named-checkconf
rndc reload
ls -l /var/cache/bind/