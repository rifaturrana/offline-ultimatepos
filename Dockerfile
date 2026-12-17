FROM php:8.1-fpm-alpine

RUN apk add --no-cache nginx bash git unzip libpng-dev libzip-dev icu-dev oniguruma-dev

RUN docker-php-ext-install -j"$(nproc)" \
    pdo_mysql \
    gd \
    bcmath \
    intl \
    zip \
    exif \
    pcntl

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-interaction --no-progress --no-scripts --optimize-autoloader

COPY . .

RUN composer dump-autoload --no-dev --optimize --classmap-authoritative \
    && php artisan package:discover --ansi \
    && mkdir -p /var/www/html/storage/framework/{cache,sessions,views} /var/www/html/storage/logs /run/nginx \
    && chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

COPY docker/nginx.conf /etc/nginx/http.d/default.conf
COPY docker/entrypoint.sh /usr/local/bin/ultimate-pos-entrypoint
RUN chmod +x /usr/local/bin/ultimate-pos-entrypoint

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/ultimate-pos-entrypoint"]
