#!/bin/bash
#
# Manual Issue Triage Script
#
# This script helps maintainers manually triage issues by providing
# an interactive interface to review, label, and assign issues.
#
# Usage:
#   ./scripts/triage-issues.sh [options]
#
# Options:
#   --list              List all issues needing triage
#   --auto              Automatically triage based on keywords
#   --issue NUMBER      Triage specific issue number
#   --help              Show this help message
#
# Examples:
#   ./scripts/triage-issues.sh --list
#   ./scripts/triage-issues.sh --auto
#   ./scripts/triage-issues.sh --issue 42
#

set -e

# Configuration
REPO="crashtechie/hytale-server"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_header() {
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
}

# Show help
show_help() {
    grep '^#' "$0" | grep -v '#!/bin/bash' | sed 's/^# \?//'
    exit 0
}

# Check prerequisites
check_prerequisites() {
    if ! command -v gh &> /dev/null; then
        print_error "GitHub CLI (gh) is not installed"
        print_info "Install from: https://cli.github.com/"
        exit 1
    fi
    
    if ! gh auth status &> /dev/null; then
        print_error "GitHub CLI is not authenticated"
        print_info "Run: gh auth login"
        exit 1
    fi
}

# List issues needing triage
list_triage_issues() {
    print_header "Issues Needing Triage"
    
    gh issue list \
        --repo "$REPO" \
        --label "needs-triage" \
        --state open \
        --json number,title,author,createdAt,labels \
        --template '{{range .}}{{printf "#%v" .number | color "cyan"}} {{.title | color "white"}}
  Author: {{.author.login | color "yellow"}} | Created: {{timeago .createdAt}}
  Labels: {{range .labels}}{{.name | color "blue"}} {{end}}
{{"\n"}}{{end}}'
}

