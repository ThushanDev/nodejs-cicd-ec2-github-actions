#!/bin/bash

# Deployment script for Node.js app on EC2
# This script is executed on the EC2 instance

set -e  # Exit on any error

# Configuration
DOCKER_IMAGE="${DOCKER_IMAGE:-nodejs-cicd-app}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
APP_PORT="${APP_PORT:-3000}"
CONTAINER_NAME="nodejs-cicd-app"

echo "🚀 Starting deployment process..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Login to Docker Hub (if credentials are provided)
if [ ! -z "$DOCKER_USERNAME" ] && [ ! -z "$DOCKER_PASSWORD" ]; then
    echo "🔐 Logging in to Docker Hub..."
    echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
fi

# Pull the latest image
echo "📥 Pulling latest Docker image..."
docker pull "${DOCKER_IMAGE}:${IMAGE_TAG}"

# Stop and remove existing container if it exists
if [ "$(docker ps -aq -f name=${CONTAINER_NAME})" ]; then
    echo "🛑 Stopping existing container..."
    docker stop ${CONTAINER_NAME} || true
    docker rm ${CONTAINER_NAME} || true
fi

# Remove old images (optional cleanup)
echo "🧹 Cleaning up old Docker images..."
docker image prune -f || true

# Run the new container
echo "🏃 Starting new container..."
docker run -d \
  --name ${CONTAINER_NAME} \
  --restart unless-stopped \
  -p ${APP_PORT}:3000 \
  -e NODE_ENV=production \
  -e PORT=3000 \
  ${DOCKER_IMAGE}:${IMAGE_TAG}

# Wait for container to be healthy
echo "⏳ Waiting for container to start..."
sleep 5

# Check if container is running
if [ "$(docker ps -q -f name=${CONTAINER_NAME})" ]; then
    echo "✅ Container is running!"
    
    # Health check
    echo "🏥 Performing health check..."
    for i in {1..30}; do
        if curl -f http://localhost:${APP_PORT}/health > /dev/null 2>&1; then
            echo "✅ Health check passed!"
            echo "🎉 Deployment completed successfully!"
            exit 0
        fi
        echo "Waiting for health check... ($i/30)"
        sleep 2
    done
    
    echo "❌ Health check failed after 60 seconds"
    echo "📋 Container logs:"
    docker logs ${CONTAINER_NAME}
    exit 1
else
    echo "❌ Container failed to start"
    echo "📋 Docker logs:"
    docker logs ${CONTAINER_NAME} || true
    exit 1
fi
