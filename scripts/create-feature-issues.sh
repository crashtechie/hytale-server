#!/bin/bash
#
# Create GitHub Issues from Feature Documentation
#
# This script creates GitHub issues for features documented in the
# docs/features/ directory. It reads feature specifications and creates
# corresponding issues with appropriate labels, milestones, and content.
#
# Usage:
#   ./scripts/create-feature-issues.sh [options]
#
# Options:
#   --version VERSION    Create issues for specific version (e.g., v0.4.0)
#   --dry-run           Show what would be created without creating issues
#   --help              Show this help message
#
# Examples:
#   ./scripts/create-feature-issues.sh --version v0.4.0
#   ./scripts/create-feature-issues.sh --version v0.4.0 --dry-run
#

set -e

# Configuration
REPO="crashtechie/hytale-server"
FEATURES_DIR="docs/features"
DRY_RUN=false
VERSION=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Show help
show_help() {
    grep '^#' "$0" | grep -v '#!/bin/bash' | sed 's/^# \?//'
    exit 0
}

# Parse command line arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --version)
                VERSION="$2"
                shift 2
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --help)
                show_help
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                ;;
        esac
    done
}

# Check prerequisites
check_prerequisites() {
    print_info "Checking prerequisites..."
    
    # Check if gh is installed
    if ! command -v gh &> /dev/null; then
        print_error "GitHub CLI (gh) is not installed"
        print_info "Install from: https://cli.github.com/"
        exit 1
    fi
    
    # Check if gh is authenticated
    if ! gh auth status &> /dev/null; then
        print_error "GitHub CLI is not authenticated"
        print_info "Run: gh auth login"
        exit 1
    fi
    
    # Check if features directory exists
    if [ ! -d "$FEATURES_DIR" ]; then
        print_error "Features directory not found: $FEATURES_DIR"
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Create issue for v0.4.0 features
create_v040_issues() {
    local version="v0.4.0"
    local milestone="Core Infrastructure"
    
    print_info "Creating issues for $version..."
    
    # Feature 1: Base Dockerfile
    create_issue \
        "[$version] Implement Base Dockerfile with Ubuntu 24.04" \
        "enhancement,component:docker,priority:critical,effort:small" \
        "$milestone" \
        "## Feature Description

Create a base Dockerfile using Ubuntu 24.04 LTS as the foundation for the Hytale server container.

## Problem Statement

The project needs a base Docker image that provides a stable, secure, and well-supported foundation for running the Hytale server.

## Proposed Solution

Create a Dockerfile using Ubuntu 24.04 LTS as the base image with:
- Official Ubuntu 24.04 LTS base image
- Minimal package installation
- Security updates applied
- Required dependencies for Hytale server
- Proper layer caching optimization

## Implementation Details

\`\`\`dockerfile
FROM ubuntu:24.04

# Install required packages
RUN apt-get update && apt-get install -y \\
    openjdk-21-jre-headless \\
    curl \\
    wget \\
    && rm -rf /var/lib/apt/lists/*
\`\`\`

## Acceptance Criteria

- [ ] Dockerfile builds successfully
- [ ] Uses Ubuntu 24.04 LTS base image
- [ ] Includes only necessary packages
- [ ] Security updates applied
- [ ] Build completes in under 5 minutes
- [ ] Image size optimized (< 500MB)

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md
- Steering: .kiro/steering/docker-best-practices.md"
    
    # Feature 2: Multi-stage Build
    create_issue \
        "[$version] Implement Multi-stage Build Optimization" \
        "enhancement,component:docker,priority:high,effort:medium,performance" \
        "$milestone" \
        "## Feature Description

Implement multi-stage Docker build to reduce final image size and improve security.

## Problem Statement

Docker images can become bloated with build tools and temporary files that aren't needed in the final runtime image, leading to larger image sizes and increased attack surface.

## Proposed Solution

Implement multi-stage Docker build to:
- Separate build dependencies from runtime dependencies
- Reduce final image size
- Improve build caching
- Minimize attack surface

## Implementation Details

- Stage 1: Build stage with all build tools
- Stage 2: Runtime stage with only necessary files
- Copy only required artifacts between stages
- Optimize layer caching

## Acceptance Criteria

- [ ] Multi-stage build implemented
- [ ] Final image size reduced by at least 30%
- [ ] Build tools not present in final image
- [ ] Build cache works efficiently
- [ ] Documentation updated with build process

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md
- Steering: .kiro/steering/docker-best-practices.md"
    
    # Feature 3: Non-root User
    create_issue \
        "[$version] Configure Non-root User Execution" \
        "enhancement,component:docker,priority:critical,effort:small,security" \
        "$milestone" \
        "## Feature Description

Configure the container to run as a non-root user following security best practices.

## Problem Statement

Running containers as root poses significant security risks. The container should run with minimal privileges following the principle of least privilege.

## Proposed Solution

Configure the container to run as a non-root user:
- Create dedicated user for Hytale server
- Set appropriate file permissions
- Configure user in Dockerfile
- Ensure server can write to necessary directories

## Implementation Details

\`\`\`dockerfile
RUN useradd -r -u 1000 -m -s /bin/bash hytale
USER hytale
WORKDIR /home/hytale
\`\`\`

## Acceptance Criteria

- [ ] Container runs as non-root user
- [ ] User has UID 1000 for compatibility
- [ ] Proper file permissions set
- [ ] Server can write to data directories
- [ ] No privilege escalation possible
- [ ] Security scan passes

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md
- Steering: .kiro/steering/security-first-design.md"
    
    # Feature 4: Health Check
    create_issue \
        "[$version] Implement Docker Health Check" \
        "enhancement,component:docker,priority:high,effort:medium,component:monitoring" \
        "$milestone" \
        "## Feature Description

Implement Docker HEALTHCHECK instruction to enable container health monitoring.

## Problem Statement

Docker and orchestration systems need a way to determine if the container is healthy and the server is running properly.

## Proposed Solution

Implement Docker HEALTHCHECK instruction:
- Check if server process is running
- Verify server is responding
- Set appropriate intervals and timeouts
- Provide meaningful health status

## Implementation Details

\`\`\`dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \\
  CMD curl -f http://localhost:8080/health || exit 1
\`\`\`

## Acceptance Criteria

- [ ] HEALTHCHECK instruction added to Dockerfile
- [ ] Health check script created
- [ ] Appropriate intervals configured
- [ ] Start period accounts for server startup time
- [ ] Health status accurately reflects server state
- [ ] Documentation includes health check details

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 5: Docker Compose
    create_issue \
        "[$version] Create Docker Compose Configuration" \
        "enhancement,component:docker,priority:high,effort:medium" \
        "$milestone" \
        "## Feature Description

Create a docker-compose.yml file for easy deployment and management of the Hytale server.

## Problem Statement

Users need a simple way to deploy and manage the Hytale server container with proper configuration, networking, and volume management.

## Proposed Solution

Create a docker-compose.yml file that:
- Defines the Hytale server service
- Configures environment variables
- Sets up volume mounts
- Configures networking
- Includes restart policies
- Provides easy deployment

## Acceptance Criteria

- [ ] docker-compose.yml created
- [ ] Service configuration complete
- [ ] Environment variables documented
- [ ] Volume mounts configured
- [ ] Port mappings defined
- [ ] Restart policy set
- [ ] Works with \`docker compose up\`

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 6: Volume Management
    create_issue \
        "[$version] Implement Volume Management for Data Persistence" \
        "enhancement,component:docker,priority:critical,effort:small" \
        "$milestone" \
        "## Feature Description

Implement proper volume management to ensure server data persists across container restarts.

## Problem Statement

Server data (worlds, configurations, player data) must persist across container restarts and updates.

## Proposed Solution

Implement proper volume management:
- Define VOLUME instructions in Dockerfile
- Document volume mount points
- Separate data from container
- Ensure proper permissions
- Support both bind mounts and named volumes

## Volume Structure

- \`/home/hytale/data\` - World data and player information
- \`/home/hytale/config\` - Server configuration files
- \`/home/hytale/logs\` - Server logs

## Acceptance Criteria

- [ ] VOLUME instructions added
- [ ] Volume mount points documented
- [ ] Data persists across container restarts
- [ ] Proper permissions on volumes
- [ ] Backup-friendly structure
- [ ] Migration guide provided

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 7: Network Configuration
    create_issue \
        "[$version] Configure Container Networking" \
        "enhancement,component:docker,priority:medium,effort:small" \
        "$milestone" \
        "## Feature Description

Configure proper networking to allow players to connect while maintaining security.

## Problem Statement

The container needs proper network configuration to allow players to connect while maintaining security.

## Proposed Solution

Configure networking:
- Expose necessary ports
- Document port mappings
- Support custom port configuration
- Configure for bridge networking
- Prepare for future overlay networking

## Acceptance Criteria

- [ ] Required ports exposed
- [ ] Port documentation complete
- [ ] Custom ports supported via environment variables
- [ ] Network security considered
- [ ] Works with default Docker bridge network
- [ ] Compatible with custom networks

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 8: Resource Limits
    create_issue \
        "[$version] Implement Resource Limits and Constraints" \
        "enhancement,component:docker,priority:high,effort:small,performance" \
        "$milestone" \
        "## Feature Description

Implement resource constraints to prevent excessive resource consumption.

## Problem Statement

Without resource limits, the container could consume excessive system resources, affecting host stability and other services.

## Proposed Solution

Implement resource constraints:
- Memory limits
- CPU limits
- Disk I/O limits
- Configurable via Docker Compose
- Documented recommendations

## Acceptance Criteria

- [ ] Resource limits configured in docker-compose.yml
- [ ] Memory limits set appropriately
- [ ] CPU limits configured
- [ ] Recommendations documented
- [ ] Limits are configurable
- [ ] Performance tested with limits

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"
}

# Create issue for v0.5.0 features
create_v050_issues() {
    local version="v0.5.0"
    local milestone="Core Infrastructure"
    
    print_info "Creating issues for $version..."
    
    # Feature 1: Server Installation
    create_issue \
        "[$version] Implement Hytale Server Installation and Setup" \
        "enhancement,component:server,priority:critical,effort:large" \
        "$milestone" \
        "## Feature Description

Implement automated Hytale server installation and setup within the Docker container.

## Problem Statement

The Docker container needs to download, install, and configure the Hytale server software in an automated and reproducible way.

## Proposed Solution

Implement automated server installation:
- Download Hytale server from official sources
- Verify download integrity (checksums)
- Install to appropriate directory
- Handle version management
- Support offline installation for air-gapped environments

## Acceptance Criteria

- [ ] Server downloads automatically during build
- [ ] Checksum verification implemented
- [ ] Version pinning supported
- [ ] Offline installation supported
- [ ] Installation script is idempotent
- [ ] Error handling for failed downloads
- [ ] Documentation includes version management

## Dependencies

- Issue: [$version] Implement Base Dockerfile with Ubuntu 24.04

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 2: Configuration Management
    create_issue \
        "[$version] Implement Server Configuration Management" \
        "enhancement,component:server,priority:critical,effort:large" \
        "$milestone" \
        "## Feature Description

Implement flexible configuration management system for the Hytale server.

## Problem Statement

Users need a flexible way to configure the Hytale server without modifying the container image, supporting both simple and advanced configurations.

## Proposed Solution

Implement configuration management system:
- Template-based configuration files
- Environment variable substitution
- Configuration validation
- Default configurations provided
- Support for custom configurations

## Configuration Files

- \`server.properties\` - Main server configuration
- \`world.properties\` - World generation settings
- \`permissions.yml\` - Player permissions
- \`whitelist.json\` - Whitelisted players

## Acceptance Criteria

- [ ] Configuration templates created
- [ ] Environment variable substitution works
- [ ] Configuration validation implemented
- [ ] Default configurations provided
- [ ] Custom configurations supported
- [ ] Configuration documentation complete
- [ ] Examples provided for common scenarios

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 3: Environment Variables
    create_issue \
        "[$version] Implement Environment Variable Integration" \
        "enhancement,component:server,priority:high,effort:medium" \
        "$milestone" \
        "## Feature Description

Map environment variables to server configuration following 12-factor app methodology.

## Problem Statement

Users need a simple way to configure the server using environment variables following the 12-factor app methodology.

## Proposed Solution

Map environment variables to server configuration:
- Define standard environment variables
- Map to server configuration options
- Provide sensible defaults
- Document all variables
- Support advanced configuration via files

## Key Environment Variables

- SERVER_NAME, MAX_PLAYERS, SERVER_PORT
- MEMORY_MIN, MEMORY_MAX, JVM_OPTS
- WORLD_NAME, WORLD_SEED
- ENABLE_WHITELIST, ONLINE_MODE

## Acceptance Criteria

- [ ] All major settings configurable via env vars
- [ ] Environment variables documented
- [ ] Defaults provided for all variables
- [ ] Validation for environment variables
- [ ] .env.example updated
- [ ] Type checking implemented

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 4: Startup Scripts
    create_issue \
        "[$version] Create Server Startup Scripts" \
        "enhancement,component:server,priority:critical,effort:medium" \
        "$milestone" \
        "## Feature Description

Create robust startup script for server initialization and process management.

## Problem Statement

The server needs a robust startup script that handles initialization, configuration, and proper process management.

## Proposed Solution

Create comprehensive startup script:
- Pre-flight checks (disk space, memory, etc.)
- Configuration generation
- JVM optimization
- Process management
- Signal handling
- Logging setup

## Acceptance Criteria

- [ ] Startup script created and tested
- [ ] Pre-flight checks implemented
- [ ] Configuration generation works
- [ ] JVM settings optimized
- [ ] Process runs as PID 1 or via init system
- [ ] Error handling comprehensive
- [ ] Startup time < 60 seconds

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 5: Graceful Shutdown
    create_issue \
        "[$version] Implement Graceful Shutdown Handling" \
        "enhancement,component:server,priority:high,effort:medium" \
        "$milestone" \
        "## Feature Description

Implement graceful shutdown to prevent data corruption and ensure proper data saving.

## Problem Statement

The server must shut down gracefully to prevent data corruption and ensure all player data is saved properly.

## Proposed Solution

Implement graceful shutdown:
- Trap SIGTERM signal
- Notify players of shutdown
- Save all data
- Wait for save completion
- Clean shutdown within timeout
- Handle forced shutdown (SIGKILL)

## Acceptance Criteria

- [ ] SIGTERM handled properly
- [ ] Players notified before shutdown
- [ ] All data saved before exit
- [ ] Shutdown completes within 90 seconds
- [ ] No data corruption on shutdown
- [ ] Forced shutdown handled gracefully
- [ ] Shutdown process logged

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 6: Log Management
    create_issue \
        "[$version] Implement Log Management System" \
        "enhancement,component:server,priority:high,effort:medium,component:monitoring" \
        "$milestone" \
        "## Feature Description

Implement comprehensive log management for debugging and monitoring.

## Problem Statement

Server logs need to be properly managed, rotated, and accessible for debugging and monitoring purposes.

## Proposed Solution

Implement log management:
- Structured logging format
- Log rotation
- Separate log streams (stdout/stderr)
- Log levels configuration
- Persistent log storage
- Docker logging driver compatibility

## Log Structure

- \`/logs/server.log\` - Main server log
- \`/logs/error.log\` - Error log
- \`/logs/access.log\` - Player connections
- \`/logs/chat.log\` - Chat messages

## Acceptance Criteria

- [ ] Logs written to stdout/stderr
- [ ] Logs persisted to volume
- [ ] Log rotation implemented
- [ ] Log levels configurable
- [ ] Structured logging format
- [ ] Compatible with Docker logging drivers
- [ ] Log documentation complete

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
    
    # Feature 7: Testing Framework
    create_issue \
        "[$version] Create Initial Testing Framework" \
        "enhancement,component:ci-cd,priority:medium,effort:large" \
        "$milestone" \
        "## Feature Description

Create automated testing framework for container and server integration.

## Problem Statement

The project needs automated testing to ensure the container and server integration work correctly across different configurations.

## Proposed Solution

Create testing framework:
- Container build tests
- Server startup tests
- Configuration tests
- Integration tests
- Performance tests
- Security tests

## Test Categories

- Build tests (image builds, size checks)
- Startup tests (server starts, health checks)
- Configuration tests (env vars, config files)
- Integration tests (end-to-end scenarios)

## Acceptance Criteria

- [ ] Test framework implemented
- [ ] Build tests created
- [ ] Startup tests created
- [ ] Configuration tests created
- [ ] Tests run in CI/CD
- [ ] Test documentation complete
- [ ] Test coverage > 70%

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"
}

# Get milestone number by title
get_milestone_number() {
    local milestone_title="$1"
    gh api "repos/$REPO/milestones" --jq ".[] | select(.title == \"$milestone_title\") | .number" 2>/dev/null || echo ""
}

# Create milestone if it doesn't exist using API
ensure_milestone() {
    local milestone_title="$1"
    local milestone_desc="$2"
    local due_date="$3"
    
    local milestone_num=$(get_milestone_number "$milestone_title")
    
    if [ -z "$milestone_num" ]; then
        print_info "Creating milestone: $milestone_title"
        
        local payload="{\"title\":\"$milestone_title\",\"description\":\"$milestone_desc\""
        if [ -n "$due_date" ]; then
            payload="$payload,\"due_on\":\"$due_date\""
        fi
        payload="$payload}"
        
        milestone_num=$(gh api "repos/$REPO/milestones" -X POST --input - <<< "$payload" --jq '.number' 2>/dev/null)
        
        if [ -n "$milestone_num" ]; then
            print_success "Created milestone: $milestone_title (#$milestone_num)"
        else
            print_warning "Failed to create milestone: $milestone_title"
        fi
    fi
    
    echo "$milestone_num"
}

# Assign issue to milestone using API (workaround for gh cli limitation)
assign_milestone() {
    local issue_number="$1"
    local milestone_number="$2"
    
    if [ -n "$milestone_number" ]; then
        gh api "repos/$REPO/issues/$issue_number" \
            -X PATCH \
            -f milestone="$milestone_number" \
            > /dev/null 2>&1
    fi
}

# Create a single issue
create_issue() {
    local title="$1"
    local labels="$2"
    local milestone="$3"
    local body="$4"
    
    if [ "$DRY_RUN" = true ]; then
        print_info "Would create issue: $title"
        print_info "  Labels: $labels"
        print_info "  Milestone: $milestone"
        echo ""
        return
    fi
    
    print_info "Creating issue: $title"
    
    # Ensure milestone exists and get its number
    local milestone_num=""
    if [ -n "$milestone" ]; then
        milestone_num=$(get_milestone_number "$milestone")
        if [ -z "$milestone_num" ]; then
            # Create milestone based on name
            case "$milestone" in
                "Core Infrastructure")
                    milestone_num=$(ensure_milestone "Core Infrastructure" "Essential Docker setup and server integration" "2026-06-30T00:00:00Z")
                    ;;
                "Operations & Monitoring")
                    milestone_num=$(ensure_milestone "Operations & Monitoring" "Logging, monitoring, and operational tools" "2026-09-30T00:00:00Z")
                    ;;
                "Security Hardening")
                    milestone_num=$(ensure_milestone "Security Hardening" "Security enhancements and hardening" "2026-09-30T00:00:00Z")
                    ;;
                *)
                    print_warning "Unknown milestone: $milestone"
                    ;;
            esac
        fi
    fi
    
    # Create the issue without milestone first (gh cli limitation)
    local issue_url
    issue_url=$(gh issue create \
        --repo "$REPO" \
        --title "$title" \
        --body "$body" \
        --label "$labels" 2>&1)
    
    if [[ "$issue_url" =~ https://github.com/.*issues/([0-9]+) ]]; then
        local issue_number="${BASH_REMATCH[1]}"
        print_success "Created: $title (#$issue_number)"
        
        # Assign milestone using API if we have one
        if [ -n "$milestone_num" ]; then
            assign_milestone "$issue_number" "$milestone_num"
            print_info "  Assigned to milestone: $milestone"
        fi
    else
        print_error "Failed to create: $title"
        print_error "  Error: $issue_url"
    fi
}

# Main function
main() {
    parse_args "$@"
    
    if [ "$DRY_RUN" = true ]; then
        print_warning "DRY RUN MODE - No issues will be created"
        echo ""
    fi
    
    check_prerequisites
    echo ""
    
    if [ -z "$VERSION" ]; then
        print_error "Version is required. Use --version v0.4.0 or --version v0.5.0"
        exit 1
    fi
    
    case "$VERSION" in
        v0.4.0)
            create_v040_issues
            ;;
        v0.5.0)
            create_v050_issues
            ;;
        *)
            print_error "Unknown version: $VERSION"
            print_info "Supported versions: v0.4.0, v0.5.0"
            exit 1
            ;;
    esac
    
    echo ""
    if [ "$DRY_RUN" = true ]; then
        print_success "Dry run completed"
        print_info "Run without --dry-run to create issues"
    else
        print_success "Issues created successfully"
        print_info "View issues: https://github.com/$REPO/issues"
    fi
}

main "$@"
