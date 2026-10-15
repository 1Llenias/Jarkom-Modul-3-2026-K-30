#!/bin/bash
mariadb -e "SHOW SLAVE STATUS\G" | grep -E "Master_Host|Slave_IO_Running|Slave_SQL_Running:|Seconds_Behind|Last_.*Error"
mariadb -e "SHOW VARIABLES LIKE 'server_id';"
mariadb -e "SHOW DATABASES;"
mariadb -e "SELECT * FROM db_shibuya_K30.request_logs;"
mariadb -e "SELECT user,host FROM mysql.user WHERE user IN ('repl','shibuya');"