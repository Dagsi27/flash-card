FROM php:8.5-fpm-alpine

ARG UID=1000
ARG GID=1000

RUN apk add --no-cache \
    bash \
    git \
    icu-dev \
    libzip-dev \
    zip \
    shadow \
    linux-headers \
    $PHPIZE_DEPS

RUN docker-php-ext-install \
        intl \
        pdo_mysql \
        zip \
        bcmath

RUN pecl install xdebug \
    && docker-php-ext-enable xdebug

RUN apk del $PHPIZE_DEPS

RUN groupmod -o -g ${GID} www-data \
    && usermod -o -u ${UID} -g www-data www-data \
    && mkdir -p /home/www-data \
    && chown -R www-data:www-data /home/www-data

COPY .docker/local/php/xdebug.ini /usr/local/etc/php/conf.d/xdebug.ini

RUN echo "upload_max_filesize = 10M" > /usr/local/etc/php/conf.d/uploads.ini \
    && echo "post_max_size = 10M" >> /usr/local/etc/php/conf.d/uploads.ini \
    && echo "date.timezone = Europe/Warsaw" >> /usr/local/etc/php/conf.d/uploads.ini \
    && echo "memory_limit = 512M" >> /usr/local/etc/php/conf.d/uploads.ini

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

ENV COMPOSER_HOME=/home/www-data/.composer

WORKDIR /var/www/html

CMD ["php-fpm"]
