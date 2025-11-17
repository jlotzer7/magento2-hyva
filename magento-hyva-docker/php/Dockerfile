FROM php:8.2-fpm

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libicu-dev \
    libxslt-dev \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libwebp-dev \
    libsodium-dev \
    unzip \
    vim \
    wget \
    cron \
    supervisor \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install PHP extensions required by Magento
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) \
    bcmath \
    gd \
    intl \
    mbstring \
    pdo_mysql \
    soap \
    xsl \
    zip \
    sockets \
    sodium \
    ftp \
    opcache

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www/html

# Configure PHP for Magento
RUN echo "memory_limit = 2G" > /usr/local/etc/php/conf.d/memory-limit.ini \
    && echo "max_execution_time = 1800" >> /usr/local/etc/php/conf.d/memory-limit.ini \
    && echo "zlib.output_compression = On" >> /usr/local/etc/php/conf.d/memory-limit.ini

# Set up permissions
RUN chown -R www-data:www-data /var/www

USER www-data

CMD ["php-fpm"]
