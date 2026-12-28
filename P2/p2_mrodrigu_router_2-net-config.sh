#!/bin/bash

# Interface going to be connected to the other VTEP
# meaning, the other router
ip addr add 10.0.42.3/24 dev eth2
ip link set eth2 up

ip link add br0 type bridge

ip link add vxlan10 type vxlan id 10 local 10.0.42.3 group 239.1.1.1 dev eth2 dstport 4789

ip link set eth1 master br0
ip link set vxlan10 master br0
ip link set eth1 up
ip link set vxlan10 up
ip link set br0 up
