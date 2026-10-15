#!/bin/bash
ip addr flush dev eth0
ip route flush dev eth0
ip link set eth0 up
udhcpc -i eth0 -f -v