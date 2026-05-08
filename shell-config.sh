#!/usr/bin/env bash

set -e

echo "======================================="
echo " Installing Custom Shell Configuration"
echo "======================================="

CONFIG_DIR="$HOME/.config/shell"

mkdir -p "$CONFIG_DIR"

# ---------------------------------------
# aliases.sh
# ---------------------------------------
echo "=== Creating aliases.sh ==="

cat > "$CONFIG_DIR/aliases.sh" <<'EOF'
# =====================================
# Common Aliases
# =====================================

# Navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."

# Clear
alias cls="clear"
alias c="clear"

# Listing
alias ll="ls -lah"
alias la="ls -A"
alias l="ls -CF"

# Git
alias gs="git status"
alias ga="git add"
alias gc="git commit"
alias gp="git push"
alias gl="git pull"
alias gco="git checkout"
alias gb="git branch"

# Docker
alias d="docker"
alias dc="docker compose"
alias dps="docker ps"
alias di="docker images"

# Node
alias ni="npm install"
alias nr="npm run"
alias pi="pnpm install"
alias pr="pnpm run"

# Python
alias py="python3"
alias pip="pip3"

# Kubernetes
alias k="kubectl"
alias kgp="kubectl get pods"
alias kgs="kubectl get svc"

# System
alias reload="source ~/.zshrc"
alias path="echo $PATH | tr ':' '\n'"

# Safety
alias rm="rm -i"
alias cp="cp -i"
alias mv="mv -i"

EOF

# ---------------------------------------
# exports.sh
# ---------------------------------------
echo "=== Creating exports.sh ==="

cat > "$CONFIG_DIR/exports.sh" <<'EOF'
# =====================================
# Environment Variables
# =====================================

export EDITOR="vim"
export VISUAL="vim"

export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# Preferred binaries first
export PATH="$HOME/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

EOF

# ---------------------------------------
# functions.sh
# ---------------------------------------
echo "=== Creating functions.sh ==="

cat > "$CONFIG_DIR/functions.sh" <<'EOF'
# =====================================
# Custom Functions
# =====================================

mkcd() {
  mkdir -p "$1" && cd "$1"
}

extract() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.bz2) tar xjf "$1" ;;
      *.tar.gz)  tar xzf "$1" ;;
      *.bz2)     bunzip2 "$1" ;;
      *.rar)     unrar x "$1" ;;
      *.gz)      gunzip "$1" ;;
      *.tar)     tar xf "$1" ;;
      *.tbz2)    tar xjf "$1" ;;
      *.tgz)     tar xzf "$1" ;;
      *.zip)     unzip "$1" ;;
      *.7z)      7z x "$1" ;;
      *)         echo "Cannot extract '$1'" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

weather() {
  curl wttr.in/"$1"
}

myip() {
  curl ifconfig.me
}

ports() {
  netstat -tulanp
}

EOF

# ---------------------------------------
# env.sh
# ---------------------------------------
echo "=== Creating env.sh ==="

cat > "$CONFIG_DIR/env.sh" <<'EOF'
# =====================================
# Project / Tooling Environment
# =====================================

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && \
  source "$HOME/.sdkman/bin/sdkman-init.sh"

# PYENV
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

if command -v pyenv >/dev/null 2>&1; then
  eval "$(pyenv init -)"
fi

EOF

# ---------------------------------------
# Add sourcing to .zshrc
# ---------------------------------------
echo "=== Updating .zshrc ==="

if ! grep -q "CUSTOM SHELL CONFIG" "$HOME/.zshrc"; then

cat <<'EOF' >> "$HOME/.zshrc"

# =====================================
# CUSTOM SHELL CONFIG
# =====================================

SHELL_CONFIG_DIR="$HOME/.config/shell"

for file in \
  "$SHELL_CONFIG_DIR"/*.sh
do
  [ -r "$file" ] && source "$file"
done

EOF

fi

# ---------------------------------------
# Done
# ---------------------------------------
echo
echo "======================================="
echo " Shell Configuration Installed"
echo "======================================="
echo
echo "Run:"
echo "  source ~/.zshrc"
echo
echo "Or restart terminal."
echo