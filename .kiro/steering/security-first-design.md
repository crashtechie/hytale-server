---
description: Security-first design principles for container security, secrets management, and runtime protection
inclusion: auto
---

# Security-First Design Principles

## Container Security

### Base Image Security
- Use official Ubuntu 24.04 base image with verified signatures
- Pin specific image versions (avoid `latest` tag)
- Regularly update base images for security patches
- Scan images for vulnerabilities before deployment

### Least Privilege Principle
- Run containers as non-root user whenever possible
- Create dedicated service user for Hytale server process
- Use `USER` directive in Dockerfile to drop privileges
- Limit container capabilities with `--cap-drop=ALL` and add only required capabilities

### File System Security
- Mount volumes as read-only where possible
- Use specific volume mounts instead of binding entire directories
- Set appropriate file permissions (avoid 777)
- Separate configuration, data, and logs into distinct volumes

### Network Security
- Expose only necessary ports
- Use Docker networks to isolate containers
- Implement firewall rules for exposed services
- Consider using reverse proxy for external access

## Secrets Management

### Environment Variables
- Never hardcode secrets in Dockerfile or docker-compose.yml
- Use Docker secrets or external secret management
- Use `.env` files for local development (excluded from git)
- Validate all environment variables at runtime

### Sensitive Data
- Store passwords, API keys, and tokens securely
- Use Docker secrets for production deployments
- Rotate credentials regularly
- Audit access to sensitive configuration

## Code Security

### Dependency Management
- Pin all dependency versions explicitly
- Regularly audit dependencies for vulnerabilities
- Use minimal dependencies to reduce attack surface
- Verify checksums/signatures of downloaded packages

### Input Validation
- Validate all user inputs and configuration values
- Sanitize file paths to prevent directory traversal
- Implement proper error handling without exposing internals
- Use parameterized commands to prevent injection attacks

## Runtime Security

### Resource Limits
- Set memory limits to prevent DoS
- Set CPU limits for fair resource allocation
- Implement disk quota for persistent volumes
- Monitor resource usage and set alerts

### Logging and Monitoring
- Log security-relevant events
- Implement centralized logging
- Monitor for suspicious activities
- Retain logs for audit purposes

### Updates and Patching
- Establish regular update schedule
- Test updates in staging before production
- Implement automated security scanning in CI/CD
- Have rollback procedures ready

## Compliance and Auditing

### Documentation
- Document all security decisions
- Maintain security changelog
- Document incident response procedures
- Keep architecture diagrams updated

### Access Control
- Implement principle of least privilege for all access
- Use SSH keys instead of passwords
- Implement multi-factor authentication where possible
- Regularly review and revoke unnecessary access
