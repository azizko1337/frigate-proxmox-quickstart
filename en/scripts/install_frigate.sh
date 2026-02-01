#!/bin/bash

set -e

echo "=== System update ==="
apt update && apt upgrade -y

echo "=== Installing dependencies ==="
apt install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

echo "=== Adding Docker repo ==="
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | \
  gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) \
  signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
  > /etc/apt/sources.list.d/docker.list

apt update

echo "=== Installing Docker + Docker Compose ==="
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

echo "=== Creating Frigate directories ==="
mkdir -p /opt/frigate/config
mkdir -p /opt/frigate/media
mkdir -p /opt/frigate/db

echo "=== Creating default config.yml ==="
cat <<EOF >/opt/frigate/config/config.yml
mqtt:
  enabled: False
cameras: {}
EOF

echo "=== Creating docker-compose.yml ==="
cat <<EOF >/opt/frigate/docker-compose.yml
services:
  frigate:
    container_name: frigate
    image: ghcr.io/blakeblackshear/frigate:stable
    privileged: true
    restart: unless-stopped
    shm_size: "512mb"
    ports:
      - "5000:5000"
      - "8554:8554"     # RTSP
      - "8555:8555/tcp" # WebRTC
      - "8555:8555/udp"
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - /opt/frigate/config:/config:rw
      - /opt/frigate/media:/media/frigate:rw
      - /opt/frigate/db:/db:rw
    devices:
      - /dev/dri/renderD128:/dev/dri/renderD128
EOF

echo "=== Starting Frigate ==="
cd /opt/frigate
docker compose up -d

echo "=== Installation complete! ==="
echo "Frigate is running at: http://<LXC_IP>:5000"