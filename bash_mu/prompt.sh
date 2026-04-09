# ============================
#    prompt.sh – Fancy terminal prompt with Git
# ============================

# Attempt to source git-prompt.sh from system or fallback to home
if [ -f /usr/share/git-core/contrib/completion/git-prompt.sh ]; then
    source /usr/share/git-core/contrib/completion/git-prompt.sh
elif [ -f ~/.git-prompt.sh ]; then
    source ~/.git-prompt.sh
else
    # Auto-download git-prompt.sh to home if not exists
    echo "Downloading git-prompt.sh..."
    curl -s -o ~/.git-prompt.sh https://raw.githubusercontent.com/git/git/master/contrib/completion/git-prompt.sh
    [ -f ~/.git-prompt.sh ] && source ~/.git-prompt.sh
fi

# Enable Git branch status
export GIT_PS1_SHOWDIRTYSTATE=1      # Shows * for modified, + for staged
export GIT_PS1_SHOWUNTRACKEDFILES=1  # Shows % for untracked
export GIT_PS1_SHOWSTASHSTATE=1      # Shows $ if stash exists

# Left prompt (PS1)
PS1='🖥 \[\e[1;32m\]\u@\h\[\e[0m\] 📂 \[\e[1;34m\]\w\[\e[0m\]$(__git_ps1 " (🌿 %s)") \$ '

# Right prompt (RPROMPT) – optional, shows time & load
# Uncomment next line if your terminal supports right prompt
# RPROMPT='⏱ \D{%H:%M:%S} 💻 \u@\h'
