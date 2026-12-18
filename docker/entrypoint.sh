#!/bin/sh
set -e

# Folder data runtime (cache, session, log, upload) — di prod ini volume.
for dir in cache download logs modification session upload; do
	mkdir -p "$OC_DATA_DIR/$dir"
done
mkdir -p /var/www/html/image/cache /var/www/html/image/catalog

chown -R www-data:www-data "$OC_DATA_DIR" /var/www/html/image/cache /var/www/html/image/catalog

exec docker-php-entrypoint "$@"
