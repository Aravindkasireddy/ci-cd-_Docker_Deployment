# Jenkins Projects Deployment

This project deploys the **Jenkins Projects Interactive Guide** HTML page using Docker and Jenkins CI/CD pipeline.

## 📋 Prerequisites

- ✅ EC2 instance with Docker installed
- ✅ Jenkins installed and running
- ✅ Jenkins user added to docker group: `sudo usermod -aG docker jenkins`
- ✅ Port 8081 open in EC2 Security Group

## 🚀 Quick Start

### 1. Setup Jenkins Job

1. Create a new **Pipeline** job in Jenkins
2. Configure SCM or use Pipeline script from this repository
3. Point to the `Jenkinsfile` in this directory

### 2. Configure EC2 Security Group

Allow inbound traffic on port **8081**:
```bash
# If using AWS CLI
aws ec2 authorize-security-group-ingress \
    --group-id sg-xxxxxxxxx \
    --protocol tcp \
    --port 8081 \
    --cidr 0.0.0.0/0
```

Or via AWS Console:
- Go to EC2 → Security Groups
- Edit Inbound Rules
- Add Rule: **Custom TCP**, Port **8081**, Source **0.0.0.0/0**

### 3. Add Jenkins User to Docker Group

```bash
# SSH into your EC2 instance
sudo usermod -aG docker jenkins

# Restart Jenkins to apply group changes
sudo systemctl restart jenkins
```

### 4. Run the Pipeline

Click **"Build Now"** in Jenkins and watch the magic happen! 🎉

## 🐳 Docker Deployment

The pipeline will:
1. ✅ Build a Docker image with nginx + HTML file
2. ✅ Stop and remove old container (if exists)
3. ✅ Start new container on port 8081
4. ✅ Verify deployment with health check

## 🌐 Access Your Website

After successful deployment:
```
http://<YOUR_EC2_PUBLIC_IP>:8081
```

Example:
```
http://54.123.45.67:8081
```

## 📦 Build Retention Policy

- **Keeps**: Last 2 builds
- **Discards**: Builds older than 30 days
- **Artifacts**: Retained for 2 builds or 30 days

## 🛠️ Manual Docker Commands

If you need to manage the container manually:

```bash
# View running containers
docker ps

# View all containers
docker ps -a

# Stop container
docker stop jenkins-projects-container

# Remove container
docker rm jenkins-projects-container

# View logs
docker logs jenkins-projects-container

# View images
docker images | grep jenkins-projects

# Remove old images
docker image prune -a

# Access container shell
docker exec -it jenkins-projects-container sh
```

## 📁 Project Structure

```
.
├── Dockerfile                  # Docker image definition
├── Jenkinsfile                # CI/CD pipeline
├── jenkins-projects.html      # Main HTML file
├── .dockerignore              # Docker build exclusions
└── README.md                  # This file
```

## 🔧 Customization

### Change Port

Edit `HOST_PORT` in Jenkinsfile:
```groovy
HOST_PORT = '8081'  // Change to your desired port
```

### Container Name

Edit `CONTAINER_NAME` in Jenkinsfile:
```groovy
CONTAINER_NAME = 'jenkins-projects-container'
```

## 🐛 Troubleshooting

### Container won't start
```bash
# Check Docker logs
docker logs jenkins-projects-container

# Verify Docker is running
sudo systemctl status docker
```

### Permission denied
```bash
# Ensure Jenkins user is in docker group
groups jenkins

# Add Jenkins to docker group
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### Port already in use
```bash
# Check what's using port 8081
sudo lsof -i :8081

# Or change the port in Jenkinsfile
```

### Can't access from browser
```bash
# Check EC2 Security Group allows port 8081
# Check if container is running
docker ps | grep jenkins-projects

# Test locally first
curl http://localhost:8081
```

## 📊 Pipeline Stages

1. **Checkout** - Verify source files
2. **Validate HTML** - Check file integrity
3. **Archive Artifacts** - Save build artifacts
4. **Build Docker Image** - Create nginx image with HTML
5. **Deploy to Docker** - Run container
6. **Verify Deployment** - Health check

## 🎯 Success Criteria

✅ Docker image built successfully  
✅ Old container stopped and removed  
✅ New container running on port 8081  
✅ HTTP 200 response from website  
✅ Container auto-restarts on failure  

## 📝 Notes

- Container runs with `--restart unless-stopped` flag
- Each build creates a new Docker image tagged with build number
- Latest tag always points to most recent successful build
- Health checks ensure container reliability

---

**Happy Building! 🚀**
