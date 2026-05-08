#!/usr/bin/env bash

set -e

echo "======================================="
echo " Ubuntu Developer Environment Setup"
echo "======================================="

# ---------------------------------------
# Update system
# ---------------------------------------
echo "=== Updating system ==="

sudo apt update
sudo apt upgrade -y

# ---------------------------------------
# Base packages
# ---------------------------------------
echo "=== Installing base packages ==="

sudo apt install -y \
  curl \
  wget \
  git \
  unzip \
  zip \
  build-essential \
  ca-certificates \
  gnupg \
  lsb-release \
  software-properties-common \
  apt-transport-https \
  zsh \
  fonts-powerline \
  jq \
  make \
  gcc \
  pkg-config \
  libssl-dev \
  zlib1g-dev \
  libbz2-dev \
  libreadline-dev \
  libsqlite3-dev \
  llvm \
  libncursesw5-dev \
  xz-utils \
  tk-dev \
  libxml2-dev \
  libxmlsec1-dev \
  libffi-dev \
  liblzma-dev

# ---------------------------------------
# Docker
# ---------------------------------------
echo "=== Installing Docker ==="

if ! command -v docker &> /dev/null; then

  sudo install -m 0755 -d /etc/apt/keyrings

  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
    sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

  sudo chmod a+r /etc/apt/keyrings/docker.gpg

  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

  sudo apt update

  sudo apt install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

  sudo systemctl enable docker
  sudo systemctl start docker

  sudo usermod -aG docker "$USER"

fi

# ---------------------------------------
# SDKMAN
# ---------------------------------------
echo "=== Installing SDKMAN ==="

if [ ! -d "$HOME/.sdkman" ]; then
  curl -s "https://get.sdkman.io" | bash
fi

source "$HOME/.sdkman/bin/sdkman-init.sh"

echo "=== Installing Java & Maven ==="

sdk install java 21-tem || true
sdk install maven || true

# ---------------------------------------
# PYENV
# ---------------------------------------
echo "=== Installing pyenv ==="

if [ ! -d "$HOME/.pyenv" ]; then
  curl https://pyenv.run | bash
fi

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

eval "$(pyenv init -)"

echo "=== Installing Python ==="

pyenv install -s 3.11.9
pyenv global 3.11.9

# ---------------------------------------
# NVM
# ---------------------------------------
echo "=== Installing NVM ==="

if [ ! -d "$HOME/.nvm" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

export NVM_DIR="$HOME/.nvm"
source "$NVM_DIR/nvm.sh"

echo "=== Installing Node.js LTS ==="

nvm install --lts
nvm use --lts
nvm alias default 'lts/*'

# ---------------------------------------
# PNPM
# ---------------------------------------
echo "=== Installing pnpm ==="

corepack enable
corepack prepare pnpm@latest --activate

# ---------------------------------------
# Oh My Zsh
# ---------------------------------------
echo "=== Installing Oh My Zsh ==="

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# ---------------------------------------
# ZSH Plugins
# ---------------------------------------
echo "=== Installing ZSH plugins ==="

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# autosuggestions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  git clone \
    https://github.com/zsh-users/zsh-autosuggestions \
    "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# syntax highlighting
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  git clone \
    https://github.com/zsh-users/zsh-syntax-highlighting \
    "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# completions
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-completions" ]; then
  git clone \
    https://github.com/zsh-users/zsh-completions \
    "$ZSH_CUSTOM/plugins/zsh-completions"
fi

# ---------------------------------------
# Configure .zshrc
# ---------------------------------------
echo "=== Configuring .zshrc ==="

cat > "$HOME/.zshrc" <<'EOF'
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="agnoster"

plugins=(
  git
  docker
  docker-compose
  npm
  node
  pnpm
  python
  pip
  pyenv
  sdk
  mvn
  gradle
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-completions
)

source $ZSH/oh-my-zsh.sh

# -----------------------------
# SDKMAN
# -----------------------------
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# -----------------------------
# PYENV
# -----------------------------
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

eval "$(pyenv init -)"

# -----------------------------
# NVM
# -----------------------------
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# -----------------------------
# Aliases
# -----------------------------
alias ll="ls -lah"
alias gs="git status"
alias dc="docker compose"
alias k="kubectl"

EOF

# ---------------------------------------
# Change default shell
# ---------------------------------------
echo "=== Changing shell to zsh ==="

chsh -s "$(which zsh)"

# ---------------------------------------
# Final versions
# ---------------------------------------
echo
echo "======================================="
echo " Installed Versions"
echo "======================================="

echo
java -version || true
echo
mvn -v || true
echo
python3 --version || true
echo
node -v || true
echo
pnpm -v || true
echo
docker --version || true
echo
docker compose version || true
echo
zsh --version || true

echo
echo "======================================="
echo " Setup Complete"
echo "======================================="
echo
echo "IMPORTANT:"
echo "1. Logout/login OR reboot"
echo "2. Then run: zsh"
echo "3. Docker group changes require re-login"
echo