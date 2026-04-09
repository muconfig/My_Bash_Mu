#!/bin/bash
# set -e removed to avoid propagating errexit into interactive shells
functions-doc() {
    cat << EOF
${BLUE}📚 functions-suite Commands:${RESET}
${CYAN}🔹 dls [opts] [files]    ${RESET}  # عرض ملون بأيقونات
${CYAN}🔹 pm {i|r|s|info} <pkg>${RESET}  # مدير حزم DNF+Flatpak
${CYAN}🔹 mkcd <dir>           ${RESET}  # إنشاء مجلد والدخول
${CYAN}🔹 extract [-d dir] <archive> ${RESET}# فك ضغط ذكي مع مجلد هدف
${CYAN}🔹 fs <name> [ext=] [size=] [--path=] [--exclude] [--no-cache] [--interactive] ${RESET}# بحث شامل مع كاش وfzf تفاعلي
${CYAN}🔹 grep_enhanced [opts] <pattern> [files] ${RESET}# بحث نصوص محسن مع كاش
${CYAN}🔹 cache_clear          ${RESET}  # مسح كاش البحث
${YELLOW}💡 <cmd> --help | functions.sh --self-test${RESET}
EOF
}
functions-welcome() { print_msg "$GREEN" "✅ functions-suite v2.1 ready (with cache & improvements)"; }
