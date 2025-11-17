# VERY HANDY, WHEN IN DOUBT RUN THIS TO FIX STUFF
# FIRST TIME - Move this to Magento root (magento) folder, make sure to run: chmod +x _reload.sh
# Then to run this, use the command: docker compose exec -T -w /var/www/html php-fpm bash -lc "./_reload.sh"
php bin/magento maintenance:enable
rm -rf generated/code/*
rm -rf generated/metadata/*
rm -rf var/cache/*
rm -rf var/page_cache/*

composer dump-autoload
php bin/magento setup:upgrade
php bin/magento setup:di:compile
php bin/magento indexer:reindex
php bin/magento setup:static-content:deploy -f
php bin/magento cache:flush
php bin/magento maintenance:disable