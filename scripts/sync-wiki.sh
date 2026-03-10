#!/bin/bash
set -euo pipefail

# Hytale Server Wiki Sync Script
# Syncs wiki content from ./wiki directory to GitHub wiki repository

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
readonly WIKI_DIR="$PROJECT_ROOT/wiki"
readonly WIKI_REPO="https://github.com/crashtechie/hytale-server.wiki.git"
readonly TEMP_WIKI_DIR="/tmp/hytale-server-wiki-$$"

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

function log_info() {
    echo -e "${GREEN}[INFO]${NC} $*"
}

function log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

function log_error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

function cleanup() {
    if [[ -d "$TEMP_WIKI_DIR" ]]; then
        log_info "Cleaning up temporary directory..."
        rm -rf "$TEMP_WIKI_DIR"
    fi
}

trap cleanup EXIT

function check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if [[ ! -d "$WIKI_DIR" ]]; then
        log_error "Wiki directory not found: $WIKI_DIR"
        exit 1
    fi
    
    if ! command -v git &> /dev/null; then
        log_error "Git is not installed"
        exit 1
    fi
    
    # Check if there are any wiki files
    if [[ -z "$(ls -A "$WIKI_DIR"/*.md 2>/dev/null)" ]]; then
        log_error "No markdown files found in $WIKI_DIR"
        exit 1
    fi
    
    log_info "Prerequisites check passed"
}

function clone_wiki() {
    log_info "Cloning wiki repository..."
    
    if ! git clone "$WIKI_REPO" "$TEMP_WIKI_DIR" 2>/dev/null; then
        log_warn "Wiki repository doesn't exist yet or is empty"
        log_info "Creating new wiki directory..."
        mkdir -p "$TEMP_WIKI_DIR"
        cd "$TEMP_WIKI_DIR"
        git init
        git remote add origin "$WIKI_REPO"
    else
        log_info "Wiki repository cloned successfully"
        cd "$TEMP_WIKI_DIR"
    fi
}

function sync_content() {
    log_info "Syncing wiki content..."
    
    # Remove old content (except .git directory)
    find "$TEMP_WIKI_DIR" -mindepth 1 -maxdepth 1 ! -name '.git' -exec rm -rf {} +
    
    # Copy new content
    cp -r "$WIKI_DIR"/* "$TEMP_WIKI_DIR/"
    
    log_info "Content synced successfully"
}

function commit_changes() {
    log_info "Committing changes..."
    
    cd "$TEMP_WIKI_DIR"
    
    # Configure git if needed
    if [[ -z "$(git config user.email)" ]]; then
        git config user.email "dsmith.techie+hytale-server@gmail.com"
        git config user.name "Hytale Server Bot"
    fi
    
    # Add all changes
    git add .
    
    # Check if there are changes to commit
    if git diff --staged --quiet; then
        log_info "No changes to commit"
        return 0
    fi
    
    # Create commit
    local timestamp=$(date -u '+%Y-%m-%d %H:%M:%S UTC')
    git commit -m "docs: update wiki content

Updated: $timestamp
Synced from main repository"
    
    log_info "Changes committed successfully"
}

function push_changes() {
    log_info "Pushing changes to GitHub wiki..."
    
    cd "$TEMP_WIKI_DIR"
    
    # Determine the default branch
    local branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "master")
    
    if git push origin "$branch"; then
        log_info "Changes pushed successfully"
    else
        log_error "Failed to push changes"
        log_warn "You may need to authenticate or check repository permissions"
        exit 1
    fi
}

function show_summary() {
    log_info "Wiki sync completed successfully!"
    echo ""
    echo "Wiki URL: https://github.com/crashtechie/hytale-server/wiki"
    echo ""
    log_info "Files synced:"
    find "$WIKI_DIR" -name "*.md" -type f -exec basename {} \; | sort
}

function main() {
    log_info "Starting wiki sync process..."
    echo ""
    
    check_prerequisites
    clone_wiki
    sync_content
    commit_changes
    push_changes
    show_summary
}

# Parse command line arguments
case "${1:-}" in
    --help|-h)
        echo "Usage: $0 [OPTIONS]"
        echo ""
        echo "Sync wiki content from ./wiki directory to GitHub wiki repository"
        echo ""
        echo "Options:"
        echo "  --help, -h     Show this help message"
        echo "  --dry-run      Show what would be synced without pushing"
        echo ""
        echo "Environment Variables:"
        echo "  WIKI_REPO      Override wiki repository URL"
        echo ""
        exit 0
        ;;
    --dry-run)
        log_info "DRY RUN MODE - No changes will be pushed"
        check_prerequisites
        clone_wiki
        sync_content
        commit_changes
        log_info "Dry run completed. No changes were pushed."
        exit 0
        ;;
    "")
        main
        ;;
    *)
        log_error "Unknown option: $1"
        echo "Use --help for usage information"
        exit 1
        ;;
esac
