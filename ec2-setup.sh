#!/bin/bash

# EC2 Instance Setup Script
# Run this script once on your EC2 instance to install Docker and configure the environment

set -e

echo "🔧 Setting up EC2 instance for Node.js deployment..."

# Update system packages
echo "📦 Updating system packages..."
sudo yum update -y || sudo apt-get update -y

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "🐳 Installing Docker..."
    
    # For Amazon Linux 2 / CentOS
    if [ -f /etc/redhat-release ]; then
        sudo yum install -y docker
        sudo systemctl start docker
        sudo systemctl enable docker
        sudo usermod -aG docker $USER
    # For Ubuntu/Debian
    elif [ -f /etc/debian_version ]; then
        sudo apt-get install -y docker.io
        sudo systemctl start docker
        sudo systemctl enable docker
        sudo usermod -aG docker $USER
    fi
else
    echo "✅ Docker is already installed"
fi

# Install Docker Compose (optional, for more complex deployments)
if ! command -v docker-compose &> /dev/null; then
    echo "📦 Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# Install curl if not present
if ! command -v curl &> /dev/null; then
    echo "📦 Installing curl..."
    sudo yum install -y curl || sudo apt-get install -y curl
fi

# Create deployment directory
echo "📁 Creating deployment directory..."
mkdir -p ~/deployment
chmod +x ~/deployment

# Configure firewall (if needed)
echo "🔥 Configuring firewall..."
# Open port 3000 (adjust based on your needs)
sudo firewall-cmd --permanent --add-port=3000/tcp 2>/dev/null || \
sudo ufw allow 3000/tcp 2>/dev/null || \
echo "⚠️  Please manually configure firewall to allow port 3000"

# Reload firewall
sudo firewall-cmd --reload 2>/dev/null || sudo ufw reload 2>/dev/null || true

echo "✅ EC2 setup completed!"
echo ""
echo "📝 Next steps:"
echo "1. Logout and login again for Docker group changes to take effect"
echo "2. Verify Docker installation: docker --version"
echo "3. Test Docker: docker run hello-world"
echo "4. Make sure your EC2 security group allows inbound traffic on port 3000"
echo "5. Add the deployment script to ~/deployment/"
