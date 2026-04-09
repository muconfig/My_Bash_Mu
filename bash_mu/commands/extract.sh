#!/bin/bash
# extract.sh – فك ضغط مع دعم مجلد الهدف
# set -e removed to avoid propagating errexit into interactive shells

extract() {
    [[ "${1:-}" == "--help" ]] && { print_msg "$BLUE" "📦 extract [-d target_dir] <archive>"; return 0; }
    local target_dir="."
    local file=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -d|--dir) target_dir="$2"; shift 2 ;;
            *) file="$1"; shift ;;
        esac
    done
    [[ -z "$file" ]] && { print_msg "$RED" "Usage: extract [-d dir] <archive>"; return 1; }
    [[ ! -f "$file" ]] && { print_msg "$RED" "❌ Not a file: $file"; return 1; }
    mkdir -p "$target_dir" || return 1
    print_msg "$GREEN" "🔄 Extracting: $file → $target_dir"
    case "$file" in
        *.tar.bz2|*.tbz2) tar xjf "$file" -C "$target_dir" ;;
        *.tar.gz|*.tgz)   tar xzf "$file" -C "$target_dir" ;;
        *.tar.xz)         tar xJf "$file" -C "$target_dir" ;;
        *.tar.zst|*.zst)  command -v tar &>/dev/null && tar --zstd -xf "$file" -C "$target_dir" 2>/dev/null || { command -v unzstd &>/dev/null && unzstd "$file" -o "$target_dir/${file%.zst}" || print_msg "$RED" "❌ Install zstd"; } ;;
        *.bz2)            bunzip2 -c "$file" > "$target_dir/${file%.bz2}" ;;
        *.gz)             gunzip -c "$file" > "$target_dir/${file%.gz}" ;;
        *.tar)            tar xf "$file" -C "$target_dir" ;;
        *.zip)            unzip -q "$file" -d "$target_dir" ;;
        *.rar)            command -v unrar &>/dev/null && unrar x -q "$file" "$target_dir/" || print_msg "$RED" "❌ Install unrar" ;;
        *.7z)             command -v 7z &>/dev/null && 7z x -q "$file" -o"$target_dir" || print_msg "$RED" "❌ Install p7zip" ;;
        *.deb)
            command -v ar &>/dev/null || { print_msg "$RED" "❌ ar missing"; return 1; }
            local deb_dir="$target_dir/${file%.deb}"
            mkdir -p "$deb_dir"
            (cd "$deb_dir" && ar x "../$file" 2>/dev/null)
            for f in "$deb_dir"/data.tar.*; do
                [[ -f "$f" ]] && tar -xf "$f" -C "$deb_dir" 2>/dev/null
            done
            print_msg "$GREEN" "✅ Extracted to $deb_dir"
            return 0
            ;;
        *.AppImage) chmod +x "$file"; "$file" "$@"; return $? ;;
        *) print_msg "$RED" "❌ Unsupported format"; return 1 ;;
    esac
    [[ $? -eq 0 ]] && print_msg "$GREEN" "✅ Done"
}
