#!/bin/bash
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y docker.io docker-compose-v2
systemctl enable --now docker

install -d -m 0755 /opt/cloudflow

cat > /opt/cloudflow/compose.yaml <<'COMPOSE'
services:
  web:
    image: ${dockerhub_username}/cloudflow:latest
    container_name: cloudflow-web
    ports:
      - "80:80"
    restart: unless-stopped

  watchtower:
    image: containrrr/watchtower:latest
    container_name: cloudflow-watchtower
    command: --api-version 1.44 --interval 30 --cleanup cloudflow-web
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    restart: unless-stopped
COMPOSE

docker compose -f /opt/cloudflow/compose.yaml pull
docker compose -f /opt/cloudflow/compose.yaml up -d
