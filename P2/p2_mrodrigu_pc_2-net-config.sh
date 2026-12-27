#!bin/bash

ip addr add 192.168.100.2/24 dev eth1
ip link set eth1 up
