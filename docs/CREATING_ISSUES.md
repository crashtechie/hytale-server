# Creating GitHub Issues from Feature Documentation

This guide shows you how to publish the feature requests to GitHub issues.

## Quick Method: Use the Script

The easiest way is to use the automated script (though it may have some issues):

```bash
# Create v0.4.0 issues
./scripts/create-feature-issues.sh --version v0.4.0

# Create v0.5.0 issues  
./scripts/create-feature-issues.sh --version v0.5.0
```

## Manual Method: Create Issues One by One

If the script has issues, you can create them manually through the GitHub web interface:

### For v0.4.0 Issues:

1. Go to: https://github.com/crashtechie/hytale-server/issues/new/choose
2. Click "Feature Request"
3. Copy the content from `docs/features/v0.4.0-core-docker-implementation.md`
4. For each feature section, create an issue with:

**Issue #5: Multi-stage Build**
- Title: `[v0.4.0] Implement Multi-stage Build Optimization`
- Labels: `enhancement`, `component:docker`, `priority:high`, `effort:medium`, `performance`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #6: Non-root User**
- Title: `[v0.4.0] Configure Non-root User Execution`
- Labels: `enhancement`, `component:docker`, `priority:critical`, `effort:small`, `security`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #7: Health Check**
- Title: `[v0.4.0] Implement Docker Health Check`
- Labels: `enhancement`, `component:docker`, `priority:high`, `effort:medium`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #8: Docker Compose**
- Title: `[v0.4.0] Create Docker Compose Configuration`
- Labels: `enhancement`, `component:docker`, `priority:high`, `effort:medium`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #9: Volume Management**
- Title: `[v0.4.0] Implement Volume Management for Data Persistence`
- Labels: `enhancement`, `component:docker`, `priority:critical`, `effort:small`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #10: Network Configuration**
- Title: `[v0.4.0] Configure Container Networking`
- Labels: `enhancement`, `component:docker`, `priority:medium`, `effort:small`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

**Issue #11: Resource Limits**
- Title: `[v0.4.0] Implement Resource Limits and Constraints`
- Labels: `enhancement`, `component:docker`, `priority:high`, `effort:small`, `performance`
- Milestone: `Core Infrastructure`
- Body: Copy from feature doc

### For v0.5.0 Issues:

Follow the same process using content from `docs/features/v0.5.0-server-integration.md`:

1. Server Installation (#12)
2. Configuration Management (#13)
3. Environment Variables (#14)
4. Startup Scripts (#15)
5. Graceful Shutdown (#16)
6. Log Management (#17)
7. Testing Framework (#18)

## Using GitHub CLI (Recommended)

Here's a simple one-liner approach for each issue:

```bash
# Issue 5
gh issue create --repo crashtechie/hytale-server \
  --title "[v0.4.0] Implement Multi-stage Build Optimization" \
  --label "enhancement,component:docker,priority:high,effort:medium,performance" \
  --body "$(cat <<'EOF'
## Feature Description
Implement multi-stage Docker build to reduce final image size and improve security.

## Problem Statement
Docker images can become bloated with build tools and temporary files.

## Acceptance Criteria
- [ ] Multi-stage build implemented
- [ ] Final image size reduced by at least 30%
- [ ] Build tools not present in final image

## Related Documentation
- Feature Doc: docs/features/v0.4.0-core-docker-implementation.md
EOF
)"

# Then assign milestone
gh api repos/crashtechie/hytale-server/issues/5 -X PATCH -f milestone=1
```

## Bulk Creation Script

I've created a helper script at `scripts/batch-create-v040-issues.sh` that creates issues in batches.

```bash
chmod +x scripts/batch-create-v040-issues.sh
./scripts/batch-create-v040-issues.sh
```

## Verifying Issues

After creation, verify all issues:

```bash
# List all v0.4.0 issues
gh issue list --repo crashtechie/hytale-server --label "component:docker" --milestone "Core Infrastructure"

# Check milestone progress
gh api repos/crashtechie/hytale-server/milestones/1 --jq '{title, open_issues, closed_issues}'
```

## Current Status

✅ Issue #4 created: [v0.4.0] Implement Base Dockerfile with Ubuntu 24.04
⏳ Issues #5-11 pending: Remaining v0.4.0 features
⏳ Issues #12-18 pending: v0.5.0 features

## Troubleshooting

If you encounter errors:

1. **Label not found**: Run `./scripts/setup-github-labels.sh`
2. **Milestone not found**: Check with `gh api repos/crashtechie/hytale-server/milestones`
3. **Authentication**: Run `gh auth status` and `gh auth login` if needed

## Next Steps

After creating all issues:

1. Review and prioritize in GitHub Projects
2. Assign issues to yourself or team members
3. Start implementation with highest priority issues
4. Update issue status as work progresses

