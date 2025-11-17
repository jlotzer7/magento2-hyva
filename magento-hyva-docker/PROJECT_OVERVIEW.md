# 🎉 Magento 2 + Hyva Theme Docker Project

Complete, production-ready Docker environment for Magento 2.4 with Hyva Open Source theme.

## 📦 What You Have

A complete Docker-based Magento 2 setup with:

```
magento-hyva-docker/
├── 📄 README.md                    # Complete documentation
├── 📄 QUICKSTART.md                # Fast setup guide (start here!)
├── 📄 DEPLOYMENT_CHECKLIST.md      # Production deployment steps
├── 🐳 docker-compose.yml           # Docker services configuration
├── 🔧 install.sh                   # Automated installation script
├── 🔧 manage.sh                    # Interactive management tool
├── 📄 .gitignore                   # Git ignore rules
├── 🔑 composer-auth.json.example   # Magento credentials template
├── 📁 nginx/
│   └── conf/
│       └── default.conf            # Nginx web server config
└── 📁 php/
    ├── Dockerfile                  # PHP-FPM with Magento extensions
    └── php.ini                     # PHP configuration
```

## 🎯 Services Included

| Service         | Description | Port |
|-----------------|-------------|------|
| **Nginx**       | Web server | 80, 443 |
| **PHP-FPM 8.2** | PHP processor with all Magento extensions | 9000 |
| **MySQL 8.0**   | Database | 3306 |
| **OpenSearch**  | Search engine | 9200 |
| **Redis**       | Cache & sessions | 6379 |
| **MailHog**     | Email testing | 8025 (web), 1025 (SMTP) |

## 🚀 Three Ways to Get Started

### Option 1: Super Quick Start (5 minutes)
Perfect if you just want to see it running:

```bash
# 1. Add your Magento credentials
cp composer-auth.json.example composer-auth.json
nano composer-auth.json  # Add your keys

# 2. Start everything
docker-compose up -d
sleep 30  # Wait for services

# 3. Install
./install.sh

# Done! Access at http://mage.jscriptz.com
```

### Option 2: Guided Setup
For first-time users who want to understand each step:

1. **Read QUICKSTART.md** - Simple 5-step guide
2. **Follow the steps** - Each one is explained
3. **Use manage.sh** - Interactive tool for common tasks

### Option 3: Production Deployment
For deploying to a live server:

1. **Read README.md** - Full documentation
2. **Follow DEPLOYMENT_CHECKLIST.md** - Complete production checklist
3. **Configure security** - SSL, passwords, backups

## ⚡ Quick Commands Cheat Sheet

```bash
# Start containers
docker-compose up -d

# Install Magento + Hyva
./install.sh

# Interactive management menu
./manage.sh

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Stop everything
docker-compose down

# Complete cleanup (removes data!)
docker-compose down -v
```

## 🎨 About Hyva Theme

Hyva is a modern, high-performance Magento theme that:
- ⚡ 90% smaller JavaScript bundle
- 🚀 Significantly faster page loads
- 💪 Alpine.js instead of jQuery/RequireJS
- 🎨 Tailwind CSS for styling
- 📱 Mobile-first design

After installation, Hyva will be the active theme on your store.

## 🔐 Default Credentials

**Admin Panel:**
- URL: http://example.com/shop_admin
- Username: `admin`
- Password: `Admin123!`

**Database:**
- Host: `localhost` (from host) or `mysql` (from containers)
- Port: `3306`
- Database: `magento`
- Username: `magento`
- Password: `magento`

**⚠️ IMPORTANT:** Change these in production!

## 📚 Documentation Files

| File | Purpose | When to Use |
|------|---------|-------------|
| **QUICKSTART.md** | Fast setup | First time setup |
| **README.md** | Full documentation | Reference & troubleshooting |
| **DEPLOYMENT_CHECKLIST.md** | Production checklist | Going live |
| This file (PROJECT_OVERVIEW.md) | Project overview | Understanding structure |

## 🛠️ Common Tasks

### Flush Cache
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

### Disable 2FA (Demo Only)
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento module:disable Magento_TwoFactorAuth && bin/magento cache:flush"
```

### Install Sample Data
```bash
# Use manage.sh option 12, or:
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento sampledata:deploy && bin/magento setup:upgrade && bin/magento indexer:reindex"
```

### Enable Developer Mode
```bash
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set developer"
```

### Access PHP Container
```bash
docker-compose exec php-fpm bash
cd /var/www/html
```

## 🔍 Troubleshooting Quick Fixes

| Problem | Solution |
|---------|----------|
| Can't access admin | Disable 2FA (see above) |
| Static files 404 | Redeploy: `./manage.sh` → Option 3 |
| Elasticsearch fails | Reduce memory in docker-compose.yml |
| Composer memory error | Already configured for unlimited |
| Changes not showing | Flush cache and reindex |

## 📁 Where Things Are

After installation:

```
magento/                          # Created during install
├── app/
│   └── design/
│       └── frontend/
│           └── Hyva/
│               └── default/      # Hyva theme files
├── bin/
│   └── magento                   # CLI tool
├── pub/
│   ├── static/                   # Static assets
│   └── media/                    # Uploaded images
└── var/
    └── log/                      # Magento logs
```

## 🎓 Learning Resources

- **Magento DevDocs:** https://devdocs.magento.com/
- **Hyva Docs:** https://docs.hyva.io/
- **Hyva Slack:** https://hyva.io/slack
- **Magento Forums:** https://community.magento.com/

## 🚨 Before Going Live

Use the **DEPLOYMENT_CHECKLIST.md** to ensure:
- ✅ SSL certificate installed
- ✅ Strong passwords set
- ✅ Production mode enabled
- ✅ Backups configured
- ✅ Monitoring set up

## 💡 Pro Tips

1. **Use manage.sh** - It's the easiest way to run common tasks
2. **Enable developer mode** during development for easier debugging
3. **Switch to production mode** before going live for best performance
4. **Install sample data** to see how everything works
5. **Join Hyva Slack** - Great community for Hyva-specific questions

## 🆘 Need Help?

1. Check **README.md** for detailed troubleshooting
2. Review **QUICKSTART.md** for setup issues
3. Check Magento logs: `magento/var/log/`
4. Check container logs: `docker-compose logs -f`
5. Visit Magento Community forums
6. Join Hyva Slack community

## 📝 Next Steps

1. ✅ Complete installation (run `./install.sh`)
2. 🔐 Log into admin panel
3. 🎨 Explore the Hyva theme on frontend
4. 📦 Install sample data (optional)
5. 🛍️ Add your first product
6. 🎨 Customize theme colors and layout
7. 🚀 Deploy to production (use checklist)

---

**Ready to start?** Open **QUICKSTART.md** and begin your installation in just 5 steps!

**Questions?** Everything is documented in **README.md**

**Going live?** Follow **DEPLOYMENT_CHECKLIST.md**

Good luck with your Magento + Hyva store! 🎉
