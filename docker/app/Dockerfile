FROM php:8.4-fpm-alpine

# Build arguments for non-root user
ARG USER_ID=1000
ARG GROUP_ID=1000

# Install system dependencies and PHP extensions
RUN apk add --no-cache \
    bash \
    curl \
    git \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    libzip-dev \
    icu-dev \
    oniguruma-dev \
    mysql-client \
    linux-headers \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        bcmath \
        intl \
        mbstring \
        pdo_mysql \
        gd \
        zip \
        opcache

# Install redis and xdebug extensions (requires build tools)
RUN apk add --no-cache --virtual .build-deps \
        autoconf \
        gcc \
        g++ \
        make \
    && pecl install redis xdebug \
    && docker-php-ext-enable redis xdebug \
    && apk del .build-deps

# Copy custom PHP configuration
COPY php.ini /usr/local/etc/php/conf.d/custom.ini

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Create non-root user
RUN addgroup -g ${GROUP_ID} appuser \
    && adduser -D -u ${USER_ID} -G appuser appuser \
    && mkdir -p /var/www /tmp/composer \
    && chown -R appuser:appuser /var/www /tmp/composer

# Set working directory
WORKDIR /var/www

# Switch to non-root user
USER appuser

# Expose PHP-FPM port
EXPOSE 9000

CMD ["php-fpm"]
