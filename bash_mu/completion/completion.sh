#!/bin/bash
# completion.sh – Auto-completion for functions-suite commands

# Completion for dls
_dls_completion() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    opts="-a -lh --long-human --help"

    case "$prev" in
        -a|-lh|--long-human|--help)
            # No further completion
            return 0
            ;;
        *)
            # Complete files and directories
            COMPREPLY=( $(compgen -f -- "$cur") )
            return 0
            ;;
    esac
}

# Completion for pm
_pm_completion() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    opts="install remove search info --dnf-only --flatpak-only --dry-run --help"

    case "$prev" in
        install|remove|search|info)
            # Complete package names (simple, can be improved)
            COMPREPLY=( $(compgen -W "" -- "$cur") )  # Empty for now, can add common packages
            return 0
            ;;
        --dnf-only|--flatpak-only|--dry-run|--help)
            # No further completion
            return 0
            ;;
        *)
            COMPREPLY=( $(compgen -W "$opts" -- "$cur") )
            return 0
            ;;
    esac
}

# Completion for fs
_fs_completion() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    opts="--path= --exclude --no-cache --help"

    case "$prev" in
        --path=*)
            # Complete directories
            COMPREPLY=( $(compgen -d -- "$cur") )
            return 0
            ;;
        --exclude|--no-cache|--help)
            # No further completion
            return 0
            ;;
        *)
            # Complete files or general
            COMPREPLY=( $(compgen -f -- "$cur") )
            return 0
            ;;
    esac
}

# Completion for extract
_extract_completion() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    opts="-d --dir --help"

    case "$prev" in
        -d|--dir)
            # Complete directories
            COMPREPLY=( $(compgen -d -- "$cur") )
            return 0
            ;;
        --help)
            # No further completion
            return 0
            ;;
        *)
            # Complete archive files
            COMPREPLY=( $(compgen -f -X '!*.tar.gz' -X '!*.zip' -X '!*.rar' -X '!*.7z' -X '!*.tar.bz2' -X '!*.tgz' -X '!*.tbz2' -X '!*.tar.xz' -X '!*.tar.zst' -X '!*.zst' -X '!*.bz2' -X '!*.gz' -X '!*.tar' -X '!*.deb' -X '!*.AppImage' -- "$cur") )
            return 0
            ;;
    esac
}

# Completion for mkcd
_mkcd_completion() {
    local cur prev
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    case "$prev" in
        --help)
            # No further completion
            return 0
            ;;
        *)
            # Complete directories
            COMPREPLY=( $(compgen -d -- "$cur") )
            return 0
            ;;
    esac
}

# Completion for grep_enhanced
_grep_enhanced_completion() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    opts="-i -r -n --no-cache --help"

    case "$prev" in
        -i|-r|-n|--no-cache|--help)
            # No further completion
            return 0
            ;;
        *)
            # Complete files
            COMPREPLY=( $(compgen -f -- "$cur") )
            return 0
            ;;
    esac
}

# Register completions
complete -F _dls_completion dls
complete -F _pm_completion pm
complete -F _fs_completion fs
complete -F _extract_completion extract
complete -F _mkcd_completion mkcd
complete -F _grep_enhanced_completion grep_enhanced

# Completions for aliases
complete -F _dls_completion l ll la
complete -F _pm_completion install remove search info
complete -F _grep_enhanced_completion grep