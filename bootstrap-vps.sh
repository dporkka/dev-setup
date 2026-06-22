#!/usr/bin/env bash
# Bootstrap a fresh VPS with Neovim + LazyVim + tmuxp + Justfile + chezmoi
# Run as a normal user with sudo access.
#
# Usage:
#   CHEZMOI_REPO=yourusername/dotfiles bash bootstrap-vps.sh
#
# Optional environment variables:
#   CHEZMOI_REPO   - GitHub repo for chezmoi dotfiles (e.g. "jdoe/dotfiles")
#   NVIM_VERSION   - Neovim release to install (default: stable latest)
#   INSTALL_DOCKER - Set to "false" to skip Docker (default: true)

set -euo pipefail

# Configuration
CHEZMOI_REPO="${CHEZMOI_REPO:-}"
NVIM_VERSION="${NVIM_VERSION:-}"
INSTALL_DOCKER="${INSTALL_DOCKER:-true}"

HOME="${HOME:-$(eval echo ~"$USER")}"
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"

# Detect OS
if [ -f /etc/os-release ]; then
  # shellcheck source=/dev/null
  . /etc/os-release
  OS="$ID"
else
  echo "Cannot detect OS. Exiting."
  exit 1
fi

log() {
  echo -e "\n[$(date +'%H:%M:%S')] === $1 ==="
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

install_packages_debian() {
  sudo apt-get update
  sudo apt-get install -y \
    git curl wget unzip build-essential locales \
    zsh tmux mosh \
    fzf ripgrep fd-find \
    htop btop \
    python3-pip python3-venv \
    pkg-config libssl-dev

  # Install just
  if ! command_exists just; then
    curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to "$LOCAL_BIN"
  fi

  # Install Docker
  if [ "$INSTALL_DOCKER" = "true" ] && ! command_exists docker; then
    sudo apt-get install -y ca-certificates gnupg
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
  fi
}

install_packages_fedora() {
  sudo dnf install -y \
    git curl wget unzip gcc make zlib-devel \
    zsh tmux mosh \
    fzf ripgrep fd-find \
    htop btop \
    python3-pip \
    openssl-devel

  if ! command_exists just; then
    curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to "$LOCAL_BIN"
  fi

  if [ "$INSTALL_DOCKER" = "true" ] && ! command_exists docker; then
    sudo dnf -y install dnf-plugins-core
    sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
    sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
  fi
}

install_packages() {
  case "$OS" in
    ubuntu|debian) install_packages_debian ;;
    fedora|rhel|centos) install_packages_fedora ;;
    *) echo "Unsupported OS: $OS. Install packages manually."; exit 1 ;;
  esac
}

install_neovim() {
  log "Installing Neovim"

  if command_exists nvim && [ -z "$NVIM_VERSION" ]; then
    echo "Neovim already installed. Skipping."
    return
  fi

  NVIM_DIR="/opt/nvim"
  if [ -n "$NVIM_VERSION" ]; then
    NVIM_URL="https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux64.tar.gz"
  else
    NVIM_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz"
  fi

  curl -LO "$NVIM_URL"
  sudo rm -rf "$NVIM_DIR"
  sudo tar -C /opt -xzf nvim-linux64.tar.gz
  rm -f nvim-linux64.tar.gz

  sudo ln -sf "$NVIM_DIR/bin/nvim" /usr/local/bin/nvim
}

install_lazyvim() {
  log "Installing LazyVim starter"

  NVIM_CONFIG="$HOME/.config/nvim"
  if [ -d "$NVIM_CONFIG" ]; then
    mv "$NVIM_CONFIG" "$NVIM_CONFIG.bak.$(date +%s)"
  fi

  git clone https://github.com/LazyVim/starter "$NVIM_CONFIG"
  rm -rf "$NVIM_CONFIG/.git"
}

