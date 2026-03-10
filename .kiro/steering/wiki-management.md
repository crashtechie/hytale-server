---
description: Wiki content management guidelines including writing style, formatting, and sync procedures
inclusion: auto
fileMatchPattern: 'wiki/*'
---

# Wiki Management Guidelines

## Overview

The project wiki is managed from the `wiki/` directory in the main repository and automatically synced to the GitHub wiki at https://github.com/crashtechie/hytale-server/wiki.

## Wiki Structure

### Required Files
- `Home.md` - Main wiki landing page (required by GitHub)

### Recommended Pages
- `Getting-Started.md` - Quick start guide
- `Installation-Guide.md` - Detailed installation
- `Configuration-Reference.md` - Configuration options
- `Troubleshooting.md` - Common issues and solutions
- `FAQ.md` - Frequently asked questions
- `Development-Guide.md` - Contributing guidelines

## Content Guidelines

### Writing Style
- Write in clear, concise language
- Use active voice
- Provide practical examples
- Include code snippets where helpful
- Keep paragraphs short and focused

### Formatting Standards
```markdown
# Page Title (H1 - only one per page)

Brief introduction paragraph.

## Section Heading (H2)

Content for this section.

### Subsection (H3)

More detailed content.

#### Minor Heading (H4)

Use sparingly for deep nesting.
```

### Code Blocks
Always specify the language for syntax highlighting:

````markdown
```bash
docker-compose up -d
```

```yaml
version: '3.8'
services:
  hytale-server:
    image: hytale-server:latest
```

```dockerfile
FROM ubuntu:24.04
RUN apt-get update
```
````

### Links

**Internal Wiki Links:**
```markdown
[Getting Started](Getting-Started)
[Configuration Reference](Configuration-Reference)
```

**Repository Links:**
```markdown
[LICENSE](https://github.com/crashtechie/hytale-server/blob/main/LICENSE)
[README](https://github.com/crashtechie/hytale-server/blob/main/README.md)
```

**External Links:**
```markdown
[Docker Documentation](https://docs.docker.com/)
[Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)
```

### Images

Store images in the wiki repository or use external URLs:

```markdown
![Architecture Diagram](https://raw.githubusercontent.com/crashtechie/hytale-server/main/docs/images/architecture.png)
```

### Tables

Use tables for structured data:

```markdown
| Variable | Default | Description |
|----------|---------|-------------|
| SERVER_NAME | My Server | Server display name |
| SERVER_PORT | 40000 | Server port |
```

### Admonitions

Use blockquotes for important notes:

```markdown
> **Note**: This is an important note.

> **Warning**: This action cannot be undone.

> **Tip**: Here's a helpful tip.
```

## Page Naming Conventions

### File Names
- Use PascalCase with hyphens: `Getting-Started.md`
- Be descriptive but concise
- Avoid special characters
- Use `.md` extension

### Page Titles
- Match the filename (without extension)
- Use title case
- Keep under 60 characters

### Examples
```
Getting-Started.md          → Getting Started
Configuration-Reference.md  → Configuration Reference
Docker-Setup.md            → Docker Setup
```

## Syncing to GitHub Wiki

### Automatic Sync (Recommended)

Changes to `wiki/` directory are automatically synced when pushed to `main` branch via GitHub Actions.

**Workflow:**
1. Edit wiki files in `wiki/` directory
2. Commit changes: `git commit -m "docs(wiki): update getting started guide"`
3. Push to main: `git push origin main`
4. GitHub Actions automatically syncs to wiki

### Manual Sync

Use the sync script for immediate updates:

```bash
# From project root
./scripts/sync-wiki.sh

# Dry run (test without pushing)
./scripts/sync-wiki.sh --dry-run
```

### First-Time Setup

1. Enable wiki in GitHub repository settings
2. Create initial wiki page via GitHub UI (this initializes the wiki repo)
3. Run sync script to populate content

## Content Organization

### Navigation Structure

Create a clear hierarchy in `Home.md`:

```markdown
## Documentation

### Getting Started
- [Installation Guide](Installation-Guide)
- [Quick Start](Getting-Started)

### Configuration
- [Configuration Reference](Configuration-Reference)
- [Environment Variables](Environment-Variables)

### Operations
- [Server Management](Server-Management)
- [Backup and Recovery](Backup-and-Recovery)
```

### Cross-Referencing

Link related pages to improve navigation:

```markdown
See also:
- [Configuration Reference](Configuration-Reference)
- [Troubleshooting](Troubleshooting)
```

## Maintenance

### Regular Updates

- Review wiki content quarterly
- Update for new features and changes
- Fix broken links
- Update screenshots and examples
- Archive outdated information

### Version-Specific Documentation

For version-specific content:

```markdown
## Installation (v1.0.0+)

For versions prior to 1.0.0, see [Legacy Installation](Legacy-Installation).
```

### Deprecation Notices

Mark deprecated content clearly:

```markdown
> **Deprecated**: This method is deprecated as of v2.0.0. 
> Use [New Method](New-Method) instead.
```

## Quality Checklist

Before syncing wiki changes:

- [ ] Content is accurate and up-to-date
- [ ] Code examples are tested and working
- [ ] Links are valid (internal and external)
- [ ] Formatting is consistent
- [ ] Spelling and grammar checked
- [ ] Images load correctly
- [ ] Navigation links updated if needed
- [ ] Related pages cross-referenced

## Troubleshooting Wiki Sync

### Sync Script Fails

**Check prerequisites:**
```bash
# Verify git is installed
git --version

# Verify wiki directory exists
ls -la wiki/

# Check wiki files
ls -la wiki/*.md
```

**Test with dry run:**
```bash
./scripts/sync-wiki.sh --dry-run
```

### GitHub Actions Fails

1. Check workflow logs in GitHub Actions tab
2. Verify wiki is enabled in repository settings
3. Ensure GitHub token has wiki permissions
4. Check for syntax errors in workflow file

### Wiki Not Updating

1. Verify changes were pushed to `main` branch
2. Check GitHub Actions workflow ran successfully
3. Clear browser cache
4. Wait a few minutes for GitHub to update

### Permission Issues

Ensure you have:
- Write access to the repository
- Wiki enabled in repository settings
- Proper authentication configured

## Best Practices

### Do's
- Keep content focused and relevant
- Use consistent formatting
- Provide working examples
- Update related pages together
- Test links before syncing
- Use descriptive commit messages
- Review changes before pushing

### Don'ts
- Don't include sensitive information
- Don't use absolute paths to local files
- Don't duplicate content from README
- Don't create orphaned pages (no links to them)
- Don't use special characters in filenames
- Don't commit large binary files
- Don't break existing links

## Security Considerations

### Sensitive Information

Never include in wiki:
- Passwords or API keys
- Private server addresses
- Personal information
- Internal network details
- Security vulnerabilities (report privately)

### Public Access

Remember:
- Wiki is publicly accessible
- Content is version controlled
- Deleted content remains in git history
- Use placeholders for examples

## Collaboration

### Contributing to Wiki

1. Fork the repository
2. Create branch: `git checkout -b docs/update-wiki`
3. Edit wiki files in `wiki/` directory
4. Test locally if possible
5. Commit: `git commit -m "docs(wiki): describe changes"`
6. Push and create pull request
7. Wiki syncs automatically after merge

### Review Process

- All wiki changes should be reviewed
- Check for accuracy and clarity
- Verify links and code examples
- Ensure consistent formatting
- Test sync with dry run if major changes
