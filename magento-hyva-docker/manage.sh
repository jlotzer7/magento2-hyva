#!/bin/bash

# Utility script for common Magento tasks

show_menu() {
    echo "=========================================="
    echo "Magento + Hyva Management Script"
    echo "=========================================="
    echo ""
    echo "1. Flush cache"
    echo "2. Reindex all"
    echo "3. Deploy static content"
    echo "4. Enable developer mode"
    echo "5. Enable production mode"
    echo "6. Disable 2FA (Two-Factor Authentication)"
    echo "7. Create admin user"
    echo "8. View logs"
    echo "9. Enter PHP container"
    echo "10. Restart all containers"
    echo "11. View container status"
    echo "12. Install sample data"
    echo "0. Exit"
    echo ""
    read -p "Select an option: " choice
    echo ""
}

while true; do
    show_menu
    
    case $choice in
        1)
            echo "Flushing cache..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
            echo "✅ Cache flushed"
            ;;
        2)
            echo "Reindexing..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento indexer:reindex"
            echo "✅ Reindex complete"
            ;;
        3)
            echo "Deploying static content..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f"
            echo "✅ Static content deployed"
            ;;
        4)
            echo "Enabling developer mode..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set developer"
            echo "✅ Developer mode enabled"
            ;;
        5)
            echo "Enabling production mode..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento deploy:mode:set production"
            echo "✅ Production mode enabled"
            ;;
        6)
            echo "Disabling 2FA..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento module:disable Magento_TwoFactorAuth"
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento cache:flush"
            echo "✅ 2FA disabled"
            ;;
        7)
            echo "Creating admin user..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento admin:user:create"
            ;;
        8)
            echo "Showing logs (Ctrl+C to exit)..."
            docker-compose logs -f
            ;;
        9)
            echo "Entering PHP container..."
            docker-compose exec php-fpm bash
            ;;
        10)
            echo "Restarting all containers..."
            docker-compose restart
            echo "✅ Containers restarted"
            ;;
        11)
            echo "Container status:"
            docker-compose ps
            ;;
        12)
            echo "Installing sample data..."
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento sampledata:deploy"
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:upgrade"
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento setup:static-content:deploy -f"
            docker-compose exec php-fpm bash -c "cd /var/www/html && bin/magento indexer:reindex"
            echo "✅ Sample data installed"
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "❌ Invalid option. Please try again."
            ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
    clear
done
