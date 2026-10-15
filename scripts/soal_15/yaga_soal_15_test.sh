#!/bin/bash
mariadb -e "SELECT client_ip, request_path FROM db_shibuya_K30.request_logs WHERE request_path LIKE '/lb-%' ORDER BY id DESC LIMIT 10;"
