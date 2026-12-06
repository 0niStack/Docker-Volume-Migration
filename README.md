# docker-volume-migrate

Move data from `my-important-server-v0.23_server-db` (auto-prefixed) to a stable volume `server-db`, then test on two VMs.

## Why plain `rsync -va $OLD/ $NEW/` misbehaved
- DB was running -> inconsistent InnoDB files. Stop it first.
- No `-S -H -A -X` -> sparse/xattr/ACL differences (different `du` sizes).
- Host `/var/lib/docker/volumes/...` access needs sudo and is fragile; use a throwaway container.

## Quick manual version
```bash
docker compose down
docker volume create server-db
docker run --rm -v my-important-server-v0.23_server-db:/from:ro -v server-db:/to alpine \
  sh -c 'apk add rsync >/dev/null && rsync -aHAXS /from/ /to/'
```
Then set `external: true` in compose. (Or avoid migration in future: `name: server-db` under the volume.)

## Test
VM1 (Docker + Compose):
```bash
make vm1-seed      # old stack, 1000 rows
make vm1-migrate   # stop, copy, checksum diff
make vm1-verify    # new stack on server-db -> rows_in_new = 1000
make vm1-send VM2=ubuntu@<vm2-ip>   # needs SSH key access, Docker on VM2
```
VM2 (copy `02-new/` and `Makefile`, `scripts/` here):
```bash
make vm2-verify    # rows_in_new = 1000
```
Delete the old volume only after verifying: `docker volume rm my-important-server-v0.23_server-db`
