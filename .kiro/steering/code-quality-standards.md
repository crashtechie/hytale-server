---
description: Code quality standards covering clean code principles, shell scripting, error handling, and logging
inclusion: auto
---

# Code Quality Standards

## General Principles

### Clean Code
- Write self-documenting code with clear names
- Keep functions small and focused (single responsibility)
- Avoid deep nesting (max 3-4 levels)
- Use meaningful variable and function names
- Prefer composition over inheritance

### DRY (Don't Repeat Yourself)
- Extract repeated code into functions
- Use configuration files for repeated values
- Create reusable components and modules
- Maintain single source of truth

### KISS (Keep It Simple, Stupid)
- Choose simple solutions over complex ones
- Avoid premature optimization
- Write code for humans first, machines second
- Refactor complexity into simpler components

## Shell Script Standards

### Script Structure
```bash
#!/bin/bash
set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Script metadata
# Description: Brief description of script purpose
# Usage: script.sh [options] arguments
# Author: Your Name
# Version: 1.0.0

# Constants
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_FILE="/var/log/hytale-server.log"

# Functions
function log_info() {
    echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - $*" | tee -a "$LOG_FILE"
}

function log_error() {
    echo "[ERROR] $(date '+%Y-%m-%d %H:%M:%S') - $*" >&2 | tee -a "$LOG_FILE"
}

function cleanup() {
    # Cleanup operations
    log_info "Cleaning up..."
}

trap cleanup EXIT

# Main logic
function main() {
    log_info "Starting script..."
    # Implementation
}

main "$@"
```

### Shell Script Best Practices
- Always use `#!/bin/bash` shebang
- Set strict error handling: `set -euo pipefail`
- Quote all variables: `"$variable"`
- Use `readonly` for constants
- Implement proper error handling
- Add usage/help function
- Use functions for reusable code
- Validate all inputs
- Log important operations

### Variable Naming
```bash
# Constants: UPPER_CASE
readonly MAX_RETRIES=3

# Global variables: UPPER_CASE
GLOBAL_COUNTER=0

# Local variables: lower_case
local server_port=40000

# Environment variables: UPPER_CASE
export SERVER_NAME="Hytale Server"
```

## Configuration Management

### Configuration Files
- Use standard formats (YAML, JSON, TOML, ENV)
- Validate configuration at startup
- Provide sensible defaults
- Document all configuration options
- Separate secrets from configuration

### Environment Variables
```bash
# Good: With defaults and validation
SERVER_PORT="${SERVER_PORT:-40000}"
MAX_PLAYERS="${MAX_PLAYERS:-20}"

if [[ ! "$MAX_PLAYERS" =~ ^[0-9]+$ ]]; then
    log_error "MAX_PLAYERS must be a number"
    exit 1
fi
```

### Configuration Validation
```bash
function validate_config() {
    local required_vars=("SERVER_NAME" "SERVER_PORT")
    
    for var in "${required_vars[@]}"; do
        if [[ -z "${!var:-}" ]]; then
            log_error "Required variable $var is not set"
            return 1
        fi
    done
    
    return 0
}
```

## Error Handling

### Defensive Programming
```bash
# Check command existence
if ! command -v docker &> /dev/null; then
    log_error "Docker is not installed"
    exit 1
fi

# Check file existence
if [[ ! -f "$CONFIG_FILE" ]]; then
    log_error "Configuration file not found: $CONFIG_FILE"
    exit 1
fi

# Check directory permissions
if [[ ! -w "$DATA_DIR" ]]; then
    log_error "No write permission for: $DATA_DIR"
    exit 1
fi
```

### Exit Codes
```bash
# Standard exit codes
readonly EXIT_SUCCESS=0
readonly EXIT_GENERAL_ERROR=1
readonly EXIT_MISUSE=2
readonly EXIT_CONFIG_ERROR=3
readonly EXIT_PERMISSION_ERROR=4

# Usage
if [[ $# -lt 1 ]]; then
    log_error "Missing required argument"
    exit $EXIT_MISUSE
fi
```

