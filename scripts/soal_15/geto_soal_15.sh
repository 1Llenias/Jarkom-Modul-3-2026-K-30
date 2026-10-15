#!/bin/bash
NANAMI_IP=192.226.4.5     # isi dari ip -br a di nanami
TODO_IP=192.226.4.6       # isi dari ip -br a di todo
DOMAIN=api.jujutsu.K30.com

case "$NANAMI_IP$TODO_IP" in
  *.X*|*.Y*) echo "Isi dulu NANAMI_IP dan TODO_IP"; exit 1;;
esac

# resolv.conf sementara: nameserver 192.168.122.1
apt update && apt install -y nginx curl

cat > /etc/nginx/conf.d/api_lb.conf << EOF
upstream api_cluster {
    server $NANAMI_IP:80 weight=3;
    server $TODO_IP:80 weight=1;
}

server {
    listen 80 default_server;
    server_name $DOMAIN _;

    location / {
        proxy_pass http://api_cluster;
        proxy_set_header Host $DOMAIN;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$remote_addr;
    }
}
EOF

rm -f /etc/nginx/sites-enabled/default

nginx -t || exit 1
pkill nginx; sleep 1
nginx

echo "== Uji lokal di geto =="
curl -s http://127.0.0.1/uji-geto
echo