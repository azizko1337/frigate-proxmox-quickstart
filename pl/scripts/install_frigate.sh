#!/bin/bash

set -e

echo "=== Aktualizacja systemu ==="
apt update && apt upgrade -y

echo "=== Instalacja zależności ==="
apt install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

echo "=== Dodawanie repo Docker ==="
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

echo "=== Instalacja Docker + Docker Compose ==="
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

echo "=== Tworzenie katalogów Frigate ==="
mkdir -p /opt/frigate/config
mkdir -p /opt/frigate/media
mkdir -p /opt/frigate/db

echo "=== Tworzenie domyślnego config.yml ==="
cat <<EOF >/opt/frigate/config/config.yml
mqtt:
  enabled: False
cameras: {}
EOF

echo "=== Tworzenie docker-compose.yml ==="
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

echo "=== Uruchamianie Frigate ==="
cd /opt/frigate
docker compose up -d

echo "=== Instalacja zakończona! ==="
echo "Frigate działa pod adresem: http://<IP_LXC>:5000"