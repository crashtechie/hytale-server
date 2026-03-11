#!/usr/bin/env python3
"""
Create remaining GitHub issues for v0.4.0 and v0.5.0
"""

import subprocess
import json
import time

REPO = "crashtechie/hytale-server"
MILESTONE = "1"

v040_issues = [
    {
        "title": "[v0.4.0] Implement Docker Health Check",
        "labels": "enhancement,component:docker,priority:high,effort:medium",
        "body": """## Feature Description

Implement Docker HEALTHCHECK instruction to enable container health monitoring.

## Problem Statement

Docker and orchestration systems need a way to determine if the container is healthy and the server is running properly.

## Proposed Solution

Implement Docker HEALTHCHECK instruction:
- Check if server process is running
- Verify server is responding
- Set appropriate intervals and timeouts
- Provide meaningful health status

## Acceptance Criteria

- [ ] HEALTHCHECK instruction added to Dockerfile
- [ ] Health check script created
- [ ] Appropriate intervals configured
- [ ] Start period accounts for server startup time
- [ ] Health status accurately reflects server state
- [ ] Documentation includes health check details

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.4.0] Create Docker Compose Configuration",
        "labels": "enhancement,component:docker,priority:high,effort:medium",
        "body": """## Feature Description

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
- [ ] Works with `docker compose up`

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.4.0] Implement Volume Management for Data Persistence",
        "labels": "enhancement,component:docker,priority:critical,effort:small",
        "body": """## Feature Description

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

- `/home/hytale/data` - World data and player information
- `/home/hytale/config` - Server configuration files
- `/home/hytale/logs` - Server logs

## Acceptance Criteria

- [ ] VOLUME instructions added
- [ ] Volume mount points documented
- [ ] Data persists across container restarts
- [ ] Proper permissions on volumes
- [ ] Backup-friendly structure
- [ ] Migration guide provided

## Related Documentation

- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.4.0] Configure Container Networking",
        "labels": "enhancement,component:docker,priority:medium,effort:small",
        "body": """## Feature Description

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
- Roadmap: docs/ROADMAP.md"""
    },
    {
        "title": "[v0.4.0] Implement Resource Limits and Constraints",
        "labels": "enhancement,component:docker,priority:high,effort:small,performance",
        "body": """## Feature Description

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
    print("Creating v0.4.0 issues...")
    print()
    
    created = []
    for issue in v040_issues:
        issue_num = create_issue(issue["title"], issue["labels"], issue["body"])
        if issue_num:
            created.append(issue_num)
        time.sleep(1)  # Rate limiting
        print()
    
    print(f"\n✓ Created {len(created)} issues: {', '.join(f'#{n}' for n in created)}")
    print(f"\nView issues: https://github.com/{REPO}/issues")

if __name__ == "__main__":
    main()
