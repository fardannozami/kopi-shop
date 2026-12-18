# Kopi Shop — OpenCart 3.0.5.1

Toko online kopi berbasis OpenCart 3.0.5.1 (PHP 8.3, MariaDB 11.4), berjalan di Docker.

## Struktur

```
src/              Kode OpenCart (webroot). Edit di sini — langsung kepakai di local.
storage/          Library composer OpenCart (twig, dll), di luar webroot.
docker/           Dockerfile, config PHP/Apache, entrypoint, script install.
compose.yaml      Stack development lokal.
compose.prod.yaml Stack server (pakai image dari GHCR).
var/data/         (local, di-ignore) cache, session, log OpenCart.
```

Config (`src/config.php`, `src/admin/config.php`) membaca **environment variable**,
jadi kode yang sama dipakai di local dan server — tidak ada config per-environment di git.

## Development lokal

Butuh: Docker + Docker Compose, `make`.

```bash
make setup     # pertama kali: buat .env, build, jalankan, install OpenCart
make help      # daftar semua perintah
```

| URL | Keterangan |
|---|---|
| http://localhost:8080 | Toko |
| http://localhost:8080/admin | Admin (login sesuai `OC_ADMIN_*` di `.env`) |
| http://localhost:8081 | Adminer (server `db`) |
| http://localhost:8025 | Mailpit — semua email dari OpenCart masuk sini |
| `localhost:3307` | MariaDB untuk DBeaver/TablePlus |

**Tips**

- Edit file di `src/` → refresh browser. Kalau perubahan **theme/twig** tidak muncul,
  jalankan `make clear-cache` atau Admin → Dashboard → ⚙️ → refresh cache.
- Pakai **OCMOD**? Setelah mengubah/menambah modifikasi: Admin → Extensions → Modifications → Refresh.
- Xdebug: set `XDEBUG_MODE=debug` di `.env`, lalu `docker compose up -d web`.
  Port 9003, path mapping `src/` → `/var/www/html`.
- File yang dibuat container dimiliki user kamu (UID disamakan saat build), jadi tidak ada masalah permission.

## Extension / plugin (mis. Midtrans)

Image production bersifat **read-only** — install extension lewat admin di server **tidak akan bertahan** setelah deploy.
Alurnya: pasang extension di **local** (salin file ke `src/` atau upload lewat Extension Installer),
tes, lalu **commit** ke git. Setting extension (API key, dsb.) tersimpan di database, isi di admin server.

Plugin resmi Midtrans untuk OpenCart 3: https://github.com/Midtrans/Midtrans-Opencart3

## Deploy (GitHub Actions → GHCR → server)

Workflow `.github/workflows/deploy.yml`:

1. Setiap push / PR: lint PHP + build image target `prod`.
2. Push ke `main`: image di-push ke `ghcr.io/<owner>/<repo>` dengan tag `latest` dan `sha-xxxxxxx`.
   Tag git `v1.2.3` → image `1.2.3`.
3. Kalau diaktifkan, deploy via SSH: `pull` + `up -d` di server memakai tag `sha-xxxxxxx`.

### Setup server (sekali)

```bash
# di server (Docker sudah terpasang)
mkdir -p /opt/kopi-shop && cd /opt/kopi-shop
# salin compose.prod.yaml dan .env.example dari repo, lalu:
cp .env.example .env    # isi OC_BASE_URL=https://domain, password DB yang kuat, IMAGE=ghcr.io/<owner>/<repo>
docker login ghcr.io    # pakai PAT dengan scope read:packages (kalau repo private)
docker compose -f compose.prod.yaml up -d
docker compose -f compose.prod.yaml exec web oc-install   # install DB, sekali saja
```

Pasang reverse proxy dengan HTTPS (Caddy/Nginx/Cloudflare Tunnel) ke `127.0.0.1:8090` (port 8080 di server sudah dipakai aplikasi lain).
Header `X-Forwarded-Proto: https` sudah dikenali.

### Aktifkan auto-deploy

Di GitHub → Settings → Secrets and variables → Actions:

| Jenis | Nama | Isi |
|---|---|---|
| Secret | `SSH_HOST` | IP / host server |
| Secret | `SSH_USER` | user deploy (anggota grup `docker`) |
| Secret | `SSH_KEY` | private key SSH |
| Secret | `SSH_PORT` | opsional, default 22 |
| Variable | `DEPLOY_PATH` | `/opt/kopi-shop` |
| Variable | `DEPLOY_ENABLED` | `true` |

Buat juga environment `production` (Settings → Environments) — bisa ditambah *required reviewer* untuk approval sebelum deploy.

### Data yang persisten di server

| Volume | Isi |
|---|---|
| `dbdata` | Database |
| `images` | Foto produk (`image/catalog`) |
| `data` | Cache, session, log, file download/upload |

Backup minimal: `dbdata` + `images`. Rollback: set `IMAGE_TAG=sha-<lama>` lalu `up -d`.

### Pemakaian disk di server

Perkiraan: base image PHP + MariaDB ±1.2 GB (sekali), tiap versi kode ±90 MB,
database & foto produk biasanya < 1 GB. Yang sudah dijaga otomatis:

- Workflow deploy menghapus image kopi-shop lama (> 7 hari) — image aplikasi lain tidak disentuh.
- Log container dibatasi ±30 MB per service (`x-logging` di `compose.prod.yaml`).

Cek berkala: `docker system df` dan `df -h /`.
Log error OpenCart (`data` volume) bisa dibersihkan di Admin → System → Maintenance → Error Logs.
