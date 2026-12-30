#!/bin/bash
set -e

echo "Обновить образ '$1'"
ssh ubuntu@10.97.0.222 "docker pull ghcr.io/velensian/devops-app:'$1'"
ssh ubuntu@10.97.0.222 "docker rm -f devops-app || true"
ssh ubuntu@10.97.0.222 "docker run -d -p 10.97.0.222:8000:8000 --restart unless-stopped  --name devops-app ghcr.io/velensian/devops-app:'$1'"
sleep 5
curl -f "http://10.97.0.222:8000"

