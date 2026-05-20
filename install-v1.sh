#!/usr/bin/env bash
set -euo pipefail

echo "========================================="
echo " Zabbix Proxy Automated Installer"
echo "========================================="

echo "Enter Zabbix Server Host:"
read -r ZBX_SERVER_HOST </dev/tty

if [ -z "$ZBX_SERVER_HOST" ]; then
  echo "Zabbix Server Host cannot be empty."
  exit 1
fi

echo "Enter Zabbix Proxy Hostname:"
read -r ZBX_HOSTNAME </dev/tty

if [ -z "$ZBX_HOSTNAME" ]; then
  echo "Hostname cannot be empty."
  exit 1
fi

echo "Updating Linux packages..."
sudo apt update -y

echo "Installing required packages..."
sudo apt install -y ca-certificates curl net-tools openssh-server

echo "Enabling SSH service..."
sudo systemctl enable ssh
sudo systemctl start ssh

echo "Adding Docker GPG key..."
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo "Adding Docker repository..."
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

echo "Installing Docker..."
sudo apt update -y
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-compose

echo "Enabling and starting Docker..."
sudo systemctl enable docker
sudo systemctl start docker


echo "Creating Zabbix folder..."
mkdir -p zabbix
cd zabbix

echo "Creating docker-compose.yml..."
cat > docker-compose.yml <<EOF
networks:
  zabbix_net:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/16

volumes:
  zbx-proxy-data:

services:
  zabbix-proxy:
    image: zabbix/zabbix-proxy-sqlite3:ubuntu-7.4.3
    container_name: zabbix-proxy
    environment:
      - ZBX_SERVER_HOST=${ZBX_SERVER_HOST}
      - ZBX_HOSTNAME=${ZBX_HOSTNAME}
      - ZBX_PROXYMODE=0
    volumes:
      - zbx-proxy-data:/var/lib/zabbix
    networks:
      zabbix_net:
        ipv4_address: 172.20.0.11
    restart: always
EOF

echo "Starting Zabbix Proxy container..."
sudo docker compose up -d

echo "Verifying container status..."
sudo docker ps --filter "name=zabbix-proxy"

if sudo docker ps --filter "name=zabbix-proxy" --filter "status=running" | grep -q zabbix-proxy; then
  echo "Zabbix Proxy container is running successfully."
else
  echo "Zabbix Proxy container is not running. Check logs with:"
  echo "sudo docker logs zabbix-proxy"
  exit 1
fi