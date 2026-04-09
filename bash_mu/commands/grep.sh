#!/bin/bash
# grep.sh – Enhanced grep with colors and caching
# set -e removed to avoid propagating errexit into interactive shells

grep_enhanced() {
    [[ "${1:-}" == "--help" ]] && { print_msg "$BLUE" "🔍 grep_enhanced [options] <pattern> [files...]\n  -i: case insensitive | -r: recursive | -n: line numbers | --no-cache: skip cache"; return 0; }

    local pattern="" files=() case_insensitive=false recursive=false line_numbers=false no_cache=false
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -i) case_insensitive=true ;;
            -r) recursive=true ;;
            -n) line_numbers=true ;;
            --no-cache) no_cache=true ;;
            --) shift; break ;;
            -*) return 1 ;;
            *) if [[ -z "$pattern" ]]; then pattern="$1"; else files+=("$1"); fi ;;
        esac
        shift
    done

    [[ -z "$pattern" ]] && { print_msg "$RED" "Usage: grep_enhanced <pattern> [files...]"; return 1; }

    local grep_opts=""
    $case_insensitive && grep_opts+=" -i"
    $recursive && grep_opts+=" -r"
    $line_numbers && grep_opts+=" -n"

    if [[ ${#files[@]} -eq 0 ]]; then
        files=(".")
    fi

    local cache_key="grep_${pattern}_${case_insensitive}_${recursive}_${line_numbers}_${files[*]}"
    if [[ "$no_cache" == "false" ]]; then
        local cached=$(cache_get_json "$cache_key")
        if [[ -n "$cached" ]]; then
            echo -e "${YELLOW}📦 Using cached results${RESET}"
            echo "$cached"
            return 0
        fi
    fi

    echo -e "${YELLOW}🔍 Searching...${RESET}"
    local output
    output=$(grep --color=always $grep_opts "$pattern" "${files[@]}" 2>/dev/null || true)

    if [[ -n "$output" ]]; then
        echo "$output"
        if [[ "$no_cache" == "false" ]]; then
            cache_set_json "$cache_key" "$output"
        fi
    else
        print_msg "$BLUE" "No matches found."
    fi
}