#!/bin/bash
apt install -y isc-dhcp-relay
pkill dhcrelay
dhcrelay -4 -d -id eth2 -id eth3 -iu eth4 192.226.4.10