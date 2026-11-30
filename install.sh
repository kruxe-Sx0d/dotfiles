
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# Kruxe Dotfiles Installer
# Linux Mint / Debian / Ubuntu
# ==========================================

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

info() {
    echo -e "${CYAN}[INFO]${RESET} $*"
}

success() {
    echo -e "${GREEN}[OK]${RESET} $*"
}

warn() {
    echo -e "${YELLOW}[WARN]${RESET} $*"
}

# Check operating system
if ! command -v apt-get >/dev/null 2>&1; then
    echo "This installer currently supports Debian-based systems."
    exit 1
fi

# Install dependencies
info "Installing dependencies..."

sudo apt-get update
sudo apt-get install -y \
    curl \
    git \
    xz-utils \
    fontconfig \
    cowsay

# Install Starship
if ! command -v starship >/dev/null 2>&1; then
    info "Installing Starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y
else
    success "Starship is already installed."
fi

# Install ble.sh
if [[ ! -f "$HOME/.local/share/blesh/ble.sh" ]]; then
    info "Installing ble.sh..."

    TEMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TEMP_DIR"' EXIT

    curl -fL \
        https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz \
        -o "$TEMP_DIR/ble-nightly.tar.xz"

    tar -xJf "$TEMP_DIR/ble-nightly.tar.xz" -C "$TEMP_DIR"

    bash "$TEMP_DIR/ble-nightly/ble.sh" \
        --install "$HOME/.local/share"

    rm -rf "$TEMP_DIR"
    trap - EXIT
else
    success "ble.sh is already installed."
fi

# Install JetBrainsMono Nerd Font
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"

if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    info "Installing JetBrainsMono Nerd Font..."

    mkdir -p "$FONT_DIR"

    TEMP_FONT="$(mktemp)"
    curl -fL \
        https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
        -o "$TEMP_FONT"

    tar -xJf "$TEMP_FONT" -C "$FONT_DIR"
    rm -f "$TEMP_FONT"

    fc-cache -f
else
    success "Nerd Font is already installed."
fi

# Create configuration directories
mkdir -p "$HOME/.config"

# Backup existing configuration and create symlinks
link_config() {
    local source="$1"
    local target="$2"

    if [[ ! -e "$source" ]]; then
        warn "Source not found: $source"
        return 0
    fi

    if [[ -L "$target" ]] &&
       [[ "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]; then
        success "Already linked: $target"
        return 0
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        mv "$target" "${target}.backup.${TIMESTAMP}"
        warn "Backup created: ${target}.backup.${TIMESTAMP}"
    fi

    ln -s "$source" "$target"
    success "Linked: $target"
}

info "Linking configuration files..."

link_config "$REPO_DIR/bash/.bashrc" "$HOME/.bashrc"
link_config "$REPO_DIR/bash/.blerc" "$HOME/.blerc"

link_config \
    "$REPO_DIR/starship/starship.toml" \
    "$HOME/.config/starship.toml"

link_config \
    "$REPO_DIR/cowsay/phrases.txt" \
    "$HOME/.config/cowsay-phrases.txt"

echo
success "Dotfiles installation completed!"
echo
info "Restart your terminal to apply all configurations."
info "Select JetBrainsMono Nerd Font Mono in your terminal preferences."
