#!/bin/sh
# Install database OpenCart lewat CLI. Aman dijalankan ulang: akan dilewati
# kalau tabel sudah ada.
set -eu

: "${OC_ADMIN_USER:=admin}"
: "${OC_ADMIN_PASSWORD:?OC_ADMIN_PASSWORD wajib diisi}"
: "${OC_ADMIN_EMAIL:?OC_ADMIN_EMAIL wajib diisi}"
: "${DB_PREFIX:=oc_}"
: "${DB_PORT:=3306}"

cd /var/www/html

installed=$(php -r '
	mysqli_report(MYSQLI_REPORT_OFF);
	for ($i = 0; $i < 30; $i++) {
		$db = @new mysqli(getenv("DB_HOST"), getenv("DB_USER"), getenv("DB_PASSWORD"), getenv("DB_NAME"), (int)getenv("DB_PORT") ?: 3306);
		if (!$db->connect_errno) break;
		fwrite(STDERR, "Menunggu database...\n");
		sleep(2);
	}
	if ($db->connect_errno) { fwrite(STDERR, $db->connect_error . "\n"); exit(1); }
	$res = $db->query("SHOW TABLES LIKE \"" . (getenv("DB_PREFIX") ?: "oc_") . "setting\"");
	echo $res->num_rows;
')

if [ "$installed" != "0" ]; then
	echo "OpenCart sudah ter-install, dilewati."
	exit 0
fi

# Pesan "chmod: cannot access ...system/storage" dari cli_install bisa diabaikan:
# storage sudah dipindah ke luar webroot (OC_STORAGE_DIR / OC_DATA_DIR).
# cli_install menimpa config.php; config kita berbasis env, jadi simpan lalu kembalikan.
tmp=$(mktemp -d)
cp config.php "$tmp/config.php"
cp admin/config.php "$tmp/admin-config.php"
restore() {
	cp "$tmp/config.php" config.php
	cp "$tmp/admin-config.php" admin/config.php
	rm -rf "$tmp"
}
trap restore EXIT

php install/cli_install.php install \
	--db_hostname "$DB_HOST" \
	--db_username "$DB_USER" \
	--db_password "$DB_PASSWORD" \
	--db_database "$DB_NAME" \
	--db_prefix "$DB_PREFIX" \
	--db_port "$DB_PORT" \
	--db_driver mysqli \
	--username "$OC_ADMIN_USER" \
	--password "$OC_ADMIN_PASSWORD" \
	--email "$OC_ADMIN_EMAIL" \
	--http_server "${OC_BASE_URL%/}/"
