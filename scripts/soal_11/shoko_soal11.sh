#!/bin/bash
apt update && apt install -y bind9 bind9utils dnsutils

cat > /etc/bind/named.conf.options << 'EOF'
options {
    directory "/var/cache/bind";
    listen-on { any; };
    allow-query { any; };
    recursion no;
    dnssec-validation no;
};
EOF

cat > /etc/bind/named.conf.local <<'EOF'
zone "jujutsu.K30.com" {
    type slave;
    file "/var/cache/bind/db.jujutsu.K30.com";
    masters { 192.226.1.2; };
};
EOF

named-checkconf
named-checkzone jujutsu.K30.com /etc/bind/db.jujutsu.K30.com
service named restart