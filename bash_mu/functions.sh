#!/bin/bash
# ============================
# functions.sh - Smart Loader
# ============================
# Exit on error only in non-interactive mode
if [[ ! $- == *i* ]]; then
    set -e
fi
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1️⃣ تحميل النواة الأساسية
source "$SCRIPT_DIR/core/colors.sh"
source "$SCRIPT_DIR/core/utils.sh"

# 2️⃣ تحميل الإعدادات (الافتراضي ثم المخصص)
[[ -f "$SCRIPT_DIR/config/defaults.conf" ]] && source "$SCRIPT_DIR/config/defaults.conf"
[[ -f ~/.functions_config ]] && source ~/.functions_config

# 3️⃣ تحميل كاش وموارد أخرى بعد الإعدادات
source "$SCRIPT_DIR/core/cache.sh"

# 3️⃣ تحميل جميع الأوامر تلقائيًا
for cmd_file in "$SCRIPT_DIR/commands/"*.sh; do
    [[ -f "$cmd_file" ]] && source "$cmd_file"
done

# 4️⃣ تحميل الإكمال التلقائي
[[ -f "$SCRIPT_DIR/completion/completion.sh" ]] && source "$SCRIPT_DIR/completion/completion.sh"

# 4️⃣ التعامل مع التنفيذ المباشر
_is_sourced() {
    [[ "${BASH_SOURCE[0]}" != "${0}" ]]
}

if [[ "${1:-}" == "--self-test" ]]; then
    bash "$SCRIPT_DIR/tests/self-test.sh"
    if _is_sourced; then
        return $?
    else
        exit $?
    fi
elif [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    functions-doc
    if _is_sourced; then
        return 0
    else
        exit 0
    fi
elif [[ "${1:-}" == "--welcome" ]]; then
    functions-welcome
    if _is_sourced; then
        return 0
    else
        exit 0
    fi
fi

