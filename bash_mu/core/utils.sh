#!/bin/bash
# utils.sh – دوال مساعدة محسنة
# set -e removed to avoid propagating errexit into interactive shells

print_msg() {
    local color="$1" message="$2"
    echo -e "${color}${message}${RESET}"
}

# show_progress: عرض مؤشر تقدم حقيقي يراقب PID العملية
show_progress() {
    local pid=$1
    local delay=0.1
    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    local i=0
    printf " "
    while kill -0 $pid 2>/dev/null; do
        printf "\b${spinstr:$i:1}"
        i=$(( (i+1) % ${#spinstr} ))
        sleep $delay
    done
    printf "\b✅"
}

# print_icon: طباعة قائمة من العناصر مع أيقونة ولون (موحدة)
print_icon() {
    local icon="$1"; shift
    local item
    for item in "$@"; do
        printf '%b %s\033[0m\n' "$icon" "$item"
    done
}

should_exclude_path() {
    local path="$1"
    local exclude="${FS_EXCLUDE_PATHS:-/proc /sys /dev /run /tmp /snap /lost+found}"
    for ex in $exclude; do
        [[ "$path" == "$ex" || "$path" == "$ex"/* ]] && return 0
    done
    return 1
}
