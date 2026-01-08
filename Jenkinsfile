pipeline {
    agent any
    
    options {
        // Discard old builds: keep only last 2 builds and builds older than 30 days
        buildDiscarder(logRotator(
            numToKeepStr: '2',           // Keep only the last 2 builds
            daysToKeepStr: '30',          // Discard builds older than 30 days
            artifactNumToKeepStr: '2',    // Keep artifacts for last 2 builds
            artifactDaysToKeepStr: '30'   // Discard artifacts older than 30 days
        ))
        
        // Add timestamps to console output
        timestamps()
        
        // Disable concurrent builds
        disableConcurrentBuilds()
    }
    
    environment {
        // Project configuration
        PROJECT_NAME = 'jenkins-projects-deployment'
        HTML_FILE = 'jenkins-projects.html'
        
        // Docker Hub configuration
        // IMPORTANT: Replace 'yourdockerhubusername' with your actual Docker Hub username
        DOCKERHUB_USERNAME = 'yourdockerhubusername'
        DOCKER_IMAGE_NAME = 'jenkins-projects-web'
        DOCKER_IMAGE = "${DOCKERHUB_USERNAME}/${DOCKER_IMAGE_NAME}"
        DOCKER_TAG = "${env.BUILD_NUMBER}"
        
        // Container configuration
        CONTAINER_NAME = 'jenkins-projects-container'
        HOST_PORT = '8081'
        CONTAINER_PORT = '80'
        
        // Jenkins Credentials ID for Docker Hub
        // This should match the ID you create in Jenkins Credentials Manager
        DOCKERHUB_CREDENTIALS_ID = 'dockerhub-credentials'
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo '📥 Checking out source code...'
                // If using Git, this will automatically checkout
                // For manual workspace, just verify files exist
                script {
                    if (!fileExists(env.HTML_FILE)) {
                        error "❌ ${env.HTML_FILE} not found in workspace!"
                    }
                    echo "✅ Found ${env.HTML_FILE}"
                }
            }
        }
        
        stage('Validate HTML') {
            steps {
                echo '🔍 Validating HTML file...'
                script {
                    // Check if file is not empty
                    def fileSize = sh(
                        script: "stat -f%z '${env.HTML_FILE}' 2>/dev/null || stat -c%s '${env.HTML_FILE}'",
                        returnStdout: true
                    ).trim()
                    
                    echo "File size: ${fileSize} bytes"
                    
                    if (fileSize.toInteger() == 0) {
                        error "❌ HTML file is empty!"
                    }
                    
                    // Basic HTML structure validation
                    def hasDoctype = sh(
                        script: "grep -q '<!DOCTYPE html>' '${env.HTML_FILE}' && echo 'true' || echo 'false'",
                        returnStdout: true
                    ).trim()
                    
                    if (hasDoctype == 'true') {
                        echo "✅ HTML file has proper DOCTYPE declaration"
                    } else {
                        echo "⚠️  Warning: No DOCTYPE declaration found"
                    }
                }
            }
        }
        
        stage('Archive Artifacts') {
            steps {
                echo '📦 Archiving HTML file as build artifact...'
                archiveArtifacts artifacts: "${env.HTML_FILE}", 
                                fingerprint: true,
                                allowEmptyArchive: false
            }
        }
        
        stage('Build Docker Image') {
            steps {
                echo '🐳 Building Docker image...'
                script {
                    sh """
                        echo "Building Docker image: ${env.DOCKER_IMAGE}:${env.DOCKER_TAG}"
                        docker build -t ${env.DOCKER_IMAGE}:${env.DOCKER_TAG} .
                        docker tag ${env.DOCKER_IMAGE}:${env.DOCKER_TAG} ${env.DOCKER_IMAGE}:latest
                        
                        echo "✅ Docker image built successfully"
                        echo "Tagged as: ${env.DOCKER_IMAGE}:${env.DOCKER_TAG}"
                        echo "Tagged as: ${env.DOCKER_IMAGE}:latest"
                    """
                }
            }
        }
        
        stage('Push to Docker Hub') {
            steps {
                echo '📤 Pushing image to Docker Hub...'
                script {
                    // Use Jenkins credentials to login and push
                    withCredentials([usernamePassword(
                        credentialsId: env.DOCKERHUB_CREDENTIALS_ID,
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )]) {
                        sh '''
                            # Login to Docker Hub
                            echo "Logging in to Docker Hub as ${DOCKER_USER}..."
                            echo "${DOCKER_PASS}" | docker login -u "${DOCKER_USER}" --password-stdin
                            
                            # Push both tags
                            echo "Pushing ${DOCKER_IMAGE}:${DOCKER_TAG}..."
                            docker push ${DOCKER_IMAGE}:${DOCKER_TAG}
                            
                            echo "Pushing ${DOCKER_IMAGE}:latest..."
                            docker push ${DOCKER_IMAGE}:latest
                            
                            echo "✅ Images pushed successfully to Docker Hub"
                            echo "🔗 View on Docker Hub: https://hub.docker.com/r/${DOCKERHUB_USERNAME}/${DOCKER_IMAGE_NAME}"
                            
                            # Logout for security
                            docker logout
                            echo "🔒 Logged out from Docker Hub"
                        '''
                    }
                }
            }
        }
        
        stage('Deploy to Docker') {
            steps {
                echo '🚀 Deploying Docker container from Docker Hub...'
                script {
                    sh """
                        # Stop and remove old container if exists
                        echo "Checking for existing container..."
                        if docker ps -a --format '{{.Names}}' | grep -q "^${env.CONTAINER_NAME}\$"; then
                            echo "Stopping existing container..."
                            docker stop ${env.CONTAINER_NAME} || true
                            echo "Removing existing container..."
                            docker rm ${env.CONTAINER_NAME} || true
                            echo "Old container removed"
                        fi
                        
                        # Pull latest image from Docker Hub
                        echo "Pulling image from Docker Hub..."
                        docker pull ${env.DOCKER_IMAGE}:latest
                        
                        # Run new container from Docker Hub image
                        echo "Starting new container from Docker Hub image..."
                        docker run -d \\
                            --name ${env.CONTAINER_NAME} \\
                            -p ${env.HOST_PORT}:${env.CONTAINER_PORT} \\
                            --restart unless-stopped \\
                            ${env.DOCKER_IMAGE}:latest
                        
                        echo ""
                        echo "✅ Container deployed successfully"
                        echo "🌐 Access your website at: http://localhost:${env.HOST_PORT}"
                        echo "🌐 Or from browser: http://<YOUR_EC2_PUBLIC_IP>:${env.HOST_PORT}"
                        
                        # Show container info
                        echo ""
                        echo "📦 Container Details:"
                        docker ps --filter name=${env.CONTAINER_NAME} --format "table {{.ID}}\\t{{.Names}}\\t{{.Status}}\\t{{.Ports}}"
                        
                        echo ""
                        echo "🐳 Docker Hub Image: ${env.DOCKER_IMAGE}:latest"
                        echo "🏷️  Build Number: ${env.BUILD_NUMBER}"
                    """
                }
            }
        }
        
        stage('Cleanup Old Images') {
            steps {
                echo '🧹 Cleaning up old Docker images...'
                script {
                    sh """
                        echo "Removing dangling images..."
                        docker image prune -f
                        
                        echo "Listing remaining images for ${env.DOCKER_IMAGE_NAME}:"
                        docker images | grep ${env.DOCKER_IMAGE_NAME} || echo "No local images found"
                    """
                }
            }
        }
        
        stage('Verify Deployment') {
            steps {
                echo '✅ Verifying deployment...'
                script {
                    sh """
                        # Wait a moment for container to fully start
                        sleep 3
                        
                        # Check if container is running
                        if docker ps --filter name=${env.CONTAINER_NAME} --format '{{.Names}}' | grep -q "^${env.CONTAINER_NAME}\$"; then
                            echo "✅ Container is running"
                        else
                            echo "❌ Container is not running!"
                            exit 1
                        fi
                        
                        # Test HTTP endpoint
                        echo "Testing HTTP endpoint..."
                        HTTP_STATUS=\\$(curl -s -o /dev/null -w "%{http_code}" http://localhost:${env.HOST_PORT} || echo "000")
                        
                        if [ "\\$HTTP_STATUS" = "200" ]; then
                            echo "✅ Website is accessible (HTTP \\$HTTP_STATUS)"
                        else
                            echo "⚠️  Warning: HTTP status is \\$HTTP_STATUS"
                        fi
                        
                        echo ""
                        echo "🎉 Deployment verified successfully!"
                        echo "Build #${env.BUILD_NUMBER} deployed at \\$(date)"
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo '✅ Pipeline completed successfully!'
            echo "Build #${env.BUILD_NUMBER} - SUCCESS"
            echo "🐳 Docker Hub: https://hub.docker.com/r/${env.DOCKERHUB_USERNAME}/${env.DOCKER_IMAGE_NAME}"
            echo "🌐 Application: http://<EC2-IP>:${env.HOST_PORT}"
        }
        
        failure {
            echo '❌ Pipeline failed!'
            echo "Build #${env.BUILD_NUMBER} - FAILURE"
            echo "Check console output for details"
        }
        
        always {
            echo '🧹 Cleaning up workspace...'
            // Optional: Clean workspace after build
            // cleanWs()
        }
    }
}
