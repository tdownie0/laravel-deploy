# Base image from Laradock, including PHP-FPM
FROM laradock/php-fpm:latest-8.4 AS base

WORKDIR /var/www/html

# --- 1. INSTALL ESSENTIAL TOOLS & EXTENSIONS ---
# We must install Composer and PostgreSQL drivers since the base image doesn't guarantee them in PATH.
# We also install git, which is often required by Composer when installing packages.
RUN apt-get update && apt-get install -y \
    git \
    libpq-dev \
    libzip-dev \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Install the PostgreSQL PHP extension (pdo_pgsql)
RUN docker-php-ext-install pdo_pgsql

COPY composer.json composer.lock ./


FROM base AS dev
# Install PHP dependencies using Composer
# The --no-dev flag ensures only production dependencies are installed
# Use a cache mount to speed up subsequent builds (requires Docker Buildx/v1.5+)
RUN --mount=type=cache,target=/root/.composer \
    composer install --optimize-autoloader --no-scripts

# --- 2. COPY CODE & INSTALL VENDOR DEPENDENCIES ---
# Copy the entire Laravel application code
COPY . .

RUN composer run-script post-autoload-dump

# --- 3. PERMISSIONS AND FINAL SETUP ---
# Set correct permissions for storage and bootstrap/cache (critical for Laravel)
RUN chown -R www-data:www-data /var/www/html/storage \
    && chown -R www-data:www-data /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage \
    && chmod -R 775 /var/www/html/bootstrap/cache

# PHP-FPM runs on port 9000 by default, which Nginx will connect to.
EXPOSE 9000

# Copy a small entrypoint that fixes permissions on bind-mounted source directories
# and then exec's the image CMD (php-fpm). This helps when the host-owned files
# would otherwise be non-writable by www-data.
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]


FROM base AS production
# Install PHP dependencies using Composer
# The --no-dev flag ensures only production dependencies are installed
# Use a cache mount to speed up subsequent builds (requires Docker Buildx/v1.5+)
RUN --mount=type=cache,target=/root/.composer \
    composer install --optimize-autoloader --no-dev --no-scripts

# --- 2. COPY CODE & INSTALL VENDOR DEPENDENCIES ---
# Copy the entire Laravel application code
COPY . .

RUN composer run-script post-autoload-dump

# --- 3. PERMISSIONS AND FINAL SETUP ---
# Set correct permissions for storage and bootstrap/cache (critical for Laravel)
RUN chown -R www-data:www-data /var/www/html/storage \
    && chown -R www-data:www-data /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage \
    && chmod -R 775 /var/www/html/bootstrap/cache

# PHP-FPM runs on port 9000 by default, which Nginx will connect to.
EXPOSE 9000

# Copy a small entrypoint that fixes permissions on bind-mounted source directories
# and then exec's the image CMD (php-fpm). This helps when the host-owned files
# would otherwise be non-writable by www-data.
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]