#!/usr/bin/env bash
# Run on VM1: old volume -> server-db (same host)
set -euo pipefail
OLD=my-important-server-v0.23_server-db
NEW=server-db
cd "$(dirname "$0")/../01-old/my-important-server-v0.23"

echo "[1] Stop old stack (consistent copy needs a stopped DB)"
docker compose down            # no -v !

echo "[2] Create new volume"
docker volume create "$NEW" >/dev/null

echo "[3] Copy (preserve perms, owners, sparse files, hardlinks, xattrs)"
docker run --rm -v "$OLD":/from:ro -v "$NEW":/to alpine:3.20 \
  sh -c 'apk add --no-cache rsync >/dev/null && rsync -aHAXS /from/ /to/'

echo "[4] Compare file lists + checksums"
sum() { docker run --rm -v "$1":/v:ro alpine:3.20 sh -c 'cd /v && find . -type f -exec sha256sum {} + | sort -k2'; }
diff <(sum "$OLD") <(sum "$NEW") && echo "IDENTICAL"
