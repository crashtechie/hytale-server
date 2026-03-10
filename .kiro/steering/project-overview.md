---
description: Project scope, boundaries, and reference documentation for the Hytale server Docker project
inclusion: auto
---

# Hytale Game Server Docker Project

## Project Scope
This project develops a Docker container based on Ubuntu 24.04 that runs a Hytale game server. All development work must remain within the project directory: `~/Documents/projects/hytale-server/`

## Project Boundaries
- **RESTRICTED**: All file operations, code generation, and modifications must occur within `~/Documents/projects/hytale-server/`
- **FORBIDDEN**: Do not access, modify, or reference files outside this directory
- **VALIDATION**: Always verify file paths are relative to the project root before any write operations

## Reference Documentation
The project follows guidance from:
- Hytale Server Manual (official server documentation)
- Docker Compose and Dockerfile references
- Docker best practices
- Security-first design principles
- Semantic versioning (SemVer 2.0.0)
- CI/CD best practices
- GitHub repository best practices

## Key Project Files
- `hytale-server-setupguide.md` - Primary reference document with all external links
- `.dockerignore` - Docker build exclusions
- `.gitignore` - Version control exclusions

## Development Philosophy
1. Security-first design in all implementations
2. Follow IT software development best practices
3. Maintain minimal, efficient Docker images
4. Implement proper CI/CD pipelines
5. Use semantic versioning for releases
