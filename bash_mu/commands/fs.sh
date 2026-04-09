#!/bin/bash
# fs.sh – بحث سريع مع كاش ودعم الاستبعاد
# set -e removed to avoid propagating errexit into interactive shells

fs() {
    if [[ -z "$1" ]]; then
        echo "Usage: fs <name> [ext=ext1,ext2,...] [size=+100k|-1M] [--path=/start/dir] [--exclude] [--no-cache] [--interactive]"
        echo "  --exclude  : استبعاد المسارات المحددة في FS_EXCLUDE_PATHS (مثل /proc, /sys)"
        echo "  --no-cache : تجاهل الكاش"
        echo "  --interactive: استخدام fzf للبحث التفاعلي (إذا كان متوفرًا)"
        return 1
    fi

    local name="$1"; shift
    local exts="" size_filter="" start_path="" use_exclude=false no_cache=false interactive=false
    for arg in "$@"; do
        [[ "$arg" == ext=* ]] && exts="${arg#ext=}"
        [[ "$arg" == size=* ]] && size_filter="${arg#size=}"
        [[ "$arg" == --path=* ]] && start_path="${arg#--path=}"
        [[ "$arg" == --exclude ]] && use_exclude=true
        [[ "$arg" == --no-cache ]] && no_cache=true
        [[ "$arg" == --interactive ]] && interactive=true
    done

    # بناء مفتاح الكاش
    local cache_key="fs_${name}_${exts}_${size_filter}_${start_path}_${use_exclude}"
    if [[ "$no_cache" == "false" ]]; then
        local cached=$(cache_get_json "$cache_key")
        if [[ -n "$cached" ]]; then
            echo -e "${YELLOW}📦 Using cached results (TTL: ${FS_CACHE_TTL}s)${RESET}"
            echo "$cached"
            return 0
        fi
    fi

    echo -e "${YELLOW}⚠️  Searching filesystems...${RESET}"
    local -a mount_points=()
    if [[ -n "$start_path" ]]; then
        mount_points=("$start_path")
    else
        mapfile -t mount_points < <(lsblk -nrpo MOUNTPOINT | awk 'NF' | sort -u)
        [[ ! " ${mount_points[*]} " =~ " / " ]] && mount_points=("/" "${mount_points[@]}")
        [[ ! " ${mount_points[*]} " =~ " $HOME " ]] && mount_points+=("$HOME")
    fi

    local -a results=()
    for mp in "${mount_points[@]}"; do
        [[ -d "$mp" ]] || continue
        if $use_exclude && should_exclude_path "$mp"; then
            continue
        fi
        while IFS= read -r -d '' file; do
            results+=("$file")
            # تطبيق الحد الأقصى للنتائج
            if [[ -n "$FS_MAX_RESULTS" ]] && [[ ${#results[@]} -ge $FS_MAX_RESULTS ]]; then
                echo -e "${YELLOW}⚠️ Reached max results ($FS_MAX_RESULTS), stopping early${RESET}"
                break 2
            fi
        done < <(
            find "$mp" -xdev -iname "*$name*" ${size_filter:+-size "$size_filter"} -print0 2>/dev/null
        )
    done

    # فلترة الامتداد
    if [[ -n "$exts" ]]; then
        local -a filtered=()
        IFS=',' read -r -a ext_array <<< "$exts"
        for line in "${results[@]}"; do
            local base="${line##*/}"
            for ext in "${ext_array[@]}"; do
                [[ "$base" == *."$ext" ]] && filtered+=("$line") && break
            done
        done
        results=("${filtered[@]}")
    fi

    # تصنيف النتائج
    local -a dirs=() exes=() links=() archives=() media=() files_arr=() others=()
    for line in "${results[@]}"; do
        [[ -z "$line" ]] && continue
        if [[ -L "$line" ]]; then
            links+=("$line -> $(readlink -- "$line")")
        elif [[ -d "$line" ]]; then
            dirs+=("$line")
        elif [[ -f "$line" ]]; then
            if [[ -x "$line" ]]; then
                exes+=("$line")
            elif [[ "$line" =~ \.(tar\.gz|zip|rar|tar\.bz2|tgz|tbz2|tar\.xz)$ ]]; then
                archives+=("$line")
            elif [[ "$line" =~ \.(jpg|jpeg|png|gif|pdf|mp3|mp4)$ ]]; then
                media+=("$line")
            else
                files_arr+=("$line")
            fi
        else
            others+=("$line")
        fi
    done

    # إذا كان --interactive وfzf متوفر، استخدمه
    if $interactive && command -v fzf >/dev/null 2>&1; then
        local all_results=()
        for type in dirs exes links archives media files_arr others; do
            local -n arr=$type
            all_results+=("${arr[@]}")
        done
        if [[ ${#all_results[@]} -gt 0 ]]; then
            printf '%s\n' "${all_results[@]}" | fzf --multi --preview 'ls -la {}' --bind 'enter:execute(echo {} | xclip -selection clipboard)+accept'
            return 0
        fi
    fi

    # طباعة النتائج (استخدام print_icon من utils.sh)
    print_icon "\033[1;34m📁 [DIR]\033[0m" "${dirs[@]}"
    print_icon "\033[1;32m⚡ [EXE]\033[0m" "${exes[@]}"
    print_icon "🔗 [LINK]" "${links[@]}"
    print_icon "📦 [ARCHIVE]" "${archives[@]}"
    print_icon "🖼️ [MEDIA]" "${media[@]}"
    print_icon "📄 [FILE]" "${files_arr[@]}"
    print_icon "❓ [OTHER]" "${others[@]}"

    # حفظ النتائج في الكاش (كتنسيق نصي بسيط)
    if [[ "$no_cache" == "false" ]] && [[ ${#results[@]} -gt 0 ]]; then
        local output=""
        for type in dirs exes links archives media files_arr others; do
            local -n arr=$type
            for item in "${arr[@]}"; do
                output+="$item"$'\n'
            done
        done
        cache_set_json "$cache_key" "$output"
    fi
}
