# Quick Start Guide

## 🚀 Quick Setup (5 minutes)

### 1. Local Setup

```bash
# Clone and setup
git clone <your-repo-url>
cd nodejs-cicd-app
npm install

# Run locally
npm start
# Visit http://localhost:3000
```

### 2. Docker Hub Setup

1. Create account at [Docker Hub](https://hub.docker.com)
2. Create repository: `nodejs-cicd-app`
3. Note your username

### 3. AWS EC2 Setup

1. Launch EC2 instance (t2.micro, Amazon Linux 2)
2. Configure Security Group:
   - SSH (22) from your IP
   - Custom TCP (3000) from 0.0.0.0/0
3. SSH into instance and run:
   ```bash
   # Copy ec2-setup.sh to EC2 first
   chmod +x ec2-setup.sh
   ./ec2-setup.sh
   ```

### 4. GitHub Secrets

Go to: **Settings → Secrets and variables → Actions**

Add these secrets:

| Secret Name | Value |
|------------|-------|
| `DOCKER_USERNAME` | Your Docker Hub username |
| `DOCKER_PASSWORD` | Your Docker Hub password |
| `AWS_ACCESS_KEY_ID` | Your AWS Access Key |
| `AWS_SECRET_ACCESS_KEY` | Your AWS Secret Key |
| `AWS_REGION` | e.g., `us-east-1` |
| `EC2_HOST` | EC2 public IP or DNS |
| `EC2_USER` | `ec2-user` (Amazon Linux) or `ubuntu` (Ubuntu) |
| `EC2_SSH_KEY` | Entire content of your `.pem` file |
| `EC2_SSH_PORT` | `22` (default) |
| `APP_PORT` | `3000` |

### 5. Deploy!

```bash
# Push to main branch
git push origin main

# Watch the deployment in GitHub Actions tab
# Your app will be live at: http://<EC2_IP>:3000
```

## ✅ Verify Deployment

```bash
# Health check
curl http://<EC2_IP>:3000/health

# API test
curl http://<EC2_IP>:3000/api/status
```

## 🐛 Common Issues

- **SSH fails**: Check EC2_SSH_KEY includes entire key file
- **Docker pull fails**: Verify Docker Hub credentials
- **Port not accessible**: Check EC2 Security Group
- **Container won't start**: SSH into EC2 and check logs: `docker logs nodejs-cicd-app`

For detailed troubleshooting, see [README.md](README.md)
