#!/bin/bash
dls() {
    # set -e removed to avoid propagating errexit into interactive shells
    if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
        print_msg "$BLUE" "📁 dls [خيارات] [ملفات...]"
        print_msg "$CYAN" "  -a: عرض المخفي | -lh: عرض مفصل | --help: مساعدة"
        return 0
    fi
    local show_all=false long_format=false
    local files=()
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -a) show_all=true ;; -lh|--long-human) long_format=true ;; --) shift; break ;; -*) return 1 ;; *) break ;;
        esac; shift
    done
    if [[ $# -eq 0 ]]; then
        shopt -s nullglob dotglob
        if $show_all; then
            for f in .* *; do [[ "$f" != "." && "$f" != ".." ]] && files+=("$f"); done
        else files=(*)
        fi; shopt -u nullglob dotglob
    else files=("$@"); fi
    for f in "${files[@]}"; do
        [[ -e "$f" || -L "$f" ]] || continue
        if [[ -d "$f" ]]; then icon="$ICON_DIR"; color="${DLS_COLOR_DIR:-\033[1;34m}"
        elif [[ -L "$f" ]]; then icon="$ICON_LINK"; color=""
        elif [[ -f "$f" && -x "$f" ]]; then icon="$ICON_EXE"; color="${DLS_COLOR_EXE:-\033[1;32m}"
        elif [[ "$f" =~ \.(tar\.gz|zip|rar|7z|zst)$ ]]; then icon="$ICON_ARCHIVE"; color=""
        elif [[ "$f" =~ \.(jpg|jpeg|png|gif|pdf|mp3|mp4)$ ]]; then icon="$ICON_MEDIA"; color=""
        else icon="$ICON_FILE"; color=""
        fi
        if $long_format; then ls -ldh -- "$f" 2>/dev/null | awk -v ic="$icon" '{print ic, $0}'
        else printf "%b %s${RESET}\n" "$color$icon" "$f"
        fi
    done
}
