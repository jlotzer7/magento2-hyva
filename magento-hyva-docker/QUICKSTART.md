# ?? Quick Start Guide

## Prerequisites Checklist
- [ ] Docker and Docker Compose installed
- [ ] Domain example.com pointing to your server
- [ ] Magento Marketplace account created at https://marketplace.magento.com
- [ ] Access keys generated (My Profile ? Access Keys ? Create New)

## Installation in 5 Steps

### 1. Configure Credentials
```bash
cp composer-auth.json.example composer-auth.json
nano composer-auth.json
# Add your Magento public and private keys
```

### 2. Start Docker Containers
```bash
docker-compose up -d
# Wait 30 seconds for services to initialize
```

### 3. Run Installation
```bash
chmod +x install.sh
./install.sh
# Wait 15-30 minutes for complete installation
```

### 4. Access Your Store
- ?? Frontend: http://example.com
- ?? Admin: http://example.com/shop_admin
  - Username: `admin`
  - Password: `Admin123!`

### 5. (Optional) Disable 2FA for Demo
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento module:disable Magento_TwoFactorAuth && bin/magento cache:flush"
```

## Common Commands

### Use Management Script (Easiest)
```bash
chmod +x manage.sh
./manage.sh
```

### Or Run Commands Directly

**Flush cache:**
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

**Reindex:**
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento indexer:reindex"
```

**View logs:**
```bash
docker-compose logs -f
```

**Enter PHP container:**
```bash
docker-compose exec php-fpm bash
```

**Restart containers:**
```bash
docker-compose restart
```

## Troubleshooting

**Problem:** Can't access admin
**Solution:** Disable 2FA (see step 5 above)

**Problem:** Static files not loading
**Solution:**
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f && bin/magento cache:flush"
```

**Problem:** Elasticsearch memory error
**Solution:** Edit docker-compose.yml, reduce ES memory to 256m

## Next Steps
1. Install sample data: Run option 12 in manage.sh
2. Explore Hyva theme at: magento/app/design/frontend/Hyva/default/
3. Read full documentation in README.md

## URLs
- Frontend: http://example.com
- Admin: http://example.com/admin
- Email testing: http://localhost:8025

## Default Credentials
- Admin user: `admin`
- Admin password: `Admin123!`
- DB user: `magento`
- DB password: `magento`
- DB name: `magento`

---
?? For detailed documentation, see README.md