## Logging Standards

### Log Levels
- **DEBUG**: Detailed diagnostic information
- **INFO**: General informational messages
- **WARN**: Warning messages for potentially harmful situations
- **ERROR**: Error events that might still allow continued execution
- **FATAL**: Severe errors causing premature termination

### Log Format
```bash
# Structured logging
function log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date -u '+%Y-%m-%dT%H:%M:%S.%3NZ')
    
    echo "{\"timestamp\":\"$timestamp\",\"level\":\"$level\",\"message\":\"$message\"}"
}

# Usage
log "INFO" "Server started successfully"
log "ERROR" "Failed to bind to port $SERVER_PORT"
```

### What to Log
- Application startup and shutdown
- Configuration loaded
- Important state changes
- Errors and exceptions
- Security-relevant events
- Performance metrics
- User actions (without sensitive data)

### What NOT to Log
- Passwords or secrets
- Personal identifiable information (PII)
- Credit card numbers
- Session tokens
- API keys

## Performance Considerations

### Resource Efficiency
- Minimize memory allocations
- Close file handles and connections
- Use appropriate data structures
- Avoid unnecessary loops
- Cache expensive operations

### Docker Performance
```dockerfile
# Use specific base image versions
FROM ubuntu:24.04

# Combine commands to reduce layers
RUN apt-get update && \
    apt-get install -y --no-install-recommends package && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Use .dockerignore to exclude unnecessary files
# Copy only what's needed
COPY --chown=user:group specific-file /destination/
```

## Security Standards

### Input Validation
```bash
# Validate numeric input
if [[ ! "$PORT" =~ ^[0-9]+$ ]]; then
    log_error "Invalid port number"
    exit 1
fi

# Validate string input
if [[ ! "$SERVER_NAME" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    log_error "Invalid server name"
    exit 1
fi

# Sanitize file paths
function sanitize_path() {
    local path="$1"
    # Remove .. and other dangerous patterns
    path="${path//..\/}"
    echo "$path"
}
```

### Secure Defaults
- Fail closed (deny by default)
- Minimum required permissions
- Disable unnecessary features
- Use secure protocols (HTTPS, SSH)
- Implement rate limiting

### Secrets Handling
```bash
# Never log secrets
log_info "Connecting to database at $DB_HOST"  # Good
log_info "Using password: $DB_PASSWORD"        # BAD!

# Use secure file permissions for secrets
chmod 600 /path/to/secret/file

# Clear secrets from memory when done
unset DB_PASSWORD
```

## Code Review Guidelines

### Self-Review Checklist
- [ ] Code follows project style guide
- [ ] All functions have clear purpose
- [ ] Error handling implemented
- [ ] Input validation added
- [ ] Logging added for important operations
- [ ] No hardcoded values (use configuration)
- [ ] No secrets in code
- [ ] Comments explain "why", not "what"
- [ ] Tests added/updated
- [ ] Documentation updated

### Reviewer Checklist
- [ ] Code is readable and maintainable
- [ ] Logic is correct and efficient
- [ ] Edge cases handled
- [ ] Security considerations addressed
- [ ] No code duplication
- [ ] Appropriate abstractions used
- [ ] Tests are comprehensive
- [ ] Documentation is clear

## Maintenance Standards

### Code Maintenance
- Refactor regularly to reduce technical debt
- Update dependencies for security patches
- Remove dead code and unused dependencies
- Keep documentation synchronized with code
- Monitor and fix deprecation warnings

### Deprecation Process
1. Mark feature as deprecated with clear message
2. Provide migration path to new feature
3. Set deprecation timeline (e.g., 6 months)
4. Log warnings when deprecated feature is used
5. Remove after deprecation period
6. Update all documentation
