#!/bin/bash
set -euo pipefail

# GitHub Milestones Setup Script
# Creates initial milestones for the project

readonly REPO="crashtechie/hytale-server"

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

function log_info() {
    echo -e "${GREEN}[INFO]${NC} $*"
}

function log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

function log_error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

function log_step() {
    echo -e "${BLUE}[STEP]${NC} $*"
}

function check_prerequisites() {
    log_step "Checking prerequisites..."
    
    if ! command -v gh &> /dev/null; then
        log_error "GitHub CLI (gh) is not installed"
        echo ""
        echo "Install GitHub CLI:"
        echo "  Ubuntu/Debian: sudo apt install gh"
        echo "  macOS: brew install gh"
        echo "  Or visit: https://cli.github.com/"
        exit 1
    fi
    
    if ! gh auth status &> /dev/null; then
        log_error "Not authenticated with GitHub CLI"
        echo ""
        echo "Please authenticate:"
        echo "  gh auth login"
        exit 1
    fi
    
    log_info "Prerequisites check passed"
}

function milestone_exists() {
    local title="$1"
    gh milestone list --repo "$REPO" --json title --jq '.[].title' | grep -q "^${title}$"
}

function create_milestone() {
    local title="$1"
    local description="$2"
    local due_date="${3:-}"
    
    if milestone_exists "$title"; then
        log_warn "Milestone already exists: $title"
        return 0
    fi
    
    local cmd="gh milestone create --repo $REPO --title \"$title\" --description \"$description\""
    
    if [[ -n "$due_date" ]]; then
        cmd="$cmd --due-date \"$due_date\""
    fi
    
    if eval "$cmd" &> /dev/null; then
        log_info "Created milestone: $title"
    else
        log_error "Failed to create milestone: $title"
    fi
}

function setup_milestones() {
    log_step "Creating project milestones..."
    echo ""
    
    # Calculate due dates (examples - adjust as needed)
    local date_v1_0=$(date -d "+3 months" '+%Y-%m-%d' 2>/dev/null || date -v+3m '+%Y-%m-%d')
    local date_v1_1=$(date -d "+6 months" '+%Y-%m-%d' 2>/dev/null || date -v+6m '+%Y-%m-%d')
    local date_v2_0=$(date -d "+12 months" '+%Y-%m-%d' 2>/dev/null || date -v+12m '+%Y-%m-%d')
    
    # Version milestones
    create_milestone "v0.3.0" "Initial Docker implementation with basic server functionality" ""
    create_milestone "v0.4.0" "Enhanced configuration and management scripts" ""
    create_milestone "v0.5.0" "Automated backups and monitoring" ""
    create_milestone "v1.0.0" "First stable release with full feature set" "$date_v1_0"
    create_milestone "v1.1.0" "Performance optimizations and additional features" "$date_v1_1"
    create_milestone "v2.0.0" "Major enhancements and architectural improvements" "$date_v2_0"
    
    # Feature milestones
    create_milestone "Core Infrastructure" "Essential Docker setup, configuration, and deployment" ""
    create_milestone "Operations & Monitoring" "Logging, monitoring, health checks, and alerting" ""
    create_milestone "Security Hardening" "Security enhancements and vulnerability fixes" ""
    create_milestone "Documentation" "Comprehensive documentation and wiki content" ""
    create_milestone "CI/CD Pipeline" "Automated testing, building, and deployment" ""
    
    # Special milestones
    create_milestone "Backlog" "Future enhancements and ideas" ""
    create_milestone "Technical Debt" "Code refactoring and improvements" ""
}

function list_milestones() {
    log_step "Current milestones in repository:"
    echo ""
    gh milestone list --repo "$REPO"
}

function show_help() {
    cat << EOF
Usage: $0 [OPTIONS]

Setup GitHub milestones for the repository

Options:
  --help, -h     Show this help message
  --list         List current milestones in repository
  --dry-run      Show what would be created without making changes

Examples:
  $0             Create all milestones
  $0 --list      List current milestones

Prerequisites:
  - GitHub CLI (gh) must be installed
  - Must be authenticated: gh auth login
  - Must have write access to the repository

Milestones Created:
  Version Milestones:
    - v0.3.0 through v2.0.0
  
  Feature Milestones:
    - Core Infrastructure
    - Operations & Monitoring
    - Security Hardening
    - Documentation
    - CI/CD Pipeline
    - Backlog
    - Technical Debt

EOF
}

function dry_run() {
    log_info "DRY RUN MODE - Would create the following milestones:"
    echo ""
    echo "Version Milestones:"
    echo "  - v0.3.0: Initial Docker implementation"
    echo "  - v0.4.0: Enhanced configuration"
    echo "  - v0.5.0: Backups and monitoring"
    echo "  - v1.0.0: First stable release"
    echo "  - v1.1.0: Performance optimizations"
    echo "  - v2.0.0: Major enhancements"
    echo ""
    echo "Feature Milestones:"
    echo "  - Core Infrastructure"
    echo "  - Operations & Monitoring"
    echo "  - Security Hardening"
    echo "  - Documentation"
    echo "  - CI/CD Pipeline"
    echo "  - Backlog"
    echo "  - Technical Debt"
}

function main() {
    log_info "GitHub Milestones Setup for $REPO"
    echo ""
    
    check_prerequisites
    setup_milestones
    
    echo ""
    log_info "Milestone setup completed successfully!"
    echo ""
    echo "View milestones at: https://github.com/$REPO/milestones"
}

# Parse command line arguments
case "${1:-}" in
    --help|-h)
        show_help
        exit 0
        ;;
    --list)
        check_prerequisites
        list_milestones
        exit 0
        ;;
    --dry-run)
        dry_run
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
