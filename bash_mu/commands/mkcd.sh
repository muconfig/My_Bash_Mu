#!/bin/bash
# set -e removed to avoid propagating errexit into interactive shells
mkcd() {
    [[ "${1:-}" == "--help" ]] && { print_msg "$BLUE" "📂 mkcd <dir>  # إنشاء مجلد والدخول إليه"; return 0; }
    [[ -z "$1" ]] && { print_msg "$YELLOW" "Usage: mkcd <dir>"; return 1; }
    mkdir -p -- "$1" && cd -- "$1" && print_msg "$GREEN" "✅ $(pwd)" || print_msg "$RED" "❌ Failed"
}
