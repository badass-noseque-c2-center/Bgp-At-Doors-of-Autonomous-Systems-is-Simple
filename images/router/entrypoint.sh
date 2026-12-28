#!/bin/bash

set -e

# Manual interface configuration, if localhost we are debugging
# so no network configuration is needed.
if [ "$ADDRESS" != "localhost" ]; then
    ifconfig eth0 $ADDRESS netmask $MASK up
    ip route add default via $GATEWAY dev eth0
fi

if [ -f /net-config.sh ]; then
    bash net-config.sh
fi    

/usr/lib/frr/frrinit.sh start > /var/log/frr/frr.log 2>&1 &

exec /usr/sbin/sshd -p $SSH_PORT -D
