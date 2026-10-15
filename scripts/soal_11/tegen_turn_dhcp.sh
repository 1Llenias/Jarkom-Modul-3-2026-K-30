#!/bin/bash
grep -n subnet /etc/dhcp/dhcpd.conf
pkill dhcpd
dhcpd -4 -d -cf /etc/dhcp/dhcpd.conf eth0
