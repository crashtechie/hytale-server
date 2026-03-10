---
description: Docker and container best practices for building secure, efficient images
inclusion: auto
fileMatchPattern: 'Dockerfile*'
---

# Docker Best Practices

## Dockerfile Construction

### Layer Optimization
- Order instructions from least to most frequently changing
- Combine related RUN commands with `&&` to reduce layers
- Use multi-stage builds to minimize final image size
- Clean up package manager caches in the same RUN command

### Base Image Selection
```dockerfile
# Good: Specific version pinned
FROM ubuntu:24.04

# Bad: Using latest tag
FROM ubuntu:latest
```

### Efficient Caching
- Copy dependency files before source code
- Use `.dockerignore` to exclude unnecessary files
- Leverage build cache for faster rebuilds
- Invalidate cache intentionally when needed

### Security Hardening
```dockerfile
# Create non-root user
RUN groupadd -r hytale && useradd -r -g hytale hytale

# Set working directory
WORKDIR /opt/hytale-server

# Copy files with appropriate ownership
COPY --chown=hytale:hytale . .

# Switch to non-root user
USER hytale
```

## Image Size Optimization

### Minimize Layers
```dockerfile
# Good: Single layer for related operations
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        package1 \
        package2 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Bad: Multiple layers
RUN apt-get update
RUN apt-get install -y package1
RUN apt-get install -y package2
```

### Remove Unnecessary Files
- Delete package manager caches
- Remove build dependencies after compilation
- Exclude development tools from production images
- Use `.dockerignore` effectively

### Multi-Stage Builds
```dockerfile
# Build stage
FROM ubuntu:24.04 AS builder
RUN apt-get update && apt-get install -y build-tools
COPY . .
RUN make build

# Production stage
FROM ubuntu:24.04
COPY --from=builder /app/binary /usr/local/bin/
USER nobody
CMD ["binary"]
```

## Docker Compose Best Practices

### Service Configuration
```yaml
version: '3.8'

services:
  hytale-server:
    image: hytale-server:${VERSION:-latest}
    container_name: hytale-server
    restart: unless-stopped
    
    # Resource limits
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 4G
        reservations:
          memory: 2G
    
    # Security options
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL
    cap_add:
      - NET_BIND_SERVICE
    
    # Network configuration
    networks:
      - hytale-net
    ports:
      - "40000:40000/tcp"
      - "40000:40000/udp"
    
    # Volume mounts
    volumes:
      - ./data:/opt/hytale-server/data:rw
      - ./config:/opt/hytale-server/config:ro
      - ./logs:/opt/hytale-server/logs:rw
    
    # Environment variables
    env_file:
      - .env
    environment:
      - SERVER_NAME=${SERVER_NAME}
      - MAX_PLAYERS=${MAX_PLAYERS:-20}

networks:
  hytale-net:
    driver: bridge
```

### Environment Management
- Use `.env` files for environment-specific configuration
- Never commit `.env` files to version control
- Provide `.env.example` as template
- Validate required environment variables at startup

## Health Checks

### Container Health
```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1
```

### Compose Health Checks
```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:8080/health"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 60s
```

## Logging

### Structured Logging
- Log to stdout/stderr (Docker captures these)
- Use JSON format for structured logs
- Include timestamps and log levels
- Avoid logging sensitive information

### Log Management
```yaml
services:
  hytale-server:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

## Build Arguments and Variables

### Build-Time Configuration
```dockerfile
ARG UBUNTU_VERSION=24.04
FROM ubuntu:${UBUNTU_VERSION}

ARG BUILD_DATE
ARG VERSION
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.version="${VERSION}"
```

### Runtime Configuration
- Use environment variables for runtime configuration
- Provide sensible defaults
- Document all configurable options
- Validate configuration at startup

## Metadata and Labels

### OCI Image Annotations
```dockerfile
LABEL org.opencontainers.image.title="Hytale Game Server"
LABEL org.opencontainers.image.description="Ubuntu 24.04 based Hytale server"
LABEL org.opencontainers.image.vendor="Your Organization"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.source="https://github.com/your-org/hytale-server"
```
