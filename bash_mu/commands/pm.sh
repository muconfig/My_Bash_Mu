#!/bin/bash
# pm.sh – Smart Package Manager (DNF + Flatpak + Local DB)

FLATPAK_DB="${FLATPAK_DB:-flatpak_db.txt}"

declare -A PKG_INFO=(
    [vlc]="Media player"
    [spotify]="Music streaming"
    [git]="Version control system"
    [firefox]="Web browser"
    [valuta]="Currency converter"
)

declare -A FLATPAK_IDS=(
    [valuta]="io.github.idevecore.Valuta"
    [spotify]="com.spotify.Client"
    [vlc]="org.videolan.VLC"
    [firefox]="org.mozilla.firefox"
)

PM_DRY_RUN="${PM_DRY_RUN:-false}"
PM_DEBUG="${PM_DEBUG:-false}"

debug() { [[ "$PM_DEBUG" == "true" ]] && echo "🔧 [DEBUG] $*" >&2; }

# 🔍 استخراج Flatpak ID
get_flatpak_id() {

    local pkg=$(echo "$1" | tr '[:upper:]' '[:lower:]')
    local id=""

    # 1️⃣ القاموس الثابت
    if [[ -n "${FLATPAK_IDS[$pkg]:-}" ]]; then
        debug "Using static ID"
        echo "${FLATPAK_IDS[$pkg]}"
        return 0
    fi

    # 2️⃣ البحث في قاعدة البيانات
    if [[ -f "$FLATPAK_DB" ]]; then

        id=$(grep -i "^$pkg " "$FLATPAK_DB" | head -n1 | awk -F'|' '{print $2}' | xargs)

        if [[ -n "$id" ]]; then
            debug "Found in DB: $id"
            echo "$id"
            return 0
        fi
    fi

    # 3️⃣ fallback للبحث المباشر
    debug "Searching flatpak repo..."

    NO_COLOR=1 id=$(flatpak search "$pkg" --columns=application 2>/dev/null \
        | sed '1d' \
        | head -n1 \
        | tr -d '[:space:]')

    if [[ -n "$id" ]]; then
        debug "Found via search: $id"
        echo "$id"
        return 0
    fi

    return 1
}

# 🔎 البحث
pm_search() {

    local pkg="$1"

    echo "🔎 Local DB:"
    if [[ -f "$FLATPAK_DB" ]]; then
        grep -i "$pkg" "$FLATPAK_DB" | head -10 || echo "   None"
    fi

    echo
    echo "🔎 DNF:"
    dnf search "$pkg" 2>/dev/null || echo "   None"

    echo
    echo "📦 Flatpak:"
    NO_COLOR=1 flatpak search "$pkg" 2>/dev/null || echo "   None"
}

# 📥 التثبيت
pm_install() {

    for pkg in "$@"; do

        echo "📦 Installing: $pkg"

        # هل مثبت عبر dnf
        if rpm -q "$pkg" &>/dev/null; then
            echo "✅ $pkg already installed (DNF)"
            continue
        fi

        # البحث عن flatpak id
        fid=$(get_flatpak_id "$pkg")

        if [[ -n "$fid" ]]; then

            if flatpak info "$fid" &>/dev/null; then
                echo "✅ $pkg already installed (Flatpak)"
            else
                echo "📥 Installing via Flatpak: $fid"
                [[ "$PM_DRY_RUN" == "false" ]] && flatpak install -y flathub "$fid"
            fi

        else
            echo "📥 Installing via DNF: $pkg"
            [[ "$PM_DRY_RUN" == "false" ]] && sudo dnf install -y "$pkg"
        fi

    done
}

# 🗑️ الحذف
pm_remove() {

    for pkg in "$@"; do

        if rpm -q "$pkg" &>/dev/null; then
            echo "🗑️ Removing $pkg (DNF)"
            sudo dnf remove -y "$pkg"
        fi

        fid=$(get_flatpak_id "$pkg")

        if [[ -n "$fid" ]]; then
            if flatpak info "$fid" &>/dev/null; then
                echo "🗑️ Removing $fid (Flatpak)"
                flatpak uninstall -y "$fid"
            fi
        fi

    done
}

# ℹ️ المعلومات
pm_info() {

    for pkg in "$@"; do

        echo "====== $pkg ======"

        [[ -n "${PKG_INFO[$pkg]:-}" ]] && echo "📝 ${PKG_INFO[$pkg]}"

        echo
        echo "🔹 DNF:"
        dnf info "$pkg" 2>/dev/null | head -8 || echo "Not found"

        echo
        echo "🔹 Flatpak:"
        fid=$(get_flatpak_id "$pkg")

        if [[ -n "$fid" ]]; then
            flatpak info "$fid" 2>/dev/null | head -8
        else
            echo "Not found"
        fi

        echo
    done
}

# 📦 الدالة الرئيسية
pm() {

    case "$1" in

        install)
            shift
            pm_install "$@"
        ;;

        remove)
            shift
            pm_remove "$@"
        ;;

        search)
            shift
            pm_search "$1"
        ;;

        info)
            shift
            pm_info "$@"
        ;;

        *)
            echo "Usage:"
            echo "pm install <pkg>"
            echo "pm remove <pkg>"
            echo "pm search <pkg>"
            echo "pm info <pkg>"
        ;;

    esac
}

# تشغيل السكريبت مباشرة
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    pm "$@"
fi
