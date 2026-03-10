# Wiki Directory

This directory contains the source content for the GitHub wiki at:
https://github.com/crashtechie/hytale-server/wiki

## Structure

All markdown files in this directory are automatically synced to the GitHub wiki.

- `Home.md` - Wiki home page (required)
- Other `.md` files become wiki pages

## Syncing to GitHub Wiki

### Manual Sync

Run the sync script from the project root:

```bash
./scripts/sync-wiki.sh
```

### Automatic Sync (CI/CD)

When changes to the `wiki/` directory are pushed to the `main` branch, GitHub Actions automatically syncs the content to the wiki repository.

### Dry Run

Test the sync without pushing:

```bash
./scripts/sync-wiki.sh --dry-run
```

## Creating New Wiki Pages

1. Create a new `.md` file in this directory
2. Use the filename as the page title (e.g., `Configuration-Reference.md`)
3. Link to it from other pages using: `[Link Text](Page-Name)`
4. Commit and push, or run the sync script

## Wiki Page Naming

- Use hyphens for spaces: `Getting-Started.md`
- Use PascalCase: `Configuration-Reference.md`
- Avoid special characters
- Keep names descriptive but concise

## Linking Between Pages

```markdown
[Getting Started](Getting-Started)
[Configuration Reference](Configuration-Reference)
```

## Best Practices

- Keep the `Home.md` page as the main navigation hub
- Use clear, descriptive headings
- Include code examples where appropriate
- Link to related pages for better navigation
- Keep content up-to-date with the codebase
- Use relative links for wiki pages
- Use absolute links for repository files

## Troubleshooting

If the sync fails:

1. Ensure you have push access to the wiki repository
2. Check that the wiki is enabled in GitHub repository settings
3. Verify the wiki repository URL in `scripts/sync-wiki.sh`
4. Run with `--dry-run` to test without pushing

## Local Preview

To preview wiki pages locally, you can use any markdown viewer or:

```bash
# Using grip (GitHub-flavored markdown viewer)
pip install grip
grip wiki/Home.md
```

Then open http://localhost:6419 in your browser.
