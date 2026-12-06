#!/usr/bin/env bash
# Run on VM1: start OLD stack and insert test rows
set -euo pipefail
cd "$(dirname "$0")/../01-old/my-important-server-v0.23"
docker compose up -d
echo "Waiting for MariaDB..."
until docker compose exec -T db mariadb -uroot -prootpass -e "select 1" >/dev/null 2>&1; do sleep 2; done
docker compose exec -T db mariadb -uroot -prootpass app -e "
CREATE TABLE IF NOT EXISTS t(id INT AUTO_INCREMENT PRIMARY KEY, v VARCHAR(50));
INSERT INTO t(v) SELECT CONCAT('row-', seq) FROM seq_1_to_1000;
SELECT COUNT(*) AS rows_in_old FROM t;"
