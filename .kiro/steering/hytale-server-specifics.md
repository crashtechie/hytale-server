---
description: Hytale server implementation guidelines including configuration, Docker setup, and server management
inclusion: auto
fileMatchPattern: '*hytale*'
---

# Hytale Server Specific Guidelines

## Server Requirements

### System Requirements
- Base OS: Ubuntu 24.04 LTS
- Java Runtime: OpenJDK (version as specified in Hytale Server Manual)
- Minimum RAM: 2GB (4GB recommended)
- Minimum CPU: 2 cores
- Disk Space: 10GB minimum for server and world data

### Network Requirements
- Default Server Port: 40000 (TCP/UDP)
- Query Port: Configurable (if enabled)
- RCON Port: Configurable (if enabled)
- Ensure ports are properly exposed in Docker configuration

## Server Configuration

### Directory Structure
```
/opt/hytale-server/
├── server/           # Server binaries and libraries
├── config/           # Configuration files (read-only mount)
│   ├── server.properties
│   └── permissions.yml
├── data/             # World data and player data (persistent)
│   ├── worlds/
│   └── players/
├── logs/             # Server logs (persistent)
│   └── latest.log
├── plugins/          # Server plugins (if supported)
└── backups/          # Automated backups (persistent)
```

### Configuration Files
- Mount configuration as read-only when possible
- Use environment variables for runtime configuration
- Validate configuration before server start
- Provide configuration templates

### Server Properties
```properties
# Example server.properties structure
server-name=${SERVER_NAME}
server-port=${SERVER_PORT:-40000}
max-players=${MAX_PLAYERS:-20}
gamemode=${GAMEMODE:-survival}
difficulty=${DIFFICULTY:-normal}
enable-query=${ENABLE_QUERY:-false}
enable-rcon=${ENABLE_RCON:-false}
```

## Docker Implementation

### Dockerfile Structure
```dockerfile
FROM ubuntu:24.04

# Install dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        openjdk-XX-jre-headless \
        curl \
        ca-certificates && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create server user and directories
RUN groupadd -r hytale && \
    useradd -r -g hytale -d /opt/hytale-server hytale && \
    mkdir -p /opt/hytale-server/{server,config,data,logs,backups} && \
    chown -R hytale:hytale /opt/hytale-server

WORKDIR /opt/hytale-server

# Copy server files
COPY --chown=hytale:hytale server/ ./server/
COPY --chown=hytale:hytale scripts/ ./scripts/

# Set permissions
RUN chmod +x ./scripts/*.sh

# Expose server port
EXPOSE 40000/tcp 40000/udp

# Switch to non-root user
USER hytale

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD ./scripts/healthcheck.sh

# Start server
CMD ["./scripts/start-server.sh"]
```

### Volume Mounts
```yaml
volumes:
  # Configuration (read-only)
  - ./config:/opt/hytale-server/config:ro
  
  # Persistent data (read-write)
  - hytale-data:/opt/hytale-server/data:rw
  - hytale-logs:/opt/hytale-server/logs:rw
  - hytale-backups:/opt/hytale-server/backups:rw
```

## Server Management Scripts

### Start Script
```bash
#!/bin/bash
set -euo pipefail

readonly SERVER_DIR="/opt/hytale-server"
readonly SERVER_JAR="$SERVER_DIR/server/hytale-server.jar"
readonly LOG_FILE="$SERVER_DIR/logs/latest.log"

# Validate environment
function validate_environment() {
    if [[ ! -f "$SERVER_JAR" ]]; then
        echo "ERROR: Server JAR not found: $SERVER_JAR"
        exit 1
    fi
    
    # Validate required environment variables
    : "${SERVER_NAME:?SERVER_NAME is required}"
    : "${SERVER_PORT:?SERVER_PORT is required}"
}

# Generate configuration
function generate_config() {
    local config_file="$SERVER_DIR/config/server.properties"
    
    # Use template or environment variables
    envsubst < "$config_file.template" > "$config_file"
}

# Start server
function start_server() {
    echo "Starting Hytale server..."
    echo "Server Name: $SERVER_NAME"
    echo "Server Port: $SERVER_PORT"
    
    exec java \
        -Xms${MIN_MEMORY:-2G} \
        -Xmx${MAX_MEMORY:-4G} \
        -XX:+UseG1GC \
        -XX:+ParallelRefProcEnabled \
        -XX:MaxGCPauseMillis=200 \
        -XX:+UnlockExperimentalVMOptions \
        -XX:+DisableExplicitGC \
        -XX:G1NewSizePercent=30 \
        -XX:G1MaxNewSizePercent=40 \
        -XX:G1HeapRegionSize=8M \
        -XX:G1ReservePercent=20 \
        -XX:G1HeapWastePercent=5 \
        -XX:G1MixedGCCountTarget=4 \
        -XX:InitiatingHeapOccupancyPercent=15 \
        -XX:G1MixedGCLiveThresholdPercent=90 \
        -XX:G1RSetUpdatingPauseTimePercent=5 \
        -XX:SurvivorRatio=32 \
        -XX:+PerfDisableSharedMem \
        -XX:MaxTenuringThreshold=1 \
        -jar "$SERVER_JAR" \
        --nogui
}

validate_environment
generate_config
start_server
```

