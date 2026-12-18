ARG PHP_VERSION=8.3

# ---------------------------------------------------------------------------
# base: PHP + Apache + extension yang dibutuhkan OpenCart
# ---------------------------------------------------------------------------
FROM php:${PHP_VERSION}-apache AS base

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      libpng-dev libjpeg62-turbo-dev libfreetype6-dev libwebp-dev libzip-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
 && docker-php-ext-install -j"$(nproc)" gd zip mysqli opcache \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite headers

COPY docker/php/opencart.ini   $PHP_INI_DIR/conf.d/zz-opencart.ini
COPY docker/apache/opencart.conf /etc/apache2/conf-enabled/opencart.conf
COPY docker/entrypoint.sh /usr/local/bin/oc-entrypoint
COPY docker/oc-install.sh /usr/local/bin/oc-install
RUN chmod 755 /usr/local/bin/oc-entrypoint /usr/local/bin/oc-install

ENV OC_STORAGE_DIR=/var/www/storage \
    OC_DATA_DIR=/var/www/data

WORKDIR /var/www/html
ENTRYPOINT ["oc-entrypoint"]
CMD ["apache2-foreground"]

# ---------------------------------------------------------------------------
# prod: kode di-bake ke image (read-only untuk www-data)
# ---------------------------------------------------------------------------
FROM base AS prod

RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY docker/php/prod.ini $PHP_INI_DIR/conf.d/zz-prod.ini

COPY storage/ /var/www/storage/
COPY src/     /var/www/html/

# Hanya folder gambar yang boleh ditulis web server; sisanya milik root.
RUN chown root:root /var/www/html && chmod 755 /var/www/html \
 && chown -R www-data:www-data /var/www/html/image

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

# ---------------------------------------------------------------------------
# dev: kode di-bind mount dari host, Xdebug tersedia, UID sama dengan host
# ---------------------------------------------------------------------------
FROM base AS dev

ARG UID=1000
ARG GID=1000

RUN pecl install xdebug && docker-php-ext-enable xdebug \
 && groupmod -o -g "${GID}" www-data \
 && usermod -o -u "${UID}" www-data \
 && cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"

COPY docker/php/dev.ini $PHP_INI_DIR/conf.d/zz-dev.ini
