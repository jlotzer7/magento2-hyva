# Magento 2 + Hyva Theme Docker Setup

Complete Docker environment for running Magento 2.4 with the Hyva Open Source theme

## 🎯 What's Included

- **Magento 2.4.8-r3** (Community Edition)
- **Hyva Open Source Theme**
- **Nginx** Magento tuned web server
- **PHP 8.2-FPM** with all Magento extensions
- **MySQL 8.0** database
- **OpenSearch 2.11.1** for catalog search
- **Redis** for cache and sessions
- **MailHog** for email testing

## 📋 Prerequisites

1. **Docker** and **Docker Compose** installed on your server
2. **Magento Marketplace credentials** (free account)
   - Sign up at: https://marketplace.magento.com
   - Go to: My Profile → Access Keys → Create New Access Key
3. **Domain configured**: example.com pointing to your server IP
4. **Minimum 4GB RAM** recommended

## 🚀 Step-by-Step Installation

### Step 1: Clone or Copy Files

Copy all files to your server in a directory (e.g., `/opt/magento-hyva`):

```bash
cd /opt
mkdir magento-hyva
cd magento-hyva
# Copy all files here
```

### Step 2: Configure Magento Marketplace Credentials

Copy the example auth file and add your credentials:

```bash
cp composer-auth.json.example composer-auth.json
nano composer-auth.json
```

Replace `YOUR_PUBLIC_KEY` and `YOUR_PRIVATE_KEY` with your Magento Marketplace keys:

```json
{
    "http-basic": {
        "repo.magento.com": {
            "username": "your_actual_public_key_here",
            "password": "your_actual_private_key_here"
        }
    }
}
```

### Step 3: Start Docker Containers

```bash
docker-compose up -d
```

This will:
- Pull all necessary Docker images
- Start all containers (nginx, php-fpm, mysql, opensearch, redis, mailhog)
- Create necessary volumes for persistent data

Wait about 30 seconds for all services to initialize.

### Step 4: Run Installation Script

Make the installation script executable and run it:

```bash
chmod +x install.sh
./install.sh
```

The installation will take **15-30 minutes** depending on your server speed. It will:
1. Install Magento 2.4.7
2. Configure database and search
3. Install Hyva theme
4. Set up Redis caching
5. Compile and deploy static content
6. Configure Hyva as the default theme

### Step 5: Access Your Store

Once installation is complete:

- **Storefront**: http://localhost
- **Admin Panel**: http://localhost/admin
  - Username: `admin`
  - Password: `Admin123!`
- **Email Testing**: http://localhost:8025 (MailHog web interface)

## 🔧 Useful Commands

### Container Management

```bash
# View container logs
docker-compose logs -f

# Stop all containers
docker-compose stop

# Start containers
docker-compose start

# Restart containers
docker-compose restart

# Remove all containers (data persists in volumes)
docker-compose down

# Remove containers AND data
docker-compose down -v
```

### Magento Commands

Run Magento CLI commands inside the PHP container:

```bash
# Enter the PHP container
docker-compose exec php-fpm bash

# Once inside, navigate to Magento root
cd /var/www/html

# Run Magento commands
bin/magento cache:flush
bin/magento indexer:reindex
bin/magento setup:upgrade
bin/magento setup:static-content:deploy -f
bin/magento module:status
```

### Common Magento Tasks

```bash
# Flush cache
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"

# Reindex
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento indexer:reindex"

# Enable developer mode
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set developer"

# Enable production mode
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set production"

# Create admin user
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento admin:user:create"

# Disable 2FA (for demo purposes)
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento module:disable Magento_TwoFactorAuth"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

## 🎨 Hyva Theme

The Hyva theme is now active on your store. Hyva is a modern, high-performance Magento theme that:

- Uses Alpine.js instead of jQuery
- Implements Tailwind CSS for styling
- Provides significantly better performance
- Reduces JavaScript bundle size by ~90%

To customize the Hyva theme:

```bash
# Theme files are located at:
magento/app/design/frontend/Hyva/default/

# After making changes, compile and deploy:
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:upgrade"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

## 📦 Installing Sample Data (Optional)

If you want to add Magento sample products and categories:

```bash
# Enable sample data
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento sampledata:deploy"

# Run setup upgrade
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:upgrade"

# Deploy static content
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f"

# Reindex
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento indexer:reindex"
```

## 🔒 SSL/HTTPS Setup (Production)

For a production environment, you'll want to enable HTTPS:

1. Install Certbot on your host server
2. Obtain SSL certificate:
   ```bash
   certbot certonly --standalone -d example.com
   ```

3. Update nginx configuration to use SSL certificates
4. Restart nginx container

## 🐛 Troubleshooting

### Elasticsearch won't start (low memory)

If Elasticsearch fails to start due to low memory:

```bash
# Check logs
docker-compose logs elasticsearch

# If you see memory errors, reduce ES memory in docker-compose.yml:
# Change: "ES_JAVA_OPTS=-Xms512m -Xmx512m"
# To: "ES_JAVA_OPTS=-Xms256m -Xmx256m"
```

### Can't access admin panel

```bash
# Disable 2FA module (for demo/dev environment)
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento module:disable Magento_TwoFactorAuth"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

### Static content not loading

```bash
# Redeploy static content
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f"
docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
```

### Composer memory errors

The PHP container is configured with unlimited composer memory, but if you still see errors:

```bash
# Increase PHP memory limit in php/php.ini
memory_limit = 4G
```

Then restart containers:
```bash
docker-compose restart php-fpm
```

## 📊 Database Access

To access MySQL directly:

```bash
# Using docker
docker-compose exec mysql mysql -u magento -pmagento magento

# Or from your host (if MySQL client is installed)
mysql -h 127.0.0.1 -P 3306 -u magento -pmagento magento
```

## 🗑️ Clean Reinstall

If you want to completely reinstall:

```bash
# Stop and remove containers and volumes
docker-compose down -v

# Remove Magento files
rm -rf magento/*
rm -rf magento/.??*

# Start fresh
docker-compose up -d
./install.sh
```

## 📝 File Structure

```
.
├── docker-compose.yml          # Main Docker Compose configuration
├── composer-auth.json          # Your Magento Marketplace credentials
├── install.sh                  # Automated installation script
├── nginx/
│   └── conf/
│       └── default.conf        # Nginx configuration for Magento
├── php/
│   ├── Dockerfile              # PHP-FPM with Magento extensions
│   └── php.ini                 # PHP configuration
└── magento/                    # Magento installation (created during install)
```

## 🎓 Next Steps

After installation, you can:

1. **Install sample data** for demo products
2. **Configure payment methods** in Admin → Stores → Configuration
3. **Set up shipping methods** in Admin → Stores → Configuration
4. **Add products** in Admin → Catalog → Products
5. **Customize Hyva theme** in app/design/frontend/Hyva/default/
6. **Install Hyva modules** from https://www.hyva.io/

## 🆘 Getting Help

- **Magento Documentation**: https://experienceleague.adobe.com/docs/commerce.html
- **Hyva Documentation**: https://docs.hyva.io/
- **Magento Community**: https://community.magento.com/
- **Hyva Slack**: Join at https://hyva.io/slack

## 📜 License

- Magento Open Source: Open Software License (OSL 3.0)
- Hyva Theme: Check https://www.hyva.io/ for licensing
