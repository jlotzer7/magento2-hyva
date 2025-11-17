# 📋 Production Deployment Checklist

Use this checklist when deploying to production on example.com

## Pre-Deployment

### Domain & DNS
- [ ] Domain example.com registered
- [ ] DNS A record points to server IP
- [ ] DNS propagated (check with `dig example.com`)
- [ ] Server ports 80 and 443 open in firewall

### Server Requirements
- [ ] Docker installed (version 20.10+)
- [ ] Docker Compose installed (version 2.0+)
- [ ] Minimum 4GB RAM available
- [ ] Minimum 20GB disk space available
- [ ] Server has stable internet connection

### Credentials
- [ ] Magento Marketplace account created
- [ ] Access keys generated and saved securely
- [ ] SSH keys set up for server access

## Installation

- [ ] Files uploaded to server (e.g., /opt/magento-hyva)
- [ ] composer-auth.json configured with real keys
- [ ] Docker containers started: `docker-compose up -d`
- [ ] Installation script executed: `./install.sh`
- [ ] Installation completed without errors
- [ ] Frontend accessible at https://example.com
- [ ] Admin panel accessible at https://example.com/shop_admin

## Post-Installation Configuration

### Security
- [ ] Changed admin password from default
- [ ] Admin URL customized (optional): `bin/magento setup:config:set --backend-frontname=custom_admin`
- [ ] SSL certificate installed (Let's Encrypt recommended)
- [ ] HTTPS enabled in Magento: `bin/magento config:set web/secure/use_in_frontend 1`
- [ ] HTTPS enabled for admin: `bin/magento config:set web/secure/use_in_adminhtml 1`
- [ ] Base URLs updated for HTTPS
- [ ] 2FA kept enabled (or configure properly)
- [ ] File permissions verified

### Performance
- [ ] Production mode enabled: `bin/magento deploy:mode:set production`
- [ ] Full page cache enabled
- [ ] Redis cache configured (already done in install)
- [ ] Static content deployed
- [ ] All indexers set to "Update on Schedule"
- [ ] Cron jobs running

### Magento Configuration
- [ ] Store information configured (Stores → Configuration → General)
- [ ] Email settings configured (SMTP or email service)
- [ ] Payment methods configured
- [ ] Shipping methods configured
- [ ] Tax settings configured
- [ ] Default language and locale set
- [ ] Currency settings configured

### Content
- [ ] Logo uploaded
- [ ] Homepage content created
- [ ] Categories created
- [ ] Products added (or sample data installed)
- [ ] CMS pages created (About, Contact, etc.)
- [ ] Footer content configured

### Testing
- [ ] Frontend loads correctly
- [ ] Product pages display properly
- [ ] Add to cart works
- [ ] Checkout process tested
- [ ] Admin panel accessible
- [ ] Search functionality works
- [ ] Mobile responsiveness verified
- [ ] Page load speed acceptable

## Monitoring & Maintenance

### Backups
- [ ] Database backup strategy implemented
- [ ] Media files backup strategy implemented
- [ ] Backup restoration tested

### Monitoring
- [ ] Log rotation configured
- [ ] Disk space monitoring set up
- [ ] Uptime monitoring configured
- [ ] Error log monitoring set up

### Documentation
- [ ] Admin credentials stored securely
- [ ] Database credentials documented
- [ ] Backup procedures documented
- [ ] Recovery procedures documented

## Optional Enhancements

- [ ] CDN configured for static assets
- [ ] Email marketing integration (Mailchimp, etc.)
- [ ] Google Analytics installed
- [ ] Google Tag Manager configured
- [ ] SEO extensions installed
- [ ] Additional Hyva modules installed
- [ ] Third-party integrations configured

## Useful Commands Reference

### Set Production Mode
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set production"
```

### Create Database Backup
```bash
docker-compose exec mysql mysqldump -u magento -pmagento magento > backup_$(date +%Y%m%d_%H%M%S).sql
```

### Restore Database Backup
```bash
docker-compose exec -T mysql mysql -u magento -pmagento magento < backup_YYYYMMDD_HHMMSS.sql
```

### Update Base URLs for HTTPS
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento config:set web/unsecure/base_url https://mage.jscriptz.com/"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento config:set web/secure/base_url https://mage.jscriptz.com/"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

### Change Admin URL
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:config:set --backend-frontname=secure_admin_panel"
```

## Support Resources

- Magento DevDocs: https://devdocs.magento.com/
- Hyva Documentation: https://docs.hyva.io/
- Magento Forums: https://community.magento.com/
- Stack Overflow: https://stackoverflow.com/questions/tagged/magento2

---

**Last Updated:** $(date)
**Deployed By:** _______________
**Server IP:** _______________
