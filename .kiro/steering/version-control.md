---
description: Git workflow, branching strategies, commit standards, and version control best practices
inclusion: auto
---

# Version Control Standards

## Git Configuration

### Initial Setup
```bash
# Set user identity
git config user.name "Your Name"
git config user.email "your.email@example.com"

# Set default branch name
git config --global init.defaultBranch main

# Enable color output
git config --global color.ui auto

# Set default editor
git config --global core.editor "nano"
```

### Repository Initialization
```bash
# Initialize repository
git init

# Add remote
git remote add origin <repository-url>

# Initial commit
git add .
git commit -m "chore: initial commit"
git push -u origin main
```

## Branch Management

### Branch Naming Conventions
```
feature/<feature-name>     # New features
bugfix/<bug-description>   # Bug fixes
hotfix/<critical-fix>      # Critical production fixes
release/<version>          # Release preparation
docs/<documentation>       # Documentation updates
refactor/<refactor-name>   # Code refactoring
test/<test-description>    # Test additions/updates
chore/<task-description>   # Maintenance tasks
```

### Branch Workflow
```bash
# Create and switch to new branch
git checkout -b feature/add-health-check

# Work on changes
git add <files>
git commit -m "feat: add health check endpoint"

# Keep branch updated with main
git fetch origin
git rebase origin/main

# Push branch
git push origin feature/add-health-check

# Create pull request (via GitHub/GitLab UI)

# After merge, delete local branch
git checkout main
git pull origin main
git branch -d feature/add-health-check
```

### Protected Branches
- `main` / `master` - Production-ready code
- `develop` - Integration branch (if using GitFlow)
- `release/*` - Release preparation branches

**Protection Rules:**
- Require pull request reviews (minimum 1 approval)
- Require status checks to pass before merging
- Require branches to be up to date before merging
- Restrict force pushes
- Restrict deletions

## Commit Standards

### Commit Message Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Commit Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, no logic change)
- `refactor`: Code refactoring (no feature change or bug fix)
- `perf`: Performance improvements
- `test`: Adding or updating tests
- `build`: Build system or dependency changes
- `ci`: CI/CD configuration changes
- `chore`: Maintenance tasks
- `revert`: Revert previous commit

### Commit Message Examples
```bash
# Feature
git commit -m "feat(docker): add multi-stage build for smaller images"

# Bug fix
git commit -m "fix(server): resolve port binding issue on startup"

# Documentation
git commit -m "docs(readme): add troubleshooting section"

# With body and footer
git commit -m "feat(backup): implement automated backup system

Add scheduled backup functionality that runs daily and retains
backups for 7 days. Includes compression and cleanup of old backups.

Closes #42"
```

### Commit Best Practices
- Make atomic commits (one logical change per commit)
- Write clear, descriptive commit messages
- Use present tense ("add feature" not "added feature")
- Keep subject line under 50 characters
- Wrap body at 72 characters
- Reference issues and pull requests in footer
- Don't commit broken code
- Don't commit commented-out code
- Don't commit debugging statements

## Working with Changes

### Staging Changes
```bash
# Stage specific files
git add file1.txt file2.txt

# Stage all changes
git add .

# Stage parts of a file interactively
git add -p file.txt

# View staged changes
git diff --staged
```

### Unstaging Changes
```bash
# Unstage specific file
git restore --staged file.txt

# Unstage all files
git restore --staged .
```

### Discarding Changes
```bash
# Discard changes in working directory
git restore file.txt

# Discard all changes
git restore .

# Remove untracked files
git clean -fd
```

### Stashing Changes
```bash
# Stash current changes
git stash save "work in progress on feature X"

# List stashes
git stash list

# Apply most recent stash
git stash apply

# Apply and remove stash
git stash pop

# Apply specific stash
git stash apply stash@{2}

# Drop stash
git stash drop stash@{0}

# Clear all stashes
git stash clear
```

## Merging and Rebasing

### Merge Strategies
```bash
# Fast-forward merge (if possible)
git merge --ff-only feature-branch

# Create merge commit
git merge --no-ff feature-branch

# Squash merge (combine all commits)
git merge --squash feature-branch
```

### Rebasing
```bash
# Rebase current branch onto main
git rebase main

# Interactive rebase (last 3 commits)
git rebase -i HEAD~3

# Continue after resolving conflicts
git rebase --continue

# Abort rebase
git rebase --abort
```

### Conflict Resolution
```bash
# View conflicts
git status

# Edit conflicted files manually
# Look for conflict markers: <<<<<<<, =======, >>>>>>>

# Mark as resolved
git add <resolved-file>

# Continue merge/rebase
git merge --continue
# or
git rebase --continue
```

## Tagging and Releases

### Creating Tags
```bash
# Lightweight tag
git tag v1.0.0

# Annotated tag (recommended)
git tag -a v1.0.0 -m "Release version 1.0.0"

# Tag specific commit
git tag -a v1.0.0 <commit-hash> -m "Release version 1.0.0"

# Push tag to remote
git push origin v1.0.0

# Push all tags
git push origin --tags
```

### Listing and Viewing Tags
```bash
# List all tags
git tag

# List tags matching pattern
git tag -l "v1.*"

# View tag details
git show v1.0.0
```

