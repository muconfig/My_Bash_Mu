#!/bin/bash
# cache.sh – نظام كاش محسن
# set -e removed to avoid propagating errexit into interactive shells

cache_get() {
    local key="$1"
    [[ -f "$FS_CACHE_FILE" ]] || return 1
    # قراءة جميع الإدخالات، والتحقق من صلاحية كل إدخال حسب الطابع الزمني للسطر
    local line
    while IFS= read -r line; do
        local k="${line%%^*}"; local ts="${line#*^}"; ts="${ts%%^*}"; local val="${line##*^}"
        if [[ "$k" == "$key" ]]; then
            if (( $(date +%s) - ts < FS_CACHE_TTL )); then
                echo "$val"
                return 0
            else
                # حذف الإدخال منتهي الصلاحية
                sed -i "/^${key}^/d" "$FS_CACHE_FILE" 2>/dev/null
                return 1
            fi
        fi
    done < "$FS_CACHE_FILE"
    return 1
}

cache_set() {
    local key="$1" value="$2"
    mkdir -p "$(dirname "$FS_CACHE_FILE")"
    touch "$FS_CACHE_FILE"
    # حذف الإدخال القديم أولاً بطريقة آمنة من أحرف regex
    awk -v prefix="${key}^" 'substr($0,1,length(prefix)) != prefix' "$FS_CACHE_FILE" > "${FS_CACHE_FILE}.tmp" && mv "${FS_CACHE_FILE}.tmp" "$FS_CACHE_FILE"
    echo "${key}^$(date +%s)^${value}" >> "$FS_CACHE_FILE"
}

cache_clear() {
    rm -f "$FS_CACHE_FILE" 2>/dev/null
    print_msg "$BLUE" "🗑️ Cache cleared"
}

# تحسين: استخدام JSON إذا كان jq متوفرًا
if [[ "$USE_JSON_CACHE" == "true" ]] || ([[ "$USE_JSON_CACHE" == "auto" ]] && command -v jq >/dev/null 2>&1); then
    USE_JSON=true
else
    USE_JSON=false
fi

cache_get_json() {
    local key="$1"
    if $USE_JSON && [[ -f "$FS_CACHE_FILE" ]]; then
        local value
        local ts
        value=$(jq -r --arg key "$key" '.[$key].value // empty' "$FS_CACHE_FILE" 2>/dev/null) || return 1
        ts=$(jq -r --arg key "$key" '.[$key].ts // empty' "$FS_CACHE_FILE" 2>/dev/null) || return 1
        [[ -z "$ts" ]] && return 1
        if (( $(date +%s) - ts < FS_CACHE_TTL )); then
            echo "$value"
            return 0
        fi
    fi
    return 1
}

cache_set_json() {
    local key="$1" value="$2"
    mkdir -p "$(dirname "$FS_CACHE_FILE")"
    if $USE_JSON; then
        local ts
        ts=$(date +%s)
        if [[ -f "$FS_CACHE_FILE" ]]; then
            jq --arg key "$key" --arg value "$value" --arg ts "$ts" '.[$key] = {value: $value, ts: ($ts|tonumber)}' "$FS_CACHE_FILE" > "${FS_CACHE_FILE}.tmp" && mv "${FS_CACHE_FILE}.tmp" "$FS_CACHE_FILE"
        else
            jq -n --arg key "$key" --arg value "$value" --arg ts "$ts" '{($key): {value: $value, ts: ($ts|tonumber)}}' > "$FS_CACHE_FILE"
        fi
    else
        cache_set "$key" "$value"
    fi
}