install_chezmoi() {
  log "Installing chezmoi"

  if ! command_exists chezmoi; then
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$LOCAL_BIN"
  fi

  if [ -n "$CHEZMOI_REPO" ]; then
    chezmoi init --apply "$CHEZMOI_REPO"
  else
    echo "CHEZMOI_REPO not set. Skipping dotfiles apply."
    echo "Run later: chezmoi init --apply yourusername/dotfiles"
  fi
}

install_mise() {
  log "Installing mise"

  if ! command_exists mise; then
    curl https://mise.run | sh
  fi

  # shellcheck source=/dev/null
  eval "$("$HOME/.local/bin/mise" activate bash)"
}

install_languages() {
  log "Installing languages via mise"

  mise use -g node@lts
  mise use -g go@latest
  mise use -g python@3.12
  mise use -g rust@latest
}

install_language_tools() {
  log "Installing language tools"

  # JS/TS
  npm install -g \
    typescript \
    typescript-language-server \
    @biomejs/biome \
    prettier

  # Go
  go install golang.org/x/tools/gopls@latest
  go install mvdan.cc/gofumpt@latest
  go install golang.org/x/tools/cmd/goimports@latest
  go install github.com/go-delve/delve/cmd/dlv@latest

  # Python
  pip3 install --user ruff pyright debugpy

  # Rust
  rustup component add rust-analyzer clippy rustfmt
}

install_tmuxp() {
  log "Installing tmuxp"

  if ! command_exists tmuxp; then
    pip3 install --user tmuxp
  fi
}

install_ohmyzsh() {
  log "Installing Oh My Zsh"

  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi

  if [ "$SHELL" != "$(which zsh)" ]; then
    sudo chsh -s "$(which zsh)" "$USER"
  fi
}

copy_templates() {
  log "Copying tmuxp and Justfile templates"

  mkdir -p "$HOME/.config/tmuxp"

  if [ ! -f "$HOME/.config/tmuxp/project.yaml" ]; then
    cp "$(dirname "$0")/tmuxp/project.yaml" "$HOME/.config/tmuxp/project.yaml"
    echo "Copied tmuxp template to ~/.config/tmuxp/project.yaml"
    echo "Edit session_name and start_directory before using."
  fi

  if [ -n "$CHEZMOI_REPO" ] && [ -d "$HOME/.local/share/chezmoi" ]; then
    echo "Dotfiles managed by chezmoi. Copy Justfile template into your chezmoi repo manually."
  fi
}

finalize_path() {
  log "Finalizing PATH"

  SHELL_RC="$HOME/.zshrc"
  if [ ! -f "$SHELL_RC" ]; then
    SHELL_RC="$HOME/.bashrc"
  fi

  if ! grep -q "$LOCAL_BIN" "$SHELL_RC"; then
    echo "export PATH=\"$LOCAL_BIN:\$PATH\"" >> "$SHELL_RC"
  fi

  if ! grep -q 'mise activate' "$SHELL_RC"; then
    echo 'eval "$($HOME/.local/bin/mise activate zsh)"' >> "$SHELL_RC"
  fi
}

main() {
  log "Bootstrapping VPS for Neovim + tmuxp + Justfile development"
  echo "OS detected: $OS"
  echo "CHEZMOI_REPO: ${CHEZMOI_REPO:-<not set>}"
  echo "INSTALL_DOCKER: $INSTALL_DOCKER"

  install_packages
  install_neovim
  install_lazyvim
  install_chezmoi
  install_mise
  install_languages
  install_language_tools
  install_tmuxp
  install_ohmyzsh
  copy_templates
  finalize_path

  log "Bootstrap complete"
  echo ""
  echo "Next steps:"
  echo "  1. Log out and back in for Docker and shell changes to take effect."
  echo "  2. Run 'nvim' and enable LazyVim extras: :LazyExtras -> typescript, json, go, python, rust"
  echo "  3. Copy the Justfile from this repo into your project root."
  echo "  4. Customize ~/.config/tmuxp/project.yaml for each project."
  echo "  5. Start working: cd ~/projects/myproject && just dev"
}

main "$@"
