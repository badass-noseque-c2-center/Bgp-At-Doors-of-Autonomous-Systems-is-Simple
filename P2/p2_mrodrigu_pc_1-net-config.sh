#!bin/bash

ip addr add 192.168.100.1/24 dev eth1
ip link set eth1 up
