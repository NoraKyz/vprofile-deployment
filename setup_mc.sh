#!/bin/bash

echo "=========== Installing Memcached... ========="  
apt update -y
apt install -y memcached libmemcached-tools
systemctl enable memcached
systemctl start memcached

echo "=========== Memcached config ==========="  
sed -i 's/-l 127.0.0.1/-l 0.0.0.0/g' /etc/memcached.conf
systemctl restart memcached

echo "=========== Firewall config ==========="  
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow proto tcp from 192.168.56.21 to any port 11211
ufw allow proto tcp from 192.168.56.22 to any port 11211
ufw --force enable

echo "=========== Memcached Setup Completed =========== "