### Health Check Script
```bash
#!/bin/bash
set -euo pipefail

readonly SERVER_PORT="${SERVER_PORT:-40000}"
readonly TIMEOUT=5

# Check if server port is listening
if timeout "$TIMEOUT" bash -c "echo > /dev/tcp/localhost/$SERVER_PORT" 2>/dev/null; then
    exit 0
else
    exit 1
fi
```

### Backup Script
```bash
#!/bin/bash
set -euo pipefail

readonly BACKUP_DIR="/opt/hytale-server/backups"
readonly DATA_DIR="/opt/hytale-server/data"
readonly TIMESTAMP=$(date +%Y%m%d_%H%M%S)
readonly BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
readonly MAX_BACKUPS=7

function create_backup() {
    echo "Creating backup: $BACKUP_FILE"
    tar -czf "$BACKUP_FILE" -C "$DATA_DIR" .
    echo "Backup created successfully"
}

function cleanup_old_backups() {
    local backup_count=$(ls -1 "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | wc -l)
    
    if [[ $backup_count -gt $MAX_BACKUPS ]]; then
        echo "Cleaning up old backups (keeping $MAX_BACKUPS most recent)"
        ls -1t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +$((MAX_BACKUPS + 1)) | xargs rm -f
    fi
}

mkdir -p "$BACKUP_DIR"
create_backup
cleanup_old_backups
```

## Monitoring and Logging

### Log Management
- Rotate logs to prevent disk space issues
- Use structured logging format (JSON)
- Separate application logs from access logs
- Implement log aggregation for production

### Metrics to Monitor
- Server uptime
- Player count
- Memory usage
- CPU usage
- Disk space
- Network traffic
- Error rates
- Response times

### Alerting
- Alert on server crashes
- Alert on high resource usage
- Alert on disk space low
- Alert on repeated errors
- Alert on security events

## Performance Optimization

### JVM Tuning
- Use G1GC for better performance
- Set appropriate heap sizes based on player count
- Enable JVM flags for optimization
- Monitor garbage collection metrics

### Server Optimization
- Limit view distance appropriately
- Configure entity limits
- Optimize world generation settings
- Use efficient data structures
- Implement caching where appropriate

## Security Considerations

### Server Hardening
- Run server as non-root user
- Limit file system access
- Implement rate limiting
- Enable DDoS protection
- Use firewall rules
- Implement authentication for admin access

### Player Security
- Validate player inputs
- Implement anti-cheat measures (if available)
- Log suspicious activities
- Implement ban/kick functionality
- Protect player data privacy

### Network Security
- Use encryption for admin connections (RCON)
- Implement connection limits
- Filter malicious packets
- Monitor for unusual traffic patterns
- Keep server software updated

## Backup and Recovery

### Backup Strategy
- Automated daily backups
- Retain backups for 7 days minimum
- Test backup restoration regularly
- Store backups in separate location
- Encrypt sensitive backup data

### Disaster Recovery
- Document recovery procedures
- Test recovery process regularly
- Maintain backup of configuration
- Keep server binaries versioned
- Have rollback plan ready

## Update and Maintenance

### Update Process
1. Announce maintenance window to players
2. Create backup before update
3. Test update in staging environment
4. Apply update during low-traffic period
5. Verify server functionality
6. Monitor for issues post-update

### Maintenance Tasks
- Regular security updates
- Log rotation and cleanup
- Backup verification
- Performance monitoring
- Resource usage review
- Player feedback review
