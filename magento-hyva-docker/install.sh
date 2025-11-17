#!/bin/bash

set -e

echo "=========================================="
echo "Magento 2 + Hyva Theme Installation"
echo "=========================================="
echo ""

# Check if Magento is already installed
if [ -f "magento/app/etc/env.php" ]; then
    echo "??  Magento appears to be already installed."
    read -p "Do you want to reinstall? This will delete existing data. (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Installation cancelled."
        exit 0
    fi
    echo "Removing existing Magento installation..."
    rm -rf magento/*
    rm -rf magento/.??*
fi

echo "Step 1/7: Installing Magento 2..."
docker compose exec -u root -T php-fpm bash -lc 'chown -R www-data:www-data /var/www/html && chmod -R 775 /var/www/html'
docker-compose exec -T php-fpm composer create-project --repository-url=https://repo.magento.com/ magento/project-community-edition /var/www/html

echo ""
echo "Step 2/7: Setting file permissions..."
docker compose exec -T -w /var/www/html php-fpm bash -lc " find var generated vendor pub/static pub/media app/etc -type f -exec chmod g+w {} + 2>/dev/null || true"
docker compose exec -T -w /var/www/html php-fpm bash -lc " find var generated vendor pub/static pub/media app/etc -type d -exec chmod g+ws {} + 2>/dev/null || true"
docker compose exec -T -w /var/www/html php-fpm bash -lc " chmod u+x bin/magento"

echo ""
echo "Step 3/7: Waiting for MySQL to be ready..."
sleep 10

echo ""
echo "Step 4/7: Installing Magento application..."
docker compose exec -T -w /var/www/html php-fpm \
  bash -lc 'bin/magento setup:install \
    --base-url=MAGENTO_BASE_URL \
    --base-url-secure=MAGENTO_SECURE_URL \
    --db-host=mysql \
    --db-name=MAGENTO_DB_NAME \
    --db-user=MAGENTO_DB_USER \
    --db-password=MAGENTO_DB_PASS \
    --admin-firstname=MAGENTO_ADMIN_FIRSTNAME \
    --admin-lastname=MAGENTO_ADMIN_LASTNAME \
    --admin-email=MAGENTO_ADMIN_EMAIL \
    --admin-user=MAGENTO_ADMIN_USER \
    --admin-password=MAGENTO_ADMIN_PASS \
    --language=en_US \
    --currency=USD \
    --timezone=America/Chicago \
    --use-rewrites=1 \
    --use-secure=1 \
    --use-secure-admin=1 \
    --search-engine=opensearch \
    --opensearch-host=opensearch \
    --opensearch-port=9200 \
    --opensearch-index-prefix=magento2 \
    --opensearch-timeout=15 \
    --cache-backend=redis \
    --cache-backend-redis-server=redis \
    --cache-backend-redis-db=0 \
    --page-cache=redis \
    --page-cache-redis-server=redis \
    --page-cache-redis-db=1 \
    --session-save=redis \
    --session-save-redis-host=redis \
    --session-save-redis-db=2'
echo
echo "Step 5/7: Installing Hyva theme..."
docker compose exec -T php-fpm bash -lc '
  set -e
  cd /var/www/html

  # Hyvä OSS repositories (GitHub mirrors)
  composer config repositories.hyva-themes/magento2-default-theme git https://github.com/hyva-themes/magento2-default-theme.git
  composer config repositories.hyva-themes/magento2-theme-module git https://github.com/hyva-themes/magento2-theme-module.git
  composer config repositories.hyva-themes/magento2-base-layout-reset git https://github.com/hyva-themes/magento2-base-layout-reset.git
  composer config repositories.hyva-themes/magento2-compat-module-fallback git https://github.com/hyva-themes/magento2-compat-module-fallback.git
  composer config repositories.hyva-themes/magento2-theme-fallback git https://github.com/hyva-themes/magento2-theme-fallback.git
  composer config repositories.hyva-themes/magento2-default-theme-csp git https://github.com/hyva-themes/magento2-default-theme-csp.git
  composer config repositories.hyva-themes/magento2-email-module git https://github.com/hyva-themes/magento2-email-module.git
  composer config repositories.hyva-themes/magento2-luma-checkout git https://github.com/hyva-themes/magento2-luma-checkout.git
  composer config repositories.hyva-themes/magento2-order-cancellation-webapi git https://github.com/hyva-themes/magento2-order-cancellation-webapi.git
  composer config repositories.hyva-themes/magento2-mollie-theme-bundle git https://github.com/hyva-themes/magento2-mollie-theme-bundle.git

  composer clear-cache

  composer require hyva-themes/magento2-default-theme:"^1.4" --with-all-dependencies --prefer-source
'



echo ""
echo "Step 6/7: Configuring Hyva theme..."
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento setup:upgrade"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento setup:di:compile"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento setup:static-content:deploy -f"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento cache:flush"

echo ""
echo "Step 7/7: Setting Hyva as default theme..."
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento config:set design/theme/theme_id 4"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento indexer:reindex"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento cache:flush"
docker compose exec -T -w /var/www/html php-fpm bash -lc " bin/magento cron:install"

echo ""
echo "=========================================="
echo "? Installation Complete!"
echo "=========================================="
echo ""
echo "Store URL: MAGENTO_BASE_URL"
echo "Admin URL: MAGENTO_BASE_URL/MAGENTO_ADMIN_URI"
echo "Admin Username: MAGENTO_ADMIN_USER"
echo "Admin Password: MAGENTO_ADMIN_PASS"
echo "Email Testing: MAGENTO_BASE_URL:8025 (MailHog)"
echo ""
echo "Note: Traffic flow:"
echo "      Apache (443) -> Nginx (18081) -> Magento"
echo "      Access via: MAGENTO_SECURE_URL"
echo ""