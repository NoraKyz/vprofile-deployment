#!/bin/bash

echo "========= Setup user vprofile ========="
useradd -m -s /bin/bash vprofile
echo "vprofile:abc123" | chpasswd

echo "========= Setup project directory ========="
mkdir -p /projects/vprofile /datas/vprofile
chown -R vprofile:vprofile /projects/vprofile /datas/vprofile
chmod -R 750 /projects/vprofile /datas/vprofile

echo "========= Installing Docker ========="
sudo apt update
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce mariadb-client
sudo systemctl start docker
sudo systemctl enable docker
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
docker --version
docker-compose --version

echo "========= Docker permission for vprofile user ========="
usermod -aG docker vprofile

echo "========= Firewall config ========="
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow proto tcp from 192.168.56.20 to any port 8080
ufw --force enable

echo "========= App Node setup Completed. Switch to vprofile user to run Docker Compose. ========="
