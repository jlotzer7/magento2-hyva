#!/bin/bash

# Pre-flight check script to verify system requirements

echo "=========================================="
echo "Magento + Hyva Docker Pre-flight Check"
echo "=========================================="
echo ""

ERRORS=0
WARNINGS=0

# Check Docker
echo "🔍 Checking Docker..."
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    echo "✅ Docker installed: $DOCKER_VERSION"
else
    echo "❌ Docker is not installed"
    echo "   Install from: https://docs.docker.com/engine/install/"
    ERRORS=$((ERRORS + 1))
fi

# Check Docker Compose
echo ""
echo "🔍 Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    echo "✅ Docker Compose installed: $COMPOSE_VERSION"
elif docker compose version &> /dev/null; then
    COMPOSE_VERSION=$(docker compose version | grep -oP '\d+\.\d+\.\d+' | head -1)
    echo "✅ Docker Compose (v2) installed: $COMPOSE_VERSION"
else
    echo "❌ Docker Compose is not installed"
    echo "   Install from: https://docs.docker.com/compose/install/"
    ERRORS=$((ERRORS + 1))
fi

# Check if Docker daemon is running
echo ""
echo "🔍 Checking Docker daemon..."
if docker ps &> /dev/null; then
    echo "✅ Docker daemon is running"
else
    echo "❌ Docker daemon is not running"
    echo "   Start with: sudo systemctl start docker"
    ERRORS=$((ERRORS + 1))
fi

# Check available memory
echo ""
echo "🔍 Checking system memory..."
TOTAL_MEM=$(free -m | awk 'NR==2{print $2}')
if [ "$TOTAL_MEM" -ge 4096 ]; then
    echo "✅ System memory: ${TOTAL_MEM}MB (>= 4GB)"
elif [ "$TOTAL_MEM" -ge 2048 ]; then
    echo "⚠️  System memory: ${TOTAL_MEM}MB (2-4GB - minimum, 4GB+ recommended)"
    WARNINGS=$((WARNINGS + 1))
else
    echo "❌ System memory: ${TOTAL_MEM}MB (< 2GB - insufficient)"
    echo "   Magento requires at least 2GB RAM, 4GB+ recommended"
    ERRORS=$((ERRORS + 1))
fi

# Check available disk space
echo ""
echo "🔍 Checking disk space..."
AVAILABLE_SPACE=$(df -BG . | awk 'NR==2{print $4}' | sed 's/G//')
if [ "$AVAILABLE_SPACE" -ge 20 ]; then
    echo "✅ Available disk space: ${AVAILABLE_SPACE}GB (>= 20GB)"
elif [ "$AVAILABLE_SPACE" -ge 10 ]; then
    echo "⚠️  Available disk space: ${AVAILABLE_SPACE}GB (10-20GB - limited)"
    WARNINGS=$((WARNINGS + 1))
else
    echo "❌ Available disk space: ${AVAILABLE_SPACE}GB (< 10GB - insufficient)"
    echo "   Magento requires at least 10GB, 20GB+ recommended"
    ERRORS=$((ERRORS + 1))
fi

# Check for required ports
echo ""
echo "🔍 Checking required ports..."
PORTS=(18081 33061 9201 63791 1026 8026)
for PORT in "${PORTS[@]}"; do
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 || netstat -tuln 2>/dev/null | grep -q ":$PORT "; then
        echo "⚠️  Port $PORT is already in use"
        WARNINGS=$((WARNINGS + 1))
    else
        echo "✅ Port $PORT is available"
    fi
done

# Check composer-auth.json
echo ""
echo "🔍 Checking Composer credentials..."
if [ -f "composer-auth.json" ]; then
    if grep -q "YOUR_PUBLIC_KEY" composer-auth.json; then
        echo "❌ composer-auth.json exists but not configured"
        echo "   Edit composer-auth.json with your Magento Marketplace keys"
        ERRORS=$((ERRORS + 1))
    else
        echo "✅ composer-auth.json is configured"
    fi
else
    echo "⚠️  composer-auth.json not found"
    echo "   Copy composer-auth.json.example to composer-auth.json"
    echo "   Then add your Magento Marketplace keys"
    WARNINGS=$((WARNINGS + 1))
fi

# Check if domain resolves
echo ""
echo "🔍 Checking domain resolution..."
if host mage.jscriptz.com >/dev/null 2>&1; then
    SERVER_IP=$(host mage.jscriptz.com | grep "has address" | awk '{print $4}' | head -1)
    echo "✅ hyva.jscriptz.com resolves to: $SERVER_IP"
    
    # Get local IP
    LOCAL_IP=$(hostname -I | awk '{print $1}')
    if [ "$SERVER_IP" != "$LOCAL_IP" ]; then
        echo "⚠️  Domain IP ($SERVER_IP) doesn't match this server ($LOCAL_IP)"
        echo "   Update your DNS or add to /etc/hosts for local testing:"
        echo "   echo '127.0.0.1 hyva.jscriptz.com' | sudo tee -a /etc/hosts"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo "⚠️  hyva.jscriptz.com does not resolve"
    echo "   For local testing, add to /etc/hosts:"
    echo "   echo '127.0.0.1 hyva.jscriptz.com' | sudo tee -a /etc/hosts"
    WARNINGS=$((WARNINGS + 1))
fi

# Summary
echo ""
echo "=========================================="
echo "Pre-flight Check Summary"
echo "=========================================="
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo "✅ All checks passed! You're ready to install."
    echo ""
    echo "Next steps:"
    echo "1. Configure composer-auth.json if not done"
    echo "2. Run: docker-compose up -d"
    echo "3. Run: ./install.sh"
    echo ""
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo "⚠️  $WARNINGS warning(s) found - you can proceed but review warnings above"
    echo ""
    echo "Next steps:"
    echo "1. Review and fix warnings if needed"
    echo "2. Run: docker-compose up -d"
    echo "3. Run: ./install.sh"
    echo ""
    exit 0
else
    echo "❌ $ERRORS error(s) found - fix these before proceeding"
    [ $WARNINGS -gt 0 ] && echo "⚠️  $WARNINGS warning(s) also found"
    echo ""
    echo "Fix the errors above and run this check again."
    echo ""
    exit 1
fi
