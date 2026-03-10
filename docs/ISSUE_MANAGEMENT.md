# Issue Management Guide

This document describes how to manage issues, labels, and milestones for the Hytale Server Docker project.

## Quick Setup

### One-Command Setup

Run the complete setup script:

```bash
./scripts/setup-github-issues.sh
```

This will:
1. Verify GitHub CLI is installed and authenticated
2. Create all labels from `.github/labels.yml`
3. Create project milestones
4. Verify issue templates are present

### Individual Setup

```bash
# Setup labels only
./scripts/setup-github-labels.sh

# Setup milestones only
./scripts/setup-github-milestones.sh

# Verify templates
./scripts/setup-github-issues.sh --verify-only
```

## Prerequisites

### Install GitHub CLI

**Ubuntu/Debian:**
```bash
sudo apt install gh
```

**macOS:**
```bash
brew install gh
```

**Other platforms:**
Visit https://cli.github.com/

### Authenticate

```bash
gh auth login
```

Follow the prompts to authenticate with your GitHub account.

## Issue Templates

### Bug Report Template

Located at: `.github/ISSUE_TEMPLATE/bug_report.yml`

**Fields:**
- Bug description
- Expected vs actual behavior
- Reproduction steps
- Version information
- Environment details
- Docker version
- Logs and configuration
- Pre-submission checklist

**Usage:**
1. Go to https://github.com/crashtechie/hytale-server/issues/new/choose
2. Select "Bug Report"
3. Fill out the form
4. Submit

### Feature Request Template

Located at: `.github/ISSUE_TEMPLATE/feature_request.yml`

**Fields:**
- Problem statement
- Proposed solution
- Alternatives considered
- Feature category
- Priority level
- Use case description
- Implementation ideas
- Pre-submission checklist

**Usage:**
1. Go to https://github.com/crashtechie/hytale-server/issues/new/choose
2. Select "Feature Request"
3. Fill out the form
4. Submit

## Labels System

### Label Categories

**Type Labels:**
- `bug` - Something isn't working
- `enhancement` - New feature or request
- `documentation` - Documentation improvements
- `security` - Security-related issues
- `performance` - Performance improvements
- `refactor` - Code refactoring

**Priority Labels:**
- `priority:critical` - Immediate attention required
- `priority:high` - High priority
- `priority:medium` - Medium priority
- `priority:low` - Low priority

**Status Labels:**
- `needs-triage` - Needs initial review
- `needs-investigation` - Requires investigation
- `in-progress` - Currently being worked on
- `blocked` - Blocked by dependency
- `ready-for-review` - Ready for code review
- `needs-feedback` - Waiting for feedback

**Component Labels:**
- `component:docker` - Docker/containerization
- `component:server` - Hytale server
- `component:scripts` - Management scripts
- `component:ci-cd` - CI/CD pipelines
- `component:wiki` - Wiki documentation
- `component:backup` - Backup and recovery

**Effort Labels:**
- `effort:small` - Less than 1 day
- `effort:medium` - 1-3 days
- `effort:large` - More than 3 days

**Special Labels:**
- `breaking-change` - Introduces breaking changes
- `dependencies` - Dependency updates
- `good-first-issue` - Good for newcomers
- `help-wanted` - Community help needed
- `question` - Further information requested

### Managing Labels

**Create/Update All Labels:**
```bash
./scripts/setup-github-labels.sh
```

**List Current Labels:**
```bash
./scripts/setup-github-labels.sh --list
```

**Test Without Changes:**
```bash
./scripts/setup-github-labels.sh --dry-run
```

**Delete Default Labels:**
```bash
./scripts/setup-github-labels.sh --delete-defaults
```

### Automatic Label Sync

Labels are automatically synced when `.github/labels.yml` is updated and pushed to main branch via GitHub Actions.

### Automatic Issue Triage

Issues are automatically triaged when opened or edited via GitHub Actions (`.github/workflows/issue-triage.yml`):

**Automatic Actions:**
- Component labels added based on title/body keywords
- Type labels added (bug, enhancement, etc.)
- Priority labels added for critical/urgent issues
- Security issues automatically get high priority
- Welcome comment added to new issues
- `needs-triage` label removed when properly labeled

**Manual Triage:**

Use the triage script for manual review:

```bash
# List all issues needing triage
./scripts/triage-issues.sh --list

# Auto-triage based on keywords
./scripts/triage-issues.sh --auto

# Interactively triage specific issue
./scripts/triage-issues.sh --issue 42
```

## Milestones

### Version Milestones

- **v0.3.0** - Initial Docker implementation
- **v0.4.0** - Enhanced configuration
- **v0.5.0** - Backups and monitoring
- **v1.0.0** - First stable release
- **v1.1.0** - Performance optimizations
- **v2.0.0** - Major enhancements

### Feature Milestones

- **Core Infrastructure** - Essential Docker setup
- **Operations & Monitoring** - Logging and monitoring
- **Security Hardening** - Security enhancements
- **Documentation** - Comprehensive docs
- **CI/CD Pipeline** - Automated workflows
- **Backlog** - Future enhancements
- **Technical Debt** - Code improvements

### Managing Milestones

**Create All Milestones:**
```bash
./scripts/setup-github-milestones.sh
```

**List Current Milestones:**
```bash
./scripts/setup-github-milestones.sh --list
```

**Test Without Changes:**
```bash
./scripts/setup-github-milestones.sh --dry-run
```

