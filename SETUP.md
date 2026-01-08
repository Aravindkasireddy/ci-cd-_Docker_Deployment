# Docker Hub Deployment with Jenkins

Complete guide to set up Jenkins CI/CD pipeline with Docker Hub integration.

---

## 📋 Prerequisites

- ✅ EC2 instance with Docker installed  
- ✅ Jenkins installed and running
- ✅ Docker Hub account ([Sign up here](https://hub.docker.com/))
- ✅ Port 8081 open in EC2 Security Group

---

## 🔐 Step 1: Create Docker Hub Credentials in Jenkins

### 1.1 Get Your Docker Hub Credentials

- **Username**: Your Docker Hub username
- **Password**: Your Docker Hub password (or Access Token - recommended)

💡 **Recommended**: Use [Docker Hub Access Token](https://hub.docker.com/settings/security) instead of password:
1. Log in to Docker Hub
2. Go to **Account Settings** → **Security** → **New Access Token**
3. Create token with **Read, Write, Delete** permissions
4. Copy the token (you won't see it again!)

### 1.2 Add Credentials to Jenkins

1. **Open Jenkins** → **Manage Jenkins** → **Credentials**
2. Click on **(global)** domain
3. Click **Add Credentials**
4. Fill in:
   - **Kind**: Username with password
   - **Scope**: Global
   - **Username**: Your Docker Hub username
   - **Password**: Your Docker Hub password or access token
   - **ID**: `dockerhub-credentials` (MUST match Jenkinsfile!)
   - **Description**: Docker Hub Credentials
5. Click **Create**

![Jenkins Credentials](https://docs.cloudbees.com/docs/cloudbees-ci/latest/cloud-secure-guide/_images/credentials-add.png)

---

## 🐳 Step 2: Configure Docker Hub Username in Jenkinsfile

Edit the `Jenkinsfile` and replace `yourdockerhubusername`:

```groovy
DOCKERHUB_USERNAME = 'yourdockerhubusername'  // ← Change this!
```

Example:
```groovy
DOCKERHUB_USERNAME = 'johndoe'  // If your Docker Hub username is "johndoe"
```

---

## 🛠️ Step 3: Setup Jenkins User Permissions

```bash
# SSH into your EC2 instance

# Add Jenkins user to docker group
sudo usermod -aG docker jenkins

# Add your user to docker group (optional, for manual testing)
sudo usermod -aG docker $USER

# Restart Jenkins to apply changes
sudo systemctl restart jenkins

# Restart Docker
sudo systemctl restart docker

# Verify permissions
sudo -u jenkins docker ps
```

---

## 🌐 Step 4: Configure EC2 Security Group

Allow inbound traffic on port **8081**:

**Via AWS Console:**
1. Go to **EC2** → **Security Groups**
2. Select your instance's security group
3. **Inbound Rules** → **Edit inbound rules**
4. **Add Rule**:
   - Type: **Custom TCP**
   - Port: **8081**
   - Source: **0.0.0.0/0** (or your IP for security)
5. **Save rules**

**Via AWS CLI:**
```bash
aws ec2 authorize-security-group-ingress \
    --group-id sg-xxxxxxxxx \
    --protocol tcp \
    --port 8081 \
    --cidr 0.0.0.0/0
```

---

## 🚀 Step 5: Create Jenkins Pipeline Job

1. **New Item** → **Pipeline** → Enter name: `docker-deployment-pipeline`
2. **Pipeline** section:
   - **Definition**: Pipeline script from SCM
   - **SCM**: Git (or use "Pipeline script" and paste Jenkinsfile)
   - **Repository URL**: Your Git repository URL find
   - **Branch**: `*/main` (or your branch name)
   - **Script Path**: `Jenkinsfile`
3. **Save**

---

## ▶️ Step 6: Run the Pipeline

1. Click **"Build Now"**
2. Monitor the build in **Console Output**

### Expected Pipeline Stages:

1. ✅ **Checkout** - Verify source files
2. ✅ **Validate HTML** - Check file integrity  
3. ✅ **Archive Artifacts** - Save build artifacts
4. ✅ **Build Docker Image** - Create Docker image
5. ✅ **Push to Docker Hub** - Upload to Docker Hub 🆕
6. ✅ **Deploy to Docker** - Pull from Docker Hub and run
7. ✅ **Cleanup Old Images** - Remove dangling images
8. ✅ **Verify Deployment** - Health check

---

## 🌐 Step 7: Access Your Application

After successful deployment:

```
http://<YOUR_EC2_PUBLIC_IP>:8081
```

Example:
```
http://54.123.45.67:8081
```

---

## 🐳 Docker Hub Verification

### View Your Image on Docker Hub

```
https://hub.docker.com/r/<your-username>/jenkins-projects-web
```

### Pull Image Manually (Optional)

```bash
docker pull <your-username>/jenkins-projects-web:latest
```

---

## 📊 Pipeline Workflow

```mermaid
graph LR
    A[Checkout Code] --> B[Validate HTML]
    B --> C[Build Docker Image]
    C --> D[Push to Docker Hub]
    D --> E[Pull from Docker Hub]
    E --> F[Deploy Container]
    F --> G[Verify Deployment]
```

**Complete Flow:**
1. Jenkins builds Docker image locally
2. Jenkins pushes image to Docker Hub (using credentials)
3. Jenkins pulls the same image from Docker Hub
4. Jenkins runs container from Docker Hub image
5. Container accessible on port 8081

---

## 🔧 Manual Docker Hub Commands

```bash
# Login to Docker Hub
docker login -u <your-username>

# Build image
docker build -t <your-username>/jenkins-projects-web:latest .

# Push to Docker Hub
docker push <your-username>/jenkins-projects-web:latest

# Pull from Docker Hub
docker pull <your-username>/jenkins-projects-web:latest

# Run container
docker run -d -p 8081:80 --name jenkins-projects-container \
    <your-username>/jenkins-projects-web:latest

# View running containers
docker ps

# View container logs
docker logs jenkins-projects-container

# Stop and remove
docker stop jenkins-projects-container
docker rm jenkins-projects-container
```

---

## 🐛 Troubleshooting

### Issue: "permission denied while trying to connect to Docker daemon"

```bash
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### Issue: "unauthorized: authentication required"

- Check Docker Hub credentials in Jenkins
- Verify credentials ID matches `dockerhub-credentials`
- Ensure Docker Hub username is correct in Jenkinsfile

### Issue: "repository does not exist"

```bash
# Create repository on Docker Hub first, or:
# Make sure DOCKERHUB_USERNAME matches your actual username
```

### Issue: "Cannot connect to Docker daemon"

```bash
sudo systemctl status docker
sudo systemctl start docker
```

### Issue: "Port 8081 already in use"

```bash
# Check what's using the port
sudo lsof -i :8081

# Or change  HOST_PORT in Jenkinsfile
```

---

## 📁 Project Structure

```
.
├── Dockerfile                 # nginx + HTML
├── Jenkinsfile               # CI/CD pipeline with Docker Hub
├── jenkins-projects.html     # Application
├── .dockerignore            # Build exclusions  
├── README.md                # This guide
└── SETUP.md                 # Detailed setup (this file)
```

---

## 🔒 Security Best Practices

✅ Use Docker Hub Access Tokens instead of passwords  
✅ Set credential scope to "Global" in Jenkins  
✅ Never commit credentials to Git  
✅ Use private Docker Hub repositories for sensitive apps  
✅ Regularly rotate access tokens  
✅ Limit EC2 Security Group to specific IPs if possible  

---

## 📦 Build Retention Policy

- **Keeps**: Last 2 builds
- **Discards**: Builds older than 30 days
- **Artifacts**: Last 2 builds or 30 days
- **Docker Images**: Latest tag always points to most recent build

---

## 🎯 Success Criteria

✅ Jenkins credentials configured correctly  
✅ Docker Hub username set in Jenkinsfile  
✅ Image built and tagged successfully  
✅ Image pushed to Docker Hub  
✅ Image pulled from Docker Hub  
✅ Container running on port 8081  
✅ HTTP 200 response from website  
✅ Container auto-restarts on failure  

---

## 📝 Important Environment Variables

```groovy
DOCKERHUB_USERNAME = 'yourdockerhubusername'  // ← CHANGE THIS!
DOCKERHUB_CREDENTIALS_ID = 'dockerhub-credentials'  // Must match Jenkins
DOCKER_IMAGE_NAME = 'jenkins-projects-web'
HOST_PORT = '8081'  // External port
CONTAINER_PORT = '80'  // Internal nginx port
```

---

## 🔄 Updating Your Application

1. Make changes to `jenkins-projects.html`
2. Commit and push to Git
3. Click **"Build Now"** in Jenkins
4. New image automatically built, pushed, and deployed
5. Each build creates a new Docker Hub tag with build number

---

## 📊 Viewing Build History

**Jenkins Dashboard:**
- Build #1 → Tag: `<username>/jenkins-projects-web:1`
- Build #2 → Tag: `<username>/jenkins-projects-web:2`
- Latest → Tag: `<username>/jenkins-projects-web:latest`

**Docker Hub:**
- View all tags at: `https://hub.docker.com/r/<username>/jenkins-projects-web/tags`

---

**Happy Deploying! 🚀**

Need help? Check Jenkins console output or Docker logs!
