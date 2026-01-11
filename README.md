# Node.js CI/CD Pipeline with GitHub Actions and AWS EC2

A complete CI/CD pipeline setup for deploying a Node.js application to AWS EC2 using GitHub Actions, Docker, and automated deployment scripts.

Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Local Setup](#local-setup)
- [AWS EC2 Setup](#aws-ec2-setup)
- [GitHub Configuration](#github-configuration)
- [Docker Configuration](#docker-configuration)
- [CI/CD Pipeline](#cicd-pipeline)
- [Deployment Process](#deployment-process)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)

 Overview

This project demonstrates a production-ready CI/CD pipeline that:

1. **Builds** the Node.js application
2. **Tests** the codebase with Jest
3. **Dockerizes** the application
4. **Pushes** Docker images to Docker Hub
5. **Deploys** automatically to AWS EC2 instance
6. **Verifies** deployment with health checks

 Architecture

```
┌─────────────┐
│   GitHub    │
│  Repository │
└──────┬──────┘
       │
       │ (Push to main/master)
       │
       ▼
┌─────────────────────────┐
│   GitHub Actions        │
│  ┌───────────────────┐  │
│  │ Build & Test      │  │
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ Docker Build      │  │
│  │ & Push to Hub     │  │
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ Deploy to EC2     │  │
│  └───────────────────┘  │
└─────────────────────────┘
       │
       │ SSH + Docker Pull
       │
       ▼
┌─────────────────────────┐
│   AWS EC2 Instance      │
│  ┌───────────────────┐  │
│  │ Docker Container  │  │
│  │ (Node.js App)     │  │
│  └───────────────────┘  │
└─────────────────────────┘
```

 Features

- ✅ Automated testing with Jest
- ✅ Docker containerization
- ✅ Multi-stage CI/CD pipeline
- ✅ Automated deployment to EC2
- ✅ Health checks and monitoring
- ✅ Zero-downtime deployment strategy
- ✅ Security best practices (non-root user in Docker)
- ✅ Environment variable management
- ✅ Coverage reporting

 Prerequisites

### Local Development
- Node.js >= 18.0.0
- npm >= 9.0.0
- Docker Desktop (optional, for local testing)
- Git

### AWS Requirements
- AWS Account
- EC2 Instance (t2.micro or higher recommended)
- EC2 Security Group configured
- SSH access to EC2 instance

### GitHub Requirements
- GitHub repository
- GitHub Actions enabled
- Docker Hub account (for container registry)

 Local Setup

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd nodejs-cicd-app
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure Environment Variables

```bash
cp .env.example .env
# Edit .env with your configuration
```

### 4. Run the Application Locally

```bash
# Development mode
npm run dev

# Production mode
npm start
```

The application will be available at `http://localhost:3000`

### 5. Run Tests

```bash
# Run tests once
npm test

# Run tests in watch mode
npm run test:watch
```

### 6. Build Docker Image Locally (Optional)

```bash
# Build the image
docker build -t nodejs-cicd-app .

# Run the container
docker run -p 3000:3000 nodejs-cicd-app

# Test the container
curl http://localhost:3000/health
```

## ☁️ AWS EC2 Setup

### 1. Launch an EC2 Instance

1. Go to AWS Console → EC2 → Launch Instance
2. Choose an Amazon Linux 2 or Ubuntu AMI
3. Select instance type (t2.micro is sufficient for testing)
4. Configure security group:
   - **Inbound Rule 1**: SSH (port 22) from your IP
   - **Inbound Rule 2**: Custom TCP (port 3000) from anywhere (0.0.0.0/0) or your IP
5. Create or select a key pair (download the `.pem` file)
6. Launch the instance

### 2. Configure EC2 Instance

SSH into your EC2 instance:

```bash
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
# For Ubuntu, use: ssh -i your-key.pem ubuntu@<EC2_PUBLIC_IP>
```

Run the setup script:

```bash
# Copy ec2-setup.sh to your EC2 instance
scp -i your-key.pem ec2-setup.sh ec2-user@<EC2_PUBLIC_IP>:~/

# SSH into EC2 and run the setup
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
chmod +x ec2-setup.sh
./ec2-setup.sh

# Logout and login again for Docker group changes
exit
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>

# Verify Docker installation
docker --version
docker run hello-world
```

### 3. Configure Security Group

Ensure your EC2 Security Group allows:
- **Port 22 (SSH)**: From your IP address
- **Port 3000 (HTTP)**: From anywhere (0.0.0.0/0) or specific IPs

### 4. Get EC2 Connection Details

Note the following information (you'll need it for GitHub Secrets):
- EC2 Public IP or Elastic IP
- EC2 Username (ec2-user for Amazon Linux, ubuntu for Ubuntu)
- SSH Key content (the private key `.pem` file content)

 GitHub Configuration

### 1. GitHub Secrets Setup

Go to your GitHub repository → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**

Add the following secrets:

#### Docker Hub Secrets
- `DOCKER_USERNAME`: Your Docker Hub username
- `DOCKER_PASSWORD`: Your Docker Hub password or access token

#### AWS Secrets
- `AWS_ACCESS_KEY_ID`: Your AWS Access Key ID
- `AWS_SECRET_ACCESS_KEY`: Your AWS Secret Access Key
- `AWS_REGION`: Your AWS region (e.g., `us-east-1`)

#### EC2 Secrets
- `EC2_HOST`: EC2 instance public IP or DNS (e.g., `ec2-xx-xxx-xxx-xxx.compute-1.amazonaws.com`)
- `EC2_USER`: EC2 username (`ec2-user` for Amazon Linux, `ubuntu` for Ubuntu)
- `EC2_SSH_KEY`: Content of your EC2 private key file (the entire `.pem` file content)
- `EC2_SSH_PORT`: SSH port (default: `22`)
- `APP_PORT`: Application port (default: `3000`)

#### Optional Secrets
- `CODECOV_TOKEN`: Codecov token for coverage reporting (optional)

### 2. How to Get EC2_SSH_KEY

On Windows (PowerShell):
```powershell
Get-Content your-key.pem | Set-Clipboard
```

On Linux/Mac:
```bash
cat your-key.pem | pbcopy  # Mac
cat your-key.pem | xclip -selection clipboard  # Linux
```

Or simply copy the entire content of the `.pem` file.

### 3. Update Docker Image Name

In `.github/workflows/ci-cd.yml`, update the `DOCKER_IMAGE_NAME` if needed:

```yaml
DOCKER_IMAGE_NAME: ${{ secrets.DOCKER_USERNAME }}/nodejs-cicd-app
```

Make sure it matches your Docker Hub repository name.

 Docker Configuration

### Dockerfile Overview

The Dockerfile uses:
- **Base Image**: `node:18-alpine` (lightweight)
- **Security**: Non-root user execution
- **Health Checks**: Built-in health check endpoint
- **Optimization**: Multi-stage build principles

### Building and Testing Docker Image

```bash
# Build image
docker build -t nodejs-cicd-app .

# Run container
docker run -d -p 3000:3000 --name nodejs-app nodejs-cicd-app

# Check logs
docker logs nodejs-app

# Test health endpoint
curl http://localhost:3000/health

# Stop and remove
docker stop nodejs-app
docker rm nodejs-app
```

### Push to Docker Hub

```bash
# Login to Docker Hub
docker login

# Tag image
docker tag nodejs-cicd-app <your-docker-username>/nodejs-cicd-app:latest

# Push image
docker push <your-docker-username>/nodejs-cicd-app:latest
```

 CI/CD Pipeline

The pipeline consists of three main jobs:

### Job 1: Build and Test
- Checks out code
- Sets up Node.js environment
- Installs dependencies
- Runs tests with Jest
- Generates coverage reports
- **Triggers on**: Every push and pull request

### Job 2: Docker Build and Push
- Builds Docker image
- Pushes to Docker Hub
- Uses Docker layer caching for faster builds
- Tags images with branch name, SHA, and version
- **Triggers on**: Push to main/master/develop (not on PRs)

### Job 3: Deploy to EC2
- Configures AWS credentials
- Copies deployment script to EC2
- SSH into EC2 and executes deployment
- Pulls latest Docker image
- Stops old container and starts new one
- Performs health checks
- **Triggers on**: Push to main/master branch only

 📤 Deployment Process

### Automatic Deployment

1. Push code to `main` or `master` branch
2. GitHub Actions automatically:
   - Builds and tests the code
   - Creates Docker image
   - Pushes to Docker Hub
   - Deploys to EC2
   - Verifies deployment

 Manual Deployment

You can also trigger deployment manually:

1. Go to **Actions** tab in GitHub
2. Select **CI/CD Pipeline** workflow
3. Click **Run workflow**
4. Select branch and click **Run workflow**

 Deployment Script Flow

The `deploy.sh` script:
1. Logs into Docker Hub
2. Pulls the latest image
3. Stops existing container
4. Removes old container
5. Runs new container
6. Waits for health check
7. Verifies deployment
 🧪 Testing

 Run Tests Locally

```bash
# Run all tests
npm test

# Run tests with coverage
npm test -- --coverage

# Run tests in watch mode
npm run test:watch
```

 Test Endpoints

```bash
# Health check
curl http://localhost:3000/health

# Root endpoint
curl http://localhost:3000/

# API status
curl http://localhost:3000/api/status
```

### Test on EC2

After deployment, test on your EC2 instance:

```bash
# From your local machine
curl http://<EC2_PUBLIC_IP>:3000/health

# Or SSH into EC2 and test locally
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
curl http://localhost:3000/health
```

 Troubleshooting

 GitHub Actions Fails

**Issue**: Build fails
- **Solution**: Check Node.js version compatibility
- Check `package.json` for correct dependencies

**Issue**: Docker build fails
- **Solution**: Verify Dockerfile syntax
- Test Docker build locally

**Issue**: Docker push fails
- **Solution**: Verify Docker Hub credentials in GitHub Secrets
- Check if Docker Hub repository exists

### EC2 Deployment Fails

**Issue**: SSH connection fails
- **Solution**: 
  - Verify EC2_SSH_KEY is correctly set (include entire key with headers)
  - Check EC2 security group allows SSH from GitHub Actions IPs
  - Verify EC2_HOST and EC2_USER are correct

**Issue**: Docker pull fails on EC2
- **Solution**:
  - Verify Docker Hub credentials are set in deploy.sh environment
  - Check if image exists in Docker Hub
  - Verify image name matches exactly

**Issue**: Container fails to start
- **Solution**:
  - SSH into EC2 and check logs: `docker logs nodejs-cicd-app`
  - Verify port 3000 is not already in use
  - Check EC2 security group allows port 3000

**Issue**: Health check fails
- **Solution**:
  - Check container logs: `docker logs nodejs-cicd-app`
  - Verify application is running: `docker ps`
  - Test manually: `curl http://localhost:3000/health`

 Common EC2 Commands

```bash
# Check Docker status
sudo systemctl status docker

# Check running containers
docker ps

# Check container logs
docker logs nodejs-cicd-app

# Check container status
docker inspect nodejs-cicd-app

# Restart Docker service
sudo systemctl restart docker

# Remove old containers
docker container prune -f

# Remove old images
docker image prune -a -f

# View system resources
docker stats
```

### Debug Deployment Script

SSH into EC2 and run deployment script manually:

```bash
# Set environment variables
export DOCKER_USERNAME="your-username"
export DOCKER_PASSWORD="your-password"
export DOCKER_IMAGE="your-username/nodejs-cicd-app"
export IMAGE_TAG="latest"
export APP_PORT=3000

# Run script
bash ~/deployment/deploy.sh
```

 Environment Variables

 Application Environment Variables

Create a `.env` file (or set in EC2/Docker):

```env
PORT=3000
NODE_ENV=production
```

### Docker Environment Variables

Set in `docker run` command or docker-compose.yml:

```bash
docker run -d \
  -e NODE_ENV=production \
  -e PORT=3000 \
  nodejs-cicd-app
```

 Security Best Practices

1. **Never commit secrets**: Use GitHub Secrets for sensitive data
2. **Use non-root user**: Dockerfile already uses non-root user
3. **Keep dependencies updated**: Regularly update npm packages
4. **Use HTTPS**: Consider using a reverse proxy (nginx) with SSL
5. **Restrict EC2 access**: Limit SSH and application port access in security groups
6. **Regular updates**: Keep EC2 instance and Docker updated
7. **Use IAM roles**: Consider using IAM roles instead of access keys

 Next Steps

- [ ] Set up custom domain with Route 53
- [ ] Configure SSL/TLS with Let's Encrypt
- [ ] Add nginx reverse proxy
- [ ] Set up monitoring with CloudWatch
- [ ] Configure log aggregation
- [ ] Add database integration
- [ ] Implement blue-green deployment
- [ ] Set up staging environment
- [ ] Add database migrations to pipeline
- [ ] Configure automated backups

 Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Docker Documentation](https://docs.docker.com/)
- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)

 License

MIT License

## 👥 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

**Note**: This is a production-ready template. Make sure to:
- Review and customize the configuration
- Set up proper monitoring and logging
- Implement proper security measures
- Test thoroughly before production use
