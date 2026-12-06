#!/usr/bin/env bash
# Run on VM1: stream volume server-db to VM2 (docker must be installed on VM2)
# Usage: ./send-to-vm2.sh user@vm2-ip
set -euo pipefail
TARGET=${1:?usage: $0 user@vm2}
cd "$(dirname "$0")/../02-new/my-important-server" && docker compose down
docker run --rm -v server-db:/from:ro alpine:3.20 tar -C /from -cpf - . \
 | ssh "$TARGET" 'docker volume create server-db >/dev/null && docker run --rm -i -v server-db:/to alpine:3.20 tar -C /to -xpf -'
echo "Transferred. On VM2 run: make vm2-verify"
