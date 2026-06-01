#!/bin/bash

echo "=========== Installing RabbitMQ... ==========="
apt update -y
apt install -y rabbitmq-server
systemctl enable rabbitmq-server
systemctl start rabbitmq-server

echo "=========== RabbitMQ Plugin & User ==========="
rabbitmq-plugins enable rabbitmq_management
rabbitmqctl add_user test test || true
rabbitmqctl set_user_tags test administrator || true
rabbitmqctl set_permissions -p / test ".*" ".*" ".*" || true
systemctl restart rabbitmq-server

echo "============ Firewall config ============"
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow proto tcp from 192.168.56.21 to any port 5672
ufw allow proto tcp from 192.168.56.22 to any port 5672
ufw allow proto tcp from 192.168.56.1 to any port 15672
ufw --force enable

echo "========== RabbitMQ Setup Completed ========== "
