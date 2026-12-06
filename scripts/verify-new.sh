#!/usr/bin/env bash
# Start NEW stack on the external volume and count rows
set -euo pipefail
cd "$(dirname "$0")/../02-new/my-important-server"
docker compose up -d
until docker compose exec -T db mariadb -uroot -prootpass -e "select 1" >/dev/null 2>&1; do sleep 2; done
docker compose exec -T db mariadb -uroot -prootpass app -e "SELECT COUNT(*) AS rows_in_new FROM t;"
