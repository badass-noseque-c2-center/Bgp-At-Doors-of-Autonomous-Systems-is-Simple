#!/bin/bash

# This subnet is the overlay, it is completely separated from the
# underlay subnets that are needed to manage the vxlan (10.0.42.x/24)
ip addr add 192.168.100.2/24 dev eth1
ip link set eth1 up
