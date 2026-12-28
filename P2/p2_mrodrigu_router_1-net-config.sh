#!/bin/bash

# Interface going to be connected to the other VTEP
# meaning, the other router
ip addr add 10.0.42.2/24 dev eth2
ip link set eth2 up

# Create a bridge to connect eth1 (host port) with the vxlan
# Bridge acts like a software switch, eth1 and vxlan10
# are, in practice, like L2 ports of the switch
ip link add br0 type bridge

# Static (unicast mode)
# ip link add vxlan10 type vxlan id 10 local 10.0.42.2 remote 10.0.42.3 dstport 4789

# Dynamic (multicast mode)
# In RFC2365 is specified that range 239.0.0.0 to 239.255.255.255 is reserved
# to "administratively scoped IPv4 multicast space"
ip link add vxlan10 type vxlan id 10 local 10.0.42.2 group 239.1.1.1 dev eth2 dstport 4789

# Set the ports for br0 (slaves) and turn the interfaces up
ip link set eth1 master br0
ip link set vxlan10 master br0
ip link set eth1 up
ip link set vxlan10 up
ip link set br0 up
