# Setup Notes

This document contains important notes about setting up the GitHub repository infrastructure.

## Initial Setup Completed

✅ Labels created (27 labels)
✅ Milestones created (Core Infrastructure)
✅ Issue templates configured
✅ GitHub Actions workflows configured
✅ Feature documentation created for v0.4.0 and v0.5.0

## Known Issues

### Label Setup Script

The `./scripts/setup-github-labels.sh` script has a known issue where it only processes one label before exiting. This appears to be related to the YAML parsing loop.

**Workaround:**
Labels can be created manually using:
```bash
gh label create "label-name" --repo crashtechie/hytale-server --color "hexcolor" --description "Description"
```

Or use the GitHub Actions workflow which syncs labels automatically when `.github/labels.yml` is updated.

### GitHub CLI Milestone Limitation

The GitHub CLI (`gh`) does not support milestone operations directly (see [gh#1200](https://github.com/cli/cli/issues/1200)).

**Workaround:**
The `create-feature-issues.sh` script uses the GitHub API directly via `gh api` to create and assign milestones.

## Creating Issues from Feature Documentation

To create GitHub issues for Phase 1 features:

```bash
# Ensure labels exist
gh label list --repo crashtechie/hytale-server

# Create v0.4.0 issues
./scripts/create-feature-issues.sh --version v0.4.0

# Create v0.5.0 issues
./scripts/create-feature-issues.sh --version v0.5.0
```

## Manual Issue Creation

If the automated script has issues, you can create issues manually using the feature documentation:

1. Open `docs/features/v0.4.0-core-docker-implementation.md`
2. For each feature section, create a GitHub issue with:
   - Title: `[v0.4.0] Feature Name`
   - Body: Copy the feature description, acceptance criteria, etc.
   - Labels: As specified in the feature doc
   - Milestone: Core Infrastructure

## Issue Triage

The repository has both automated and manual triage tools:

### Automated Triage (GitHub Actions)
- Runs on issue open/edit/reopen
- Auto-labels based on keywords
- Adds welcome comments
- Marks critical issues

### Manual Triage
```bash
# List issues needing triage
./scripts/triage-issues.sh --list

# Auto-triage based on keywords
./scripts/triage-issues.sh --auto

# Interactive triage for specific issue
./scripts/triage-issues.sh --issue 42
```

## Pushing to GitHub

When pushing changes:

```bash
git push origin main
```

The GitHub Actions workflows will run automatically:
- Label sync (when `.github/labels.yml` changes)
- Issue triage (when issues are opened/edited)

## Troubleshooting

### Labels Not Found Error

If you get "label not found" errors when creating issues:

1. Check if labels exist:
   ```bash
   gh label list --repo crashtechie/hytale-server
   ```

2. Create missing labels manually or run the label sync workflow

### Milestone Not Found Error

If milestones don't exist:

1. Check existing milestones:
   ```bash
   gh api repos/crashtechie/hytale-server/milestones --jq '.[] | "\(.number) - \(.title)"'
   ```

2. Create milestone using API:
   ```bash
   gh api repos/crashtechie/hytale-server/milestones -X POST \
     -f title="Core Infrastructure" \
     -f description="Essential Docker setup and server integration" \
     -f due_on="2026-06-30T00:00:00Z"
   ```

### Script Hangs

If scripts hang during execution:
- Use `timeout` command: `timeout 30 ./script.sh`
- Check GitHub API rate limits: `gh api rate_limit`
- Verify authentication: `gh auth status`

## Next Steps

1. ✅ Fix YAML syntax error in issue-triage workflow
2. ⏳ Create Phase 1 issues (v0.4.0 and v0.5.0)
3. ⏳ Begin implementation of v0.4.0 features
4. ⏳ Update wiki with getting started guide

## References

- [GitHub CLI Documentation](https://cli.github.com/manual/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [GitHub API Documentation](https://docs.github.com/en/rest)
- [Issue Management Guide](ISSUE_MANAGEMENT.md)
- [Feature Documentation](features/)

