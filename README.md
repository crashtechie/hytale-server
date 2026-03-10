# Hytale Server Docker

A Docker container for running a Hytale game server on Ubuntu 24.04 with security-first design principles.

## Overview

This project provides a production-ready Docker container for hosting Hytale game servers. Built on Ubuntu 24.04 LTS, it follows IT software development best practices with emphasis on security, performance, and maintainability.

## Features

- Ubuntu 24.04 LTS base image
- Security-hardened container (non-root user, minimal privileges)
- Automated health checks
- Persistent data volumes for worlds, configs, and logs
- Automated backup system
- Resource limits and monitoring
- Easy configuration via environment variables
- Docker Compose support

## Prerequisites

- Docker Engine 20.10 or later
- Docker Compose 2.0 or later
- 4GB RAM minimum (8GB recommended)
- 10GB disk space minimum

## Quick Start

1. Clone the repository:
```bash
git clone <repository-url>
cd hytale-server
```

2. Copy the environment template:
```bash
cp .env.example .env
```

3. Edit `.env` with your server configuration:
```bash
nano .env
```

4. Build and start the server:
```bash
docker-compose up -d
```

5. View logs:
```bash
docker-compose logs -f
```

## Configuration

### Environment Variables

Key configuration options in `.env`:

| Variable | Default | Description |
|----------|---------|-------------|
| `SERVER_NAME` | My Hytale Server | Server display name |
| `SERVER_PORT` | 40000 | Server port (TCP/UDP) |
| `MAX_PLAYERS` | 20 | Maximum concurrent players |
| `MIN_MEMORY` | 2G | Minimum JVM heap size |
| `MAX_MEMORY` | 4G | Maximum JVM heap size |
| `DIFFICULTY` | normal | Game difficulty |
| `ENABLE_BACKUPS` | true | Enable automated backups |

See `.env.example` for complete configuration options.

### Volume Mounts

- `./config` - Server configuration files (read-only)
- `./data` - World data and player data (persistent)
- `./logs` - Server logs (persistent)
- `./backups` - Automated backups (persistent)

## Management

### Start Server
```bash
docker-compose up -d
```

### Stop Server
```bash
docker-compose stop
```

### Restart Server
```bash
docker-compose restart
```

### View Logs
```bash
docker-compose logs -f
```

### Access Server Console
```bash
docker-compose exec hytale-server bash
```

### Manual Backup
```bash
docker-compose exec hytale-server ./scripts/backup.sh
```

## Building from Source

```bash
docker build -t hytale-server:latest .
```

With build arguments:
```bash
docker build \
  --build-arg VERSION=1.0.0 \
  --build-arg BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ') \
  -t hytale-server:1.0.0 .
```

## Security

This project implements security-first design:

- Runs as non-root user
- Minimal container capabilities
- Read-only root filesystem where possible
- No hardcoded secrets
- Regular security updates
- Vulnerability scanning in CI/CD

See `.kiro/steering/security-first-design.md` for detailed security guidelines.

## Monitoring

The container includes health checks that verify:
- Server process is running
- Server port is accessible
- Server is responding to requests

Monitor container health:
```bash
docker inspect --format='{{.State.Health.Status}}' hytale-server
```

## Backup and Recovery

### Automated Backups

Backups run automatically based on `BACKUP_INTERVAL` setting (default: 24h). Backups are stored in the `./backups` volume and retained for 7 days by default.

### Manual Restore

```bash
# Stop the server
docker-compose stop

# Extract backup
tar -xzf backups/backup_YYYYMMDD_HHMMSS.tar.gz -C data/

# Start the server
docker-compose up -d
```

## Troubleshooting

### Server won't start
- Check logs: `docker-compose logs`
- Verify environment variables in `.env`
- Ensure ports are not already in use
- Check disk space availability

### Connection issues
- Verify firewall rules allow traffic on server port
- Check Docker network configuration
- Ensure port mapping is correct in docker-compose.yml

### Performance issues
- Increase memory allocation in `.env`
- Check resource limits in docker-compose.yml
- Monitor container resources: `docker stats hytale-server`

## Development

### Project Structure
```
.
├── .kiro/steering/          # Development guidelines
├── config/                  # Server configuration
├── scripts/                 # Management scripts
├── Dockerfile              # Container definition
├── docker-compose.yml      # Compose configuration
├── .env.example            # Configuration template
└── README.md               # This file
```

### Contributing

We welcome contributions! 

1. Review [feature documentation](docs/features/) for planned features
2. Check [existing issues](https://github.com/crashtechie/hytale-server/issues) or [create a new one](https://github.com/crashtechie/hytale-server/issues/new/choose)
3. Fork the repository
4. Create a feature branch: `git checkout -b feature/your-feature`
5. Make your changes following the coding standards
6. Test thoroughly
7. Submit a pull request

See `.kiro/steering/development-workflow.md` for detailed guidelines, [docs/ISSUE_MANAGEMENT.md](docs/ISSUE_MANAGEMENT.md) for our issue workflow, and [docs/features/](docs/features/) for feature specifications.

## Versioning

This project uses [Semantic Versioning](https://semver.org/):
- MAJOR version for incompatible changes
- MINOR version for new functionality
- PATCH version for bug fixes

See [CHANGELOG.md](CHANGELOG.md) for version history and [docs/ROADMAP.md](docs/ROADMAP.md) for future plans.
- MINOR version for new functionality
- PATCH version for bug fixes

## References

- [Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)
- [Docker Best Practices](https://docs.docker.com/build/building/best-practices/)
- [Docker Compose Reference](https://docs.docker.com/reference/compose-file/)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For issues, questions, or contributions:
- 📧 Email: dsmith.techie+hytale-server@gmail.com
- 🐛 [Report a Bug](https://github.com/crashtechie/hytale-server/issues/new/choose)
- 💡 [Request a Feature](https://github.com/crashtechie/hytale-server/issues/new/choose)
- 💬 [Discussions](https://github.com/crashtechie/hytale-server/discussions)
- 📋 [View All Issues](https://github.com/crashtechie/hytale-server/issues)

## Acknowledgments

- Hytale team for the game server
- [InDifferentBroccoli](https://github.com/indifferentbroccoli/hytale-server-docker) for inspiration
- Docker community for best practices

---

**Note**: This is an unofficial community project and is not affiliated with or endorsed by Hypixel Studios.
