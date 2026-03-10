#!/bin/bash
set -euo pipefail

# GitHub Labels Setup Script
# Creates labels defined in .github/labels.yml

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
readonly LABELS_FILE="$PROJECT_ROOT/.github/labels.yml"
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
    
    if [[ ! -f "$LABELS_FILE" ]]; then
        log_error "Labels file not found: $LABELS_FILE"
        exit 1
    fi
    
    log_info "Prerequisites check passed"
}

function parse_yaml() {
    local file="$1"
    local current_name=""
    local current_color=""
    local current_description=""
    
    while IFS= read -r line; do
        # Skip comments and empty lines
        [[ "$line" =~ ^#.*$ ]] && continue
        [[ -z "$line" ]] && continue
        
        # Parse name
        if [[ "$line" =~ ^-[[:space:]]*name:[[:space:]]*(.+)$ ]]; then
            # Output previous label if exists
            if [[ -n "$current_name" ]]; then
                echo "$current_name|$current_color|$current_description"
            fi
            current_name="${BASH_REMATCH[1]}"
            current_color=""
            current_description=""
        # Parse color
        elif [[ "$line" =~ ^[[:space:]]*color:[[:space:]]*(.+)$ ]]; then
            current_color="${BASH_REMATCH[1]}"
        # Parse description
        elif [[ "$line" =~ ^[[:space:]]*description:[[:space:]]*(.+)$ ]]; then
            current_description="${BASH_REMATCH[1]}"
        fi
    done < "$file"
    
    # Output last label
    if [[ -n "$current_name" ]]; then
        echo "$current_name|$current_color|$current_description"
    fi
}

function create_label() {
    local name="$1"
    local color="$2"
    local description="$3"
    
    if gh label list --repo "$REPO" --json name --jq '.[].name' | grep -q "^${name}$"; then
        log_warn "Label already exists: $name (updating...)"
        if gh label edit "$name" --repo "$REPO" --color "$color" --description "$description" 2>/dev/null; then
            log_info "Updated: $name"
        else
            log_error "Failed to update: $name"
        fi
    else
        if gh label create "$name" --repo "$REPO" --color "$color" --description "$description" 2>/dev/null; then
            log_info "Created: $name"
        else
            log_error "Failed to create: $name"
        fi
    fi
}

function create_all_labels() {
    log_step "Creating labels from $LABELS_FILE..."
    echo ""
    
    local count=0
    while IFS='|' read -r name color description; do
        create_label "$name" "$color" "$description"
        ((count++))
    done < <(parse_yaml "$LABELS_FILE")
    
    echo ""
    log_info "Processed $count labels"
}

function list_labels() {
    log_step "Current labels in repository:"
    echo ""
    gh label list --repo "$REPO"
}

function delete_default_labels() {
    log_step "Deleting default GitHub labels..."
    
    local default_labels=(
        "bug"
        "documentation"
        "duplicate"
        "enhancement"
        "good first issue"
        "help wanted"
        "invalid"
        "question"
        "wontfix"
    )
    
    for label in "${default_labels[@]}"; do
        if gh label list --repo "$REPO" --json name --jq '.[].name' | grep -q "^${label}$"; then
            if gh label delete "$label" --repo "$REPO" --yes 2>/dev/null; then
                log_info "Deleted default label: $label"
            fi
        fi
    done
}

function show_help() {
    cat << EOF
Usage: $0 [OPTIONS]

Setup GitHub labels for the repository from .github/labels.yml

Options:
  --help, -h              Show this help message
  --list                  List current labels in repository
  --delete-defaults       Delete default GitHub labels before creating new ones
  --dry-run              Show what would be created without making changes

Examples:
  $0                      Create/update all labels
  $0 --list              List current labels
  $0 --delete-defaults   Remove default labels and create new ones

Prerequisites:
  - GitHub CLI (gh) must be installed
  - Must be authenticated: gh auth login
  - Must have write access to the repository

EOF
}

function main() {
    log_info "GitHub Labels Setup for $REPO"
    echo ""
    
    check_prerequisites
    create_all_labels
    
    echo ""
    log_info "Label setup completed successfully!"
    echo ""
    echo "View labels at: https://github.com/$REPO/labels"
}

# Parse command line arguments
case "${1:-}" in
    --help|-h)
        show_help
        exit 0
        ;;
    --list)
        check_prerequisites
        list_labels
        exit 0
        ;;
    --delete-defaults)
        check_prerequisites
        delete_default_labels
        create_all_labels
        exit 0
        ;;
    --dry-run)
        log_info "DRY RUN MODE - Parsing labels file"
        echo ""
        parse_yaml "$LABELS_FILE" | while IFS='|' read -r name color description; do
            echo "Would create: $name (#$color) - $description"
        done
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
