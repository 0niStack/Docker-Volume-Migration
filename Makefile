# VM1 : make vm1-seed -> make vm1-migrate -> make vm1-verify -> make vm1-send VM2=user@ip
# VM2 : make vm2-verify
VM2 ?= ubuntu@VM2_IP
vm1-seed:    ; bash scripts/seed.sh
vm1-migrate: ; bash scripts/migrate.sh
vm1-verify:  ; bash scripts/verify-new.sh
vm1-send:    ; bash scripts/send-to-vm2.sh $(VM2)
vm2-verify:  ; bash scripts/verify-new.sh
clean:
	-cd 01-old/my-important-server-v0.23 && docker compose down -v
	-cd 02-new/my-important-server && docker compose down
	-docker volume rm server-db my-important-server-v0.23_server-db
