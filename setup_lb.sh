#!/bin/bash

echo "========== Installing Nginx =========="
apt-get update -y
apt-get install -y nginx

echo "========== Configuring Nginx upstream =========="
cat << 'EOF' > /etc/nginx/sites-available/vprofile
upstream vprofile_servers {
    server 192.168.56.21:8080 max_fails=3 fail_timeout=10s;
    server 192.168.56.22:8080 max_fails=3 fail_timeout=10s;
}

server {
    listen 80;
    server_name vprofile.nora.site;

    location / {
        proxy_pass http://vprofile_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -sf /etc/nginx/sites-available/vprofile /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
systemctl restart nginx

echo "========== Firewall config =========="
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "========== Nginx Setup Completed =========="
