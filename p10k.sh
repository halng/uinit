#!/usr/bin/env bash

set -e

echo "======================================="
echo " Installing Powerlevel10k"
echo "======================================="

# ---------------------------------------
# Ensure Oh My Zsh exists
# ---------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "Oh My Zsh is not installed."
  echo "Please run your main setup script first."
  exit 1
fi

# ---------------------------------------
# Install Powerlevel10k
# ---------------------------------------
echo "=== Installing Powerlevel10k ==="

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
  git clone --depth=1 \
    https://github.com/romkatv/powerlevel10k.git \
    "$ZSH_CUSTOM/themes/powerlevel10k"
fi

# ---------------------------------------
# Install Meslo Nerd Fonts
# ---------------------------------------
echo "=== Installing Meslo Nerd Fonts ==="

FONT_DIR="$HOME/.local/share/fonts"

mkdir -p "$FONT_DIR"

declare -A fonts=(
  ["MesloLGS NF Regular.ttf"]="https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf"
  ["MesloLGS NF Bold.ttf"]="https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf"
  ["MesloLGS NF Italic.ttf"]="https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf"
  ["MesloLGS NF Bold Italic.ttf"]="https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf"
)

for file in "${!fonts[@]}"; do
  if [ ! -f "$FONT_DIR/$file" ]; then
    wget -O "$FONT_DIR/$file" "${fonts[$file]}"
  fi
done

fc-cache -fv

# ---------------------------------------
# Backup existing .zshrc
# ---------------------------------------
echo "=== Backing up .zshrc ==="

cp "$HOME/.zshrc" "$HOME/.zshrc.backup.$(date +%s)"

# ---------------------------------------
# Set theme to powerlevel10k
# ---------------------------------------
echo "=== Updating ZSH theme ==="

sed -i \
  's/^ZSH_THEME=.*/ZSH_THEME="powerlevel10k\/powerlevel10k"/' \
  "$HOME/.zshrc"

# ---------------------------------------
# Enable useful p10k instant prompt
# ---------------------------------------
if ! grep -q "p10k instant prompt" "$HOME/.zshrc"; then

cat <<'EOF' >> "$HOME/.zshrc"

# ---------------------------------------------
# Powerlevel10k Instant Prompt
# ---------------------------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

EOF

fi

# ---------------------------------------
# Final Instructions
# ---------------------------------------
echo
echo "======================================="
echo " Powerlevel10k Installed"
echo "======================================="
echo
echo "IMPORTANT:"
echo
echo "1. Set terminal font to:"
echo "   MesloLGS NF"
echo
echo "2. Restart terminal"
echo
echo "3. Run:"
echo "   p10k configure"
echo
echo "Recommended terminal:"
echo " - Windows Terminal"
echo " - iTerm2"
echo " - Warp"
echo " - Alacritty"
echo " - WezTerm"
echo