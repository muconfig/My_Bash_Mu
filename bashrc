# ============================
#    .bashrc – Load all custom scripts
# ============================

# Source all scripts in ~/.bash_mu if readable
for file in ~/.bash_mu/*.sh; do
    if [ -f "$file" ] && [ -r "$file" ]; then
        source "$file"
        # Optional debug: uncomment the next line to see loaded files
        # echo "Loaded $file"
    fi
done