# Auto-triage issues based on keywords
auto_triage() {
    print_header "Auto-Triaging Issues"
    
    # Get all issues with needs-triage label
    issues=$(gh issue list \
        --repo "$REPO" \
        --label "needs-triage" \
        --state open \
        --json number,title,body \
        --jq '.[] | @json')
    
    if [ -z "$issues" ]; then
        print_info "No issues need triage"
        return
    fi
    
    echo "$issues" | while IFS= read -r issue_json; do
        number=$(echo "$issue_json" | jq -r '.number')
        title=$(echo "$issue_json" | jq -r '.title' | tr '[:upper:]' '[:lower:]')
        body=$(echo "$issue_json" | jq -r '.body // ""' | tr '[:upper:]' '[:lower:]')
        
        print_info "Triaging issue #$number..."
        
        labels=()
        
        # Component detection
        if [[ "$title" =~ docker|dockerfile|container ]] || [[ "$body" =~ docker|dockerfile|container ]]; then
            labels+=("component:docker")
        fi
        if [[ "$title" =~ server ]] || [[ "$body" =~ "hytale server" ]]; then
            labels+=("component:server")
        fi
        if [[ "$title" =~ script|bash|shell ]] || [[ "$body" =~ script|bash|shell ]]; then
            labels+=("component:scripts")
        fi
        if [[ "$title" =~ ci|cd|pipeline ]] || [[ "$body" =~ "github actions"|pipeline ]]; then
            labels+=("component:ci-cd")
        fi
        if [[ "$title" =~ wiki|documentation|docs ]] || [[ "$body" =~ wiki|documentation|docs ]]; then
            labels+=("component:wiki")
        fi
        if [[ "$title" =~ backup|restore ]] || [[ "$body" =~ backup|restore ]]; then
            labels+=("component:backup")
        fi
        
        # Type detection
        if [[ "$title" =~ bug|error|crash|fail ]]; then
            labels+=("bug")
        elif [[ "$title" =~ feature|add|implement ]]; then
            labels+=("enhancement")
        elif [[ "$title" =~ doc|readme ]]; then
            labels+=("documentation")
        elif [[ "$title" =~ security|vulnerability|cve ]]; then
            labels+=("security")
        elif [[ "$title" =~ performance|slow|optimize ]]; then
            labels+=("performance")
        fi
        
        # Priority detection
        if [[ "$title" =~ critical|urgent ]] || [[ "$body" =~ "production down"|"data loss" ]]; then
            labels+=("priority:critical")
        elif [[ "$title" =~ important ]] || [[ "$body" =~ blocking ]]; then
            labels+=("priority:high")
        fi
        
        # Security gets high priority
        if [[ " ${labels[@]} " =~ " security " ]]; then
            if [[ ! " ${labels[@]} " =~ " priority:critical " ]] && [[ ! " ${labels[@]} " =~ " priority:high " ]]; then
                labels+=("priority:high")
            fi
        fi
        
        # Special labels
        if [[ "$title" =~ breaking ]] || [[ "$body" =~ "breaking change" ]]; then
            labels+=("breaking-change")
        fi
        if [[ "$title" =~ question|"how to"|help ]]; then
            labels+=("question")
        fi
        
        # Add labels if any were detected
        if [ ${#labels[@]} -gt 0 ]; then
            label_str=$(IFS=,; echo "${labels[*]}")
            gh issue edit "$number" --repo "$REPO" --add-label "$label_str"
            print_success "Added labels to #$number: ${labels[*]}"
        else
            print_warning "No automatic labels detected for #$number"
        fi
    done
    
    print_success "Auto-triage completed"
}

# Interactive triage for specific issue
triage_issue() {
    local issue_number=$1
    
    print_header "Triaging Issue #$issue_number"
    
    # Get issue details
    issue_data=$(gh issue view "$issue_number" \
        --repo "$REPO" \
        --json number,title,body,author,labels,state)
    
    title=$(echo "$issue_data" | jq -r '.title')
    author=$(echo "$issue_data" | jq -r '.author.login')
    state=$(echo "$issue_data" | jq -r '.state')
    current_labels=$(echo "$issue_data" | jq -r '.labels[].name' | tr '\n' ' ')
    
    echo ""
    echo -e "${CYAN}Title:${NC} $title"
    echo -e "${CYAN}Author:${NC} $author"
    echo -e "${CYAN}State:${NC} $state"
    echo -e "${CYAN}Current Labels:${NC} $current_labels"
    echo ""
    
    # Show issue body
    echo -e "${CYAN}Description:${NC}"
    echo "$issue_data" | jq -r '.body' | head -20
    echo ""
    
    # Interactive labeling
    echo -e "${YELLOW}Select labels to add (space-separated numbers, or 'done' to finish):${NC}"
    echo ""
    echo "Type Labels:"
    echo "  1) bug"
    echo "  2) enhancement"
    echo "  3) documentation"
    echo "  4) security"
    echo "  5) performance"
    echo "  6) refactor"
    echo ""
    echo "Component Labels:"
    echo "  7) component:docker"
    echo "  8) component:server"
    echo "  9) component:scripts"
    echo "  10) component:ci-cd"
    echo "  11) component:wiki"
    echo "  12) component:backup"
    echo ""
    echo "Priority Labels:"
    echo "  13) priority:critical"
    echo "  14) priority:high"
    echo "  15) priority:medium"
    echo "  16) priority:low"
    echo ""
    echo "Effort Labels:"
    echo "  17) effort:small"
    echo "  18) effort:medium"
    echo "  19) effort:large"
    echo ""
    echo "Special Labels:"
    echo "  20) breaking-change"
    echo "  21) good-first-issue"
    echo "  22) help-wanted"
    echo "  23) question"
    echo ""
    
    read -p "Enter label numbers (or 'done'): " -r label_input
    
    if [ "$label_input" != "done" ]; then
        labels=()
        for num in $label_input; do
            case $num in
                1) labels+=("bug") ;;
                2) labels+=("enhancement") ;;
                3) labels+=("documentation") ;;
                4) labels+=("security") ;;
                5) labels+=("performance") ;;
                6) labels+=("refactor") ;;
                7) labels+=("component:docker") ;;
                8) labels+=("component:server") ;;
                9) labels+=("component:scripts") ;;
                10) labels+=("component:ci-cd") ;;
                11) labels+=("component:wiki") ;;
                12) labels+=("component:backup") ;;
                13) labels+=("priority:critical") ;;
                14) labels+=("priority:high") ;;
                15) labels+=("priority:medium") ;;
                16) labels+=("priority:low") ;;
                17) labels+=("effort:small") ;;
                18) labels+=("effort:medium") ;;
                19) labels+=("effort:large") ;;
                20) labels+=("breaking-change") ;;
                21) labels+=("good-first-issue") ;;
                22) labels+=("help-wanted") ;;
                23) labels+=("question") ;;
                *) print_warning "Unknown label number: $num" ;;
            esac
        done
        
        if [ ${#labels[@]} -gt 0 ]; then
            label_str=$(IFS=,; echo "${labels[*]}")
            gh issue edit "$issue_number" --repo "$REPO" --add-label "$label_str"
            print_success "Added labels: ${labels[*]}"
        fi
    fi
    
    # Remove needs-triage label
    echo ""
    read -p "Remove 'needs-triage' label? (y/n): " -r remove_triage
    if [[ $remove_triage =~ ^[Yy]$ ]]; then
        gh issue edit "$issue_number" --repo "$REPO" --remove-label "needs-triage"
        print_success "Removed 'needs-triage' label"
    fi
    
    # Assign to milestone
    echo ""
    read -p "Assign to milestone? (enter milestone name or press Enter to skip): " -r milestone
    if [ -n "$milestone" ]; then
        gh issue edit "$issue_number" --repo "$REPO" --milestone "$milestone"
        print_success "Assigned to milestone: $milestone"
    fi
    
    # Assign to user
    echo ""
    read -p "Assign to user? (enter username or press Enter to skip): " -r assignee
    if [ -n "$assignee" ]; then
        gh issue edit "$issue_number" --repo "$REPO" --add-assignee "$assignee"
        print_success "Assigned to: $assignee"
    fi
    
    print_success "Triage completed for issue #$issue_number"
}

# Main function
main() {
    check_prerequisites
    
    case "${1:-}" in
        --list)
            list_triage_issues
            ;;
        --auto)
            auto_triage
            ;;
        --issue)
            if [ -z "${2:-}" ]; then
                print_error "Issue number required"
                show_help
            fi
            triage_issue "$2"
            ;;
        --help)
            show_help
            ;;
        *)
            print_error "Invalid option: ${1:-}"
            show_help
            ;;
    esac
}

main "$@"
