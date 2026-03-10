# Getting Started

This guide will help you get your Hytale server up and running quickly using Docker.

## Prerequisites

Before you begin, ensure you have the following installed:

- **Docker Engine** 20.10 or later
- **Docker Compose** 2.0 or later
- **Git** (for cloning the repository)
- **4GB RAM** minimum (8GB recommended)
- **10GB disk space** minimum

### Installing Docker

#### Ubuntu/Debian
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

#### Other Platforms
Visit the [official Docker documentation](https://docs.docker.com/get-docker/) for installation instructions.

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/crashtechie/hytale-server.git
cd hytale-server
```

### 2. Configure Environment

Copy the example environment file and customize it:

```bash
cp .env.example .env
nano .env
```

**Minimum required configuration:**
```env
SERVER_NAME=My Hytale Server
SERVER_PORT=40000
MAX_PLAYERS=20
MIN_MEMORY=2G
MAX_MEMORY=4G
```

### 3. Build and Start

```bash
# Build the Docker image
docker-compose build

# Start the server
docker-compose up -d
```

### 4. Verify Server is Running

```bash
# Check container status
docker-compose ps

# View logs
docker-compose logs -f
```

You should see output indicating the server has started successfully.

## First-Time Setup

### Configure Server Settings

Edit the configuration files in the `config/` directory:

```bash
# Server properties
nano config/server.properties

# Permissions (if applicable)
nano config/permissions.yml
```

### Open Firewall Ports

Ensure your firewall allows traffic on the server port:

```bash
# UFW (Ubuntu)
sudo ufw allow 40000/tcp
sudo ufw allow 40000/udp

# firewalld (CentOS/RHEL)
sudo firewall-cmd --permanent --add-port=40000/tcp
sudo firewall-cmd --permanent --add-port=40000/udp
sudo firewall-cmd --reload
```

### Connect to Your Server

1. Launch Hytale game client
2. Go to Multiplayer
3. Add Server: `your-server-ip:40000`
4. Connect and enjoy!

## Basic Commands

### Server Management

```bash
# Start server
docker-compose up -d

# Stop server
docker-compose stop

# Restart server
docker-compose restart

# View logs
docker-compose logs -f

# Access server console
docker-compose exec hytale-server bash
```

### Monitoring

```bash
# Check server health
docker inspect --format='{{.State.Health.Status}}' hytale-server

# Monitor resource usage
docker stats hytale-server
```

## Next Steps

- [Configuration Reference](Configuration-Reference) - Learn about all configuration options
- [Server Management](Server-Management) - Day-to-day server operations
- [Backup and Recovery](Backup-and-Recovery) - Protect your server data
- [Security Best Practices](Security-Best-Practices) - Secure your server

## Troubleshooting

If you encounter issues, check the [Troubleshooting](Troubleshooting) guide or [open an issue](https://github.com/crashtechie/hytale-server/issues).

## Getting Help

- 📧 Email: dsmith.techie+hytale-server@gmail.com
- 🐛 [Report Issues](https://github.com/crashtechie/hytale-server/issues)
- 💬 [Discussions](https://github.com/crashtechie/hytale-server/discussions)
