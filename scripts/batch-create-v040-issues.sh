#!/bin/bash
set -e

REPO="crashtechie/hytale-server"
MILESTONE=1

echo "Creating v0.4.0 issues..."
echo ""

# Issue 2: Multi-stage Build
gh issue create --repo "$REPO" --title "[v0.4.0] Implement Multi-stage Build Optimization" --label "enhancement,component:docker,priority:high,effort:medium,performance" --body "## Feature Description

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
- Steering: .kiro/steering/docker-best-practices.md" | grep -oP 'issues/\K[0-9]+' | xargs -I {} gh api "repos/$REPO/issues/{}" -X PATCH -f milestone="$MILESTONE" > /dev/null && echo "✓ Created issue 2"

# Issue 3: Non-root User  
gh issue create --repo "$REPO" --title "[v0.4.0] Configure Non-root User Execution" --label "enhancement,component:docker,priority:critical,effort:small,security" --body "## Feature Description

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
- Steering: .kiro/steering/security-first-design.md" | grep -oP 'issues/\K[0-9]+' | xargs -I {} gh api "repos/$REPO/issues/{}" -X PATCH -f milestone="$MILESTONE" > /dev/null && echo "✓ Created issue 3"

echo ""
echo "✓ Created 2 more issues (3 total including #4)"
echo "Run this script again to create remaining 5 issues"
