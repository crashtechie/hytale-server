#!/bin/bash
set -euo pipefail

# GitHub Issues Setup Script
# Complete setup for labels, milestones, and issue templates

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

function show_banner() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║     GitHub Issues Setup - Hytale Server Docker             ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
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
    echo ""
}

function setup_labels() {
    log_step "Setting up labels..."
    
    if [[ -x "$SCRIPT_DIR/setup-github-labels.sh" ]]; then
        "$SCRIPT_DIR/setup-github-labels.sh"
    else
        log_error "Label setup script not found or not executable"
        return 1
    fi
}

function setup_milestones() {
    log_step "Setting up milestones..."
    echo ""
    
    if [[ -x "$SCRIPT_DIR/setup-github-milestones.sh" ]]; then
        "$SCRIPT_DIR/setup-github-milestones.sh"
    else
        log_error "Milestone setup script not found or not executable"
        return 1
    fi
}

function verify_templates() {
    log_step "Verifying issue templates..."
    
    local templates_dir="$SCRIPT_DIR/../.github/ISSUE_TEMPLATE"
    
    if [[ ! -d "$templates_dir" ]]; then
        log_error "Issue templates directory not found"
        return 1
    fi
    
    local required_templates=(
        "bug_report.yml"
        "feature_request.yml"
        "config.yml"
    )
    
    local missing=0
    for template in "${required_templates[@]}"; do
        if [[ -f "$templates_dir/$template" ]]; then
            log_info "Found: $template"
        else
            log_error "Missing: $template"
            ((missing++))
        fi
    done
    
    if [[ $missing -gt 0 ]]; then
        log_error "$missing template(s) missing"
        return 1
    fi
    
    log_info "All issue templates verified"
    echo ""
}

function show_summary() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                    Setup Complete!                         ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    log_info "GitHub Issues system is now configured"
    echo ""
    echo "Resources:"
    echo "  📋 Issues:     https://github.com/$REPO/issues"
    echo "  🏷️  Labels:     https://github.com/$REPO/labels"
    echo "  🎯 Milestones: https://github.com/$REPO/milestones"
    echo ""
    echo "Next Steps:"
    echo "  1. Review labels and milestones in GitHub"
    echo "  2. Adjust milestone due dates as needed"
    echo "  3. Create your first issue to test templates"
    echo "  4. Configure GitHub Projects for issue tracking (optional)"
    echo ""
}

function show_help() {
    cat << EOF
Usage: $0 [OPTIONS]

Complete setup for GitHub Issues including labels, milestones, and templates

Options:
  --help, -h          Show this help message
  --labels-only       Setup labels only
  --milestones-only   Setup milestones only
  --verify-only       Verify templates without creating labels/milestones

Examples:
  $0                  Complete setup (labels + milestones + verify templates)
  $0 --labels-only    Setup labels only
  $0 --verify-only    Verify issue templates are present

Prerequisites:
  - GitHub CLI (gh) must be installed
  - Must be authenticated: gh auth login
  - Must have write access to the repository

What This Script Does:
  1. Verifies GitHub CLI is installed and authenticated
  2. Creates comprehensive label system from .github/labels.yml
  3. Creates project milestones for version tracking
  4. Verifies issue templates are present
  5. Provides summary with links to GitHub resources

EOF
}

function main() {
    show_banner
    check_prerequisites
    verify_templates
    setup_labels
    echo ""
    setup_milestones
    show_summary
}

# Parse command line arguments
case "${1:-}" in
    --help|-h)
        show_help
        exit 0
        ;;
    --labels-only)
        show_banner
        check_prerequisites
        setup_labels
        log_info "Labels setup completed"
        exit 0
        ;;
    --milestones-only)
        show_banner
        check_prerequisites
        setup_milestones
        log_info "Milestones setup completed"
        exit 0
        ;;
    --verify-only)
        show_banner
        verify_templates
        log_info "Template verification completed"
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
