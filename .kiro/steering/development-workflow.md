---
description: Development workflow standards including version control, CI/CD, testing, and release processes
inclusion: auto
---

# Development Workflow Standards

## Version Control

### Git Workflow
- Use feature branches for all development work
- Branch naming: `feature/`, `bugfix/`, `hotfix/`, `release/`
- Keep commits atomic and focused
- Write clear, descriptive commit messages

### Commit Message Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

Example:
```
feat(docker): add health check for server container

Implement HTTP health check endpoint that verifies server is
responding to requests. Includes 60s start period for initialization.

Closes #123
```

### Branch Protection
- Require pull request reviews before merging
- Enforce status checks (CI/CD must pass)
- Require up-to-date branches before merge
- Protect main/master branch from direct pushes

## Semantic Versioning

### Version Format: MAJOR.MINOR.PATCH

- **MAJOR**: Incompatible API changes or breaking changes
- **MINOR**: New functionality in backward-compatible manner
- **PATCH**: Backward-compatible bug fixes

### Pre-release Versions
- Alpha: `1.0.0-alpha.1`
- Beta: `1.0.0-beta.1`
- Release Candidate: `1.0.0-rc.1`

### Version Tagging
```bash
# Tag release
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

### Docker Image Tagging
- Tag with semantic version: `hytale-server:1.0.0`
- Tag with major version: `hytale-server:1`
- Tag with major.minor: `hytale-server:1.0`
- Tag latest stable: `hytale-server:latest`
- Never use `latest` in production

## Code Review Standards

### Review Checklist
- [ ] Code follows project style guidelines
- [ ] Security best practices implemented
- [ ] Tests added/updated for changes
- [ ] Documentation updated
- [ ] No hardcoded secrets or credentials
- [ ] Error handling implemented properly
- [ ] Resource limits configured
- [ ] Logging added for important operations

### Review Process
1. Self-review before requesting review
2. Ensure CI/CD passes
3. Address all review comments
4. Obtain required approvals
5. Squash commits if needed
6. Merge using appropriate strategy

## Testing Strategy

### Test Levels
1. **Unit Tests**: Test individual components
2. **Integration Tests**: Test component interactions
3. **Container Tests**: Test Docker image functionality
4. **Security Tests**: Vulnerability scanning
5. **Performance Tests**: Load and stress testing

### Test Automation
- Run tests automatically on every commit
- Block merges if tests fail
- Maintain test coverage above 80%
- Test in environment matching production

### Docker Testing
```bash
# Build image
docker build -t hytale-server:test .

# Run container tests
docker run --rm hytale-server:test test

# Security scan
docker scan hytale-server:test

# Verify health check
docker inspect --format='{{.State.Health.Status}}' container_id
```

## Documentation Standards

### Required Documentation
- README.md with project overview and quick start
- CHANGELOG.md following Keep a Changelog format
- API documentation for exposed endpoints
- Configuration reference
- Deployment guide
- Troubleshooting guide

### Code Documentation
- Document all public APIs
- Explain complex logic with comments
- Keep comments up-to-date with code
- Use clear, descriptive names

### README Structure
```markdown
# Project Name

## Overview
Brief description

## Prerequisites
Required software and versions

## Quick Start
Step-by-step setup instructions

## Configuration
Environment variables and options

## Usage
Common commands and examples

## Development
How to contribute

## License
License information
```

## Continuous Integration

### CI Pipeline Stages
1. **Lint**: Code style and syntax checking
2. **Build**: Compile and build Docker image
3. **Test**: Run automated test suite
4. **Scan**: Security vulnerability scanning
5. **Publish**: Push to container registry (on release)

### CI Configuration Requirements
- Run on every push and pull request
- Cache dependencies for faster builds
- Fail fast on errors
- Provide clear error messages
- Generate test coverage reports

## Continuous Deployment

### CD Pipeline Stages
1. **Staging Deployment**: Deploy to staging environment
2. **Smoke Tests**: Basic functionality verification
3. **Production Deployment**: Deploy to production
4. **Health Checks**: Verify deployment success
5. **Rollback**: Automatic rollback on failure

### Deployment Strategy
- Use blue-green or rolling deployments
- Implement health checks before routing traffic
- Maintain rollback capability
- Monitor deployments closely
- Document rollback procedures

## Environment Management

### Environment Separation
- **Development**: Local development environment
- **Staging**: Pre-production testing environment
- **Production**: Live production environment

### Environment Configuration
- Use environment-specific configuration files
- Never share credentials between environments
- Test in staging before production deployment
- Keep environments as similar as possible

### Configuration Management
```
.env.example          # Template with all variables
.env.development      # Development configuration
.env.staging          # Staging configuration
.env.production       # Production configuration (not in git)
```

## Release Process

### Release Checklist
1. [ ] Update version in all relevant files
2. [ ] Update CHANGELOG.md
3. [ ] Run full test suite
4. [ ] Build and test Docker image
5. [ ] Create git tag
6. [ ] Push tag to trigger release pipeline
7. [ ] Verify deployment to staging
8. [ ] Deploy to production
9. [ ] Create GitHub release with notes
10. [ ] Announce release

### Hotfix Process
1. Create hotfix branch from production tag
2. Implement fix with tests
3. Fast-track review process
4. Deploy to staging for verification
5. Deploy to production
6. Merge back to main branch
7. Update version and tag