**Manual Management:**
```bash
# Create milestone
gh milestone create --repo crashtechie/hytale-server \
  --title "v0.3.0" \
  --description "Initial Docker implementation" \
  --due-date "2026-06-01"

# List milestones
gh milestone list --repo crashtechie/hytale-server

# Close milestone
gh milestone close "v0.3.0" --repo crashtechie/hytale-server
```

## Issue Workflow

### Creating Issues

**Via GitHub Web UI:**
1. Go to https://github.com/crashtechie/hytale-server/issues/new/choose
2. Select template (Bug Report or Feature Request)
3. Fill out the form
4. Submit

**Via GitHub CLI:**
```bash
# Create bug report
gh issue create --repo crashtechie/hytale-server \
  --title "Server crashes on startup" \
  --label "bug,needs-triage" \
  --body "Description of the bug..."

# Create feature request
gh issue create --repo crashtechie/hytale-server \
  --title "Add automated backups" \
  --label "enhancement,needs-triage" \
  --body "Description of the feature..."
```

### Triaging Issues

1. **Review new issues** with `needs-triage` label
2. **Verify information** is complete
3. **Add appropriate labels:**
   - Type (bug, enhancement, etc.)
   - Priority (critical, high, medium, low)
   - Component (docker, server, scripts, etc.)
   - Effort (small, medium, large)
4. **Assign to milestone** if applicable
5. **Remove** `needs-triage` label
6. **Assign** to team member if ready to work

### Working on Issues

1. **Assign issue** to yourself
2. **Add** `in-progress` label
3. **Create branch** from issue:
   ```bash
   # For bug #42
   git checkout -b bugfix/issue-42-server-crash
   
   # For feature #43
   git checkout -b feature/issue-43-automated-backups
   ```
4. **Work on the issue**
5. **Create pull request** referencing the issue
6. **Link PR to issue** using keywords: `Closes #42`

### Closing Issues

Issues are automatically closed when:
- PR with `Closes #123` is merged
- PR with `Fixes #123` is merged
- PR with `Resolves #123` is merged

Manual closing:
```bash
gh issue close 123 --repo crashtechie/hytale-server --reason completed
```

## Best Practices

### Issue Titles

**Good:**
- `Server crashes when max_players is set to 0`
- `Add support for automated daily backups`
- `Update Docker base image to Ubuntu 24.04.1`

**Bad:**
- `Bug` (too vague)
- `Server doesn't work` (not specific)
- `URGENT!!!` (use priority labels instead)

### Issue Descriptions

- Be specific and detailed
- Include reproduction steps for bugs
- Provide context and use cases for features
- Include relevant logs and configuration
- Remove sensitive information
- Use markdown formatting

### Label Usage

**Apply multiple labels:**
```bash
gh issue edit 123 --add-label "bug,priority:high,component:docker"
```

**Typical bug labeling:**
- Type: `bug`
- Priority: `priority:high`
- Component: `component:docker`
- Status: `needs-investigation`

**Typical feature labeling:**
- Type: `enhancement`
- Priority: `priority:medium`
- Component: `component:server`
- Effort: `effort:medium`

### Milestone Assignment

- Assign bugs to nearest patch/minor version
- Assign features to appropriate minor/major version
- Use feature milestones for thematic grouping
- Move issues between milestones as priorities change

## Automation

### GitHub Actions

**Label Sync:**
- Automatically syncs labels when `.github/labels.yml` changes
- Workflow: `.github/workflows/label-sync.yml`

**Issue Triage (Optional):**
Create `.github/workflows/issue-triage.yml` for automatic labeling based on content.

### Project Boards

Consider setting up GitHub Projects for visual issue tracking:

```bash
# Create project
gh project create --owner crashtechie --title "Hytale Server Development"

# Link issues to project
gh issue edit 123 --add-project "Hytale Server Development"
```

## Maintenance

### Regular Tasks

**Weekly:**
- Review and triage new issues
- Update issue priorities
- Close stale issues
- Update milestone progress

**Monthly:**
- Review label usage
- Adjust milestones as needed
- Archive completed milestones
- Plan next milestone

**Quarterly:**
- Review and update issue templates
- Audit label system
- Update milestone roadmap
- Clean up old issues

### Stale Issues

Consider using GitHub's stale bot or manual review:

```bash
# Find old issues
gh issue list --repo crashtechie/hytale-server \
  --state open \
  --json number,title,updatedAt \
  --jq '.[] | select(.updatedAt < "2025-12-01")'
```

## Troubleshooting

### GitHub CLI Not Working

```bash
# Check installation
gh --version

# Check authentication
gh auth status

# Re-authenticate
gh auth login

# Check repository access
gh repo view crashtechie/hytale-server
```

### Labels Not Creating

- Verify you have write access to the repository
- Check GitHub CLI authentication
- Verify labels.yml syntax is correct
- Try with `--dry-run` first

### Milestones Not Creating

- Verify you have write access to the repository
- Check date format is correct (YYYY-MM-DD)
- Verify milestone doesn't already exist

## Resources

- [GitHub Issues Documentation](https://docs.github.com/en/issues)
- [GitHub CLI Manual](https://cli.github.com/manual/)
- [GitHub Labels Best Practices](https://docs.github.com/en/issues/using-labels-and-milestones-to-track-work/managing-labels)
- [GitHub Milestones](https://docs.github.com/en/issues/using-labels-and-milestones-to-track-work/about-milestones)
