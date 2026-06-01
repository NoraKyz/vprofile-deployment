#!/bin/bash

echo "=========== Installing MariaDB... ==========="
apt update -y
apt install -y mariadb-server
systemctl enable mariadb
systemctl start mariadb

echo "=========== Config MariaDB =========== "
sed -i 's/bind-address\s*=\s*127.0.0.1/bind-address = 0.0.0.0/g' /etc/mysql/mariadb.conf.d/50-server.cnf
systemctl restart mariadb

echo "=========== Setup Database =========== "
mysql -u root -e "CREATE DATABASE IF NOT EXISTS accounts;"
mysql -u root -e "CREATE USER IF NOT EXISTS 'vprofile'@'%' IDENTIFIED BY 'abc123';"
mysql -u root -e "GRANT ALL PRIVILEGES ON accounts.* TO 'vprofile'@'%';"
mysql -u root -e "FLUSH PRIVILEGES;"

echo "============ Firewall config ============"
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow proto tcp from 192.168.56.21 to any port 3306
ufw allow proto tcp from 192.168.56.22 to any port 3306
ufw --force enable

echo "=========== MariaDB Setup Completed =========== "
