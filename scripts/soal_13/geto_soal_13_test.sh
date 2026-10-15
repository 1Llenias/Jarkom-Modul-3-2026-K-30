#!/bin/bash
apt update
apt install -y mariadb-client || apt install -y default-mysql-client
mariadb -h 192.226.4.9 -u shibuya -pshibuya123 -e "SHOW DATABASES;"
mariadb -h 192.226.4.8 -u shibuya -pshibuya123 -e "SELECT * FROM db_shibuya_K30.request_logs;"