#!/bin/bash

mkdir -p /run/mysqld /var/lib/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql

sed -i 's/^\s*skip-networking/#skip-networking/' /etc/my.cnf.d/*.cnf

cat > /etc/my.cnf.d/99-replication.cnf << 'EOF'
[mysqld]
bind-address = 0.0.0.0
server-id    = 2
relay_log    = relay-bin
read_only    = 1
EOF

if [ ! -d /var/lib/mysql/mysql ]; then
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

pkill mariadbd; pkill mysqld; sleep 2
mysqld_safe --user=mysql > /dev/null 2>&1 &

for i in $(seq 1 30); do
  mariadb-admin ping >/dev/null 2>&1 && break
  sleep 1
done

mariadb << EOF
STOP SLAVE;
CHANGE MASTER TO
    MASTER_HOST='192.226.4.9',
    MASTER_USER='repl',
    MASTER_PASSWORD='replpass',
    MASTER_USE_GTID=slave_pos;
START SLAVE;
EOF

sleep 3
mariadb -e "SHOW SLAVE STATUS\G" | grep -E "Master_Host|Slave_IO_Running|Slave_SQL_Running:|Seconds_Behind|Last_.*Error"
mariadb -e "SELECT * FROM db_shibuya_K30.request_logs;"