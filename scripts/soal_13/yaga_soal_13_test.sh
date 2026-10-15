#!/bin/sh
echo "== Binary log aktif =="
mariadb -e "SHOW VARIABLES LIKE 'log_bin'; SHOW VARIABLES LIKE 'server_id';"
mariadb -e "SHOW MASTER STATUS;"

echo "== Insert data baru =="
mariadb -e "INSERT INTO db_shibuya_K30.request_logs (client_ip, request_path) VALUES ('192.226.2.20','/test-$(date +%H%M%S)');"
mariadb -e "SELECT * FROM db_shibuya_K30.request_logs;"

mariadb -e "SHOW GRANTS FOR 'shibuya'@'192.226.4.%';"
mariadb -e "SHOW GRANTS FOR 'repl'@'192.226.4.%';"