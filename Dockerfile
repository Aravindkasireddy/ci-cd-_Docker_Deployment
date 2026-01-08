# Use official nginx alpine image (lightweight)
FROM nginx:alpine

# Set metadata
LABEL maintainer="DevOps Team"
LABEL description="Jenkins Projects Interactive Guide"

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy the HTML file to nginx html directory
COPY jenkins-projects.html /usr/share/nginx/html/index.html

# Copy custom nginx configuration (optional)
# COPY nginx.conf /etc/nginx/nginx.conf

# Expose port 80
EXPOSE 80

# Health check to ensure nginx is running
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# Start nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
