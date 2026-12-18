# Perintah sehari-hari untuk development lokal
COMPOSE := docker compose
export UID := $(shell id -u)
export GID := $(shell id -g)

.NOTPARALLEL:
.PHONY: help setup up down restart logs install mail-dev shell db-shell clear-cache db-dump db-restore build-prod

help: ## Tampilkan daftar perintah
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## Pertama kali: buat .env, build, jalankan, install OpenCart
	@test -f .env || cp .env.example .env
	@mkdir -p var/data
	$(COMPOSE) up -d --build
	$(MAKE) install mail-dev

up: ## Jalankan semua container
	$(COMPOSE) up -d

down: ## Hentikan container (data DB tetap aman)
	$(COMPOSE) down

restart: ## Restart container web
	$(COMPOSE) restart web

logs: ## Lihat log web
	$(COMPOSE) logs -f web

install: ## Install database OpenCart (dilewati kalau sudah ada)
	$(COMPOSE) exec web oc-install

mail-dev: ## Arahkan email OpenCart ke Mailpit
	$(COMPOSE) exec -T db sh -c 'mariadb -u"$$MARIADB_USER" -p"$$MARIADB_PASSWORD" "$$MARIADB_DATABASE"' < docker/dev/mailpit.sql

shell: ## Masuk ke container web sebagai www-data
	$(COMPOSE) exec -u www-data web bash

db-shell: ## Masuk ke MariaDB console
	$(COMPOSE) exec db sh -c 'mariadb -u"$$MARIADB_USER" -p"$$MARIADB_PASSWORD" "$$MARIADB_DATABASE"'

clear-cache: ## Hapus cache OpenCart (twig, data, gambar resize)
	rm -rf var/data/cache/* src/image/cache/*

db-dump: ## Backup database ke backups/
	@mkdir -p backups
	$(COMPOSE) exec -T db sh -c 'mariadb-dump -u"$$MARIADB_USER" -p"$$MARIADB_PASSWORD" "$$MARIADB_DATABASE"' > backups/db-$$(date +%Y%m%d-%H%M%S).sql
	@ls -1t backups | head -1

db-restore: ## Restore database: make db-restore FILE=backups/xxx.sql
	@test -n "$(FILE)" || (echo "Pakai: make db-restore FILE=backups/xxx.sql" && exit 1)
	$(COMPOSE) exec -T db sh -c 'mariadb -u"$$MARIADB_USER" -p"$$MARIADB_PASSWORD" "$$MARIADB_DATABASE"' < $(FILE)

build-prod: ## Coba build image production secara lokal
	docker build -f docker/Dockerfile --target prod -t kopi-shop:local .