### Deleting Tags
```bash
# Delete local tag
git tag -d v1.0.0

# Delete remote tag
git push origin --delete v1.0.0
```

## History and Inspection

### Viewing History
```bash
# View commit history
git log

# Compact one-line format
git log --oneline

# Show graph
git log --graph --oneline --all

# Show last N commits
git log -n 5

# Show commits by author
git log --author="John Doe"

# Show commits in date range
git log --since="2 weeks ago" --until="yesterday"

# Show commits affecting specific file
git log -- path/to/file
```

### Viewing Changes
```bash
# Show changes in working directory
git diff

# Show staged changes
git diff --staged

# Show changes between commits
git diff commit1 commit2

# Show changes in specific file
git diff path/to/file

# Show changes between branches
git diff main feature-branch
```

### Searching History
```bash
# Search for string in commit messages
git log --grep="bug fix"

# Search for code changes
git log -S "function_name"

# Show who changed each line
git blame file.txt

# Find when bug was introduced
git bisect start
git bisect bad HEAD
git bisect good v1.0.0
```

## Remote Repository Management

### Working with Remotes
```bash
# List remotes
git remote -v

# Add remote
git remote add origin <url>

# Change remote URL
git remote set-url origin <new-url>

# Remove remote
git remote remove origin

# Rename remote
git remote rename origin upstream
```

### Fetching and Pulling
```bash
# Fetch from remote
git fetch origin

# Fetch all remotes
git fetch --all

# Pull changes (fetch + merge)
git pull origin main

# Pull with rebase
git pull --rebase origin main
```

### Pushing Changes
```bash
# Push to remote branch
git push origin feature-branch

# Push and set upstream
git push -u origin feature-branch

# Force push (use with caution!)
git push --force-with-lease origin feature-branch

# Push tags
git push origin --tags

# Delete remote branch
git push origin --delete feature-branch
```

## Submodules

### Adding Submodules
```bash
# Add submodule
git submodule add <repository-url> path/to/submodule

# Initialize submodules
git submodule init

# Update submodules
git submodule update
```

### Working with Submodules
```bash
# Clone repository with submodules
git clone --recursive <repository-url>

# Update all submodules
git submodule update --remote --merge

# Remove submodule
git submodule deinit path/to/submodule
git rm path/to/submodule
```

## Git Hooks

### Common Hooks
- `pre-commit` - Run before commit (linting, tests)
- `commit-msg` - Validate commit message format
- `pre-push` - Run before push (tests, security checks)
- `post-merge` - Run after merge (dependency updates)

### Example Pre-Commit Hook
```bash
#!/bin/bash
# .git/hooks/pre-commit

# Run linter
echo "Running linter..."
if ! npm run lint; then
    echo "Linting failed. Commit aborted."
    exit 1
fi

# Run tests
echo "Running tests..."
if ! npm test; then
    echo "Tests failed. Commit aborted."
    exit 1
fi

exit 0
```

## Best Practices

### Do's
- Commit early and often
- Write meaningful commit messages
- Keep commits atomic and focused
- Review changes before committing
- Pull before pushing
- Use branches for all development
- Tag releases with semantic versions
- Keep repository clean (use .gitignore)
- Document breaking changes
- Test before committing

### Don'ts
- Don't commit secrets or credentials
- Don't commit large binary files
- Don't commit generated files
- Don't rewrite public history
- Don't commit directly to main/master
- Don't use `git push --force` on shared branches
- Don't commit broken code
- Don't commit commented-out code
- Don't mix unrelated changes in one commit
- Don't ignore merge conflicts

## Troubleshooting

### Undo Last Commit (Keep Changes)
```bash
git reset --soft HEAD~1
```

### Undo Last Commit (Discard Changes)
```bash
git reset --hard HEAD~1
```

### Recover Deleted Branch
```bash
# Find commit hash
git reflog

# Recreate branch
git checkout -b recovered-branch <commit-hash>
```

### Fix Wrong Commit Message
```bash
# Last commit only
git commit --amend -m "New commit message"

# Already pushed (use with caution)
git push --force-with-lease
```

### Remove File from Git History
```bash
# Remove file from all commits
git filter-branch --tree-filter 'rm -f path/to/file' HEAD

# Or use git-filter-repo (recommended)
git filter-repo --path path/to/file --invert-paths
```

## Security Considerations

### Sensitive Data
- Never commit passwords, API keys, or secrets
- Use environment variables for sensitive configuration
- Add sensitive files to .gitignore
- Use git-secrets or similar tools to prevent commits with secrets
- Rotate credentials if accidentally committed

### Signed Commits
```bash
# Configure GPG key
git config --global user.signingkey <key-id>

# Sign commits
git commit -S -m "Signed commit"

# Always sign commits
git config --global commit.gpgsign true

# Verify signatures
git log --show-signature
```

## Repository Maintenance

### Cleanup
```bash
# Remove untracked files
git clean -fd

# Prune remote branches
git remote prune origin

# Garbage collection
git gc

# Optimize repository
git gc --aggressive --prune=now
```

### Repository Size
```bash
# Check repository size
du -sh .git

# Find large files
git rev-list --objects --all | \
  git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | \
  awk '/^blob/ {print substr($0,6)}' | \
  sort --numeric-sort --key=2 | \
  tail -n 10
```
