#!/bin/sh

apk update
apk add --no-cache mariadb mariadb-client

mkdir -p /run/mysqld /var/lib/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Matikan skip-networking bawaan Alpine
sed -i 's/^\s*skip-networking/#skip-networking/' /etc/my.cnf.d/*.cnf

cat > /etc/my.cnf.d/99-replication.cnf << 'EOF'
[mysqld]
bind-address  = 0.0.0.0
server-id     = 1
log_bin       = mysql-bin
binlog_format = MIXED
EOF

# Inisialisasi data dir (sekali saja)
if [ ! -d /var/lib/mysql/mysql ]; then
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

pkill mariadbd; pkill mysqld; sleep 2
mysqld_safe --user=mysql > /dev/null 2>&1 &

# Tunggu sampai siap
for i in $(seq 1 30); do
  mariadb-admin ping >/dev/null 2>&1 && break
  sleep 1
done

# User replikasi dan akses remote Network 4
mariadb << EOF
CREATE USER IF NOT EXISTS 'repl'@'192.226.4.%' IDENTIFIED BY 'replpass';
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'192.226.4.%';
FLUSH PRIVILEGES;
EOF

# Catat posisi binlog SEBELUM database dibuat
echo "=== CATAT FILE dan POSITION INI ==="
mariadb -e "SHOW MASTER STATUS;"

# Database, tabel, hak akses remote
mariadb << EOF
CREATE DATABASE IF NOT EXISTS db_shibuya_K30;
USE db_shibuya_K30;
CREATE TABLE IF NOT EXISTS request_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_ip VARCHAR(45),
    request_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE USER IF NOT EXISTS 'shibuya'@'192.226.4.%' IDENTIFIED BY 'shibuya123';
GRANT ALL PRIVILEGES ON db_shibuya_K30.* TO 'shibuya'@'192.226.4.%';
FLUSH PRIVILEGES;
EOF

mariadb -e "SHOW VARIABLES LIKE 'log_bin';"
mariadb -e "SHOW GRANTS FOR 'shibuya'@'192.226.4.%';"