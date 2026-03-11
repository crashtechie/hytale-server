#!/usr/bin/env python3
"""
Create GitHub issues for v0.5.0
"""

import subprocess
import time

REPO = "crashtechie/hytale-server"
MILESTONE = "1"

v050_issues = [
    {
        "title": "[v0.5.0] Implement Hytale Server Installation and Setup",
        "labels": "enhancement,component:server,priority:critical,effort:large",
        "body": """## Feature Description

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

- Issue: [v0.4.0] Implement Base Dockerfile with Ubuntu 24.04

## Related Documentation

- Feature Doc: docs/features/v0.5.0-server-integration.md
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Implement Server Configuration Management",
        "labels": "enhancement,component:server,priority:critical,effort:large",
        "body": """## Feature Description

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

- `server.properties` - Main server configuration
- `world.properties` - World generation settings
- `permissions.yml` - Player permissions
- `whitelist.json` - Whitelisted players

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Implement Environment Variable Integration",
        "labels": "enhancement,component:server,priority:high,effort:medium",
        "body": """## Feature Description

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Create Server Startup Scripts",
        "labels": "enhancement,component:server,priority:critical,effort:medium",
        "body": """## Feature Description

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Implement Graceful Shutdown Handling",
        "labels": "enhancement,component:server,priority:high,effort:medium",
        "body": """## Feature Description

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Implement Log Management System",
        "labels": "enhancement,component:server,priority:high,effort:medium",
        "body": """## Feature Description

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

- `/logs/server.log` - Main server log
- `/logs/error.log` - Error log
- `/logs/access.log` - Player connections
- `/logs/chat.log` - Chat messages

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.5.0] Create Initial Testing Framework",
        "labels": "enhancement,component:ci-cd,priority:medium,effort:large",
        "body": """## Feature Description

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
- Roadmap: docs/ROADMAP.md"""
    },
]

def create_issue(title, labels, body):
    """Create a GitHub issue and assign milestone"""
    print(f"Creating: {title}")
    
    # Create issue
    cmd = [
        "gh", "issue", "create",
        "--repo", REPO,
        "--title", title,
        "--label", labels,
        "--body", body
    ]
    
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, check=True)
        issue_url = result.stdout.strip()
        
        # Extract issue number
        issue_num = issue_url.split("/")[-1]
        print(f"  ✓ Created #{issue_num}")
        
        # Assign milestone
        subprocess.run([
            "gh", "api", f"repos/{REPO}/issues/{issue_num}",
            "-X", "PATCH",
            "-f", f"milestone={MILESTONE}"
        ], capture_output=True, check=True)
        print(f"  ✓ Assigned to milestone")
        
        return issue_num
    except subprocess.CalledProcessError as e:
        print(f"  ✗ Failed: {e.stderr}")
        return None

def main():
    print("Creating v0.5.0 issues...")
    print()
    
    created = []
    for issue in v050_issues:
        issue_num = create_issue(issue["title"], issue["labels"], issue["body"])
        if issue_num:
            created.append(issue_num)
        time.sleep(1)  # Rate limiting
        print()
    
    print(f"\n✓ Created {len(created)} issues: {', '.join(f'#{n}' for n in created)}")
    print(f"\nView issues: https://github.com/{REPO}/issues")

if __name__ == "__main__":
    main()
