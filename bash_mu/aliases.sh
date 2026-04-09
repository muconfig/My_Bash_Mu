# ============================
#    aliases.sh – Shortcuts
# ============================

# ===== File Listing =====
alias l='dls'       # relies on dls() from functions.sh
alias ll='dls -lh' 
alias la='dls -a'

# ===== Search =====
alias grep='grep_enhanced'

# ===== System & Package Management =====
alias cls='clear'
alias update='sudo dnf update -y'
alias upgrade='sudo dnf upgrade -y'

# ==========================
#  Package Manager Aliases
# ==========================
alias install='pm install'    # تثبيت البرامج من DNF أو Flatpak
alias remove='pm remove'     # إزالة البرامج من DNF أو Flatpak
alias search='pm search'     # البحث عن البرامج في DNF و Flatpak
alias info='pm info'      # معلومات عن البرامج من كل المصادر
alias autoremove='sudo dnf autoremove'
alias flinstall='flatpak install flathub'

# ===== Git Shortcuts (Local + GitHub) =====
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gca='git commit -am'
alias gcm='git commit --amend --reset-author'
alias gco='git checkout'
alias gb='git branch'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate --all'
alias gf='git fetch'
alias gpl='git pull --rebase'
alias gp='git push'
alias gpf='git push --force'
alias gpm='git push -u origin main'
alias gplm='git pull origin main'
alias gcl='git clone'
alias grs='git remote -v'
alias gru='git remote set-url origin'
alias gra='git remote add origin'
alias grrm='git remote remove origin'
alias gstash='git stash'
alias gunstash='git stash pop'
alias greset='git reset --hard'
alias glast='git log -1'

# ===== System Monitoring & Network =====
alias top='command -v htop >/dev/null 2>&1 && htop || top'
alias ipinfo='curl -s ipinfo.io/ip'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias cpu='lscpu'
alias net='ip a'
alias up='uptime -p'

# ===== Navigation Shortcuts =====
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias home='cd ~'
alias proj='cd ~/Projects'
alias desk='cd ~/Desktop'
alias workspace='cd ~/Workspace'


# ===== Docker / Podman shortcuts =====
alias dps='docker ps'
alias dstop='docker stop'
alias drm='docker rm'
alias di='docker images'
alias dbuild='docker build . -t'

alias pps='podman ps'
alias pstop='podman stop'
alias prm='podman rm'
alias pi='podman images'
alias pbuild='podman build . -t'

# ===== Python / Node shortcuts =====
alias py='python3'
alias pipi='pip install'
alias npmup='npm update'
alias nstart='npm start'
alias nrun='npm run'

# ===== Miscellaneous =====
alias reload='source ~/.bashrc'
alias c='clear'
