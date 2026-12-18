<?php
// Config dibaca dari environment variable agar kode yang sama jalan di local & server.
// Lihat .env.example untuk daftar variabel.
if (!function_exists('oc_env')) {
	function oc_env(string $key, string $default = ''): string {
		$value = getenv($key);

		return ($value === false || $value === '') ? $default : $value;
	}
}

$base_url = rtrim(oc_env('OC_BASE_URL', 'http://localhost:8080'), '/') . '/';
$data_dir = rtrim(oc_env('OC_DATA_DIR', '/var/www/data'), '/') . '/';
$root_dir = dirname(__DIR__) . '/';

// HTTP
define('HTTP_SERVER', $base_url . 'admin/');
define('HTTP_CATALOG', $base_url);
// HTTPS
define('HTTPS_SERVER', $base_url . 'admin/');
define('HTTPS_CATALOG', $base_url);

// DIR
define('DIR_APPLICATION', $root_dir . 'admin/');
define('DIR_SYSTEM', $root_dir . 'system/');
define('DIR_IMAGE', $root_dir . 'image/');
define('DIR_STORAGE', rtrim(oc_env('OC_STORAGE_DIR', '/var/www/storage'), '/') . '/');
define('DIR_CATALOG', $root_dir . 'catalog/');
define('DIR_LANGUAGE', DIR_APPLICATION . 'language/');
define('DIR_TEMPLATE', DIR_APPLICATION . 'view/template/');
define('DIR_CONFIG', DIR_SYSTEM . 'config/');
define('DIR_CACHE', $data_dir . 'cache/');
define('DIR_DOWNLOAD', $data_dir . 'download/');
define('DIR_LOGS', $data_dir . 'logs/');
define('DIR_MODIFICATION', $data_dir . 'modification/');
define('DIR_SESSION', $data_dir . 'session/');
define('DIR_UPLOAD', $data_dir . 'upload/');

// DB
define('DB_DRIVER', 'mysqli');
define('DB_HOSTNAME', oc_env('DB_HOST', 'db'));
define('DB_USERNAME', oc_env('DB_USER', 'opencart'));
define('DB_PASSWORD', oc_env('DB_PASSWORD'));
define('DB_DATABASE', oc_env('DB_NAME', 'opencart'));
define('DB_PORT', oc_env('DB_PORT', '3306'));
define('DB_PREFIX', oc_env('DB_PREFIX', 'oc_'));

// OpenCart API
define('OPENCART_SERVER', 'https://www.opencart.com/');
