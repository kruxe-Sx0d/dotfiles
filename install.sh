
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# Kruxe Dotfiles Installer
# Debian / Ubuntu / Linux Mint
# Version: 1.1.0
# ==========================================

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
TEMP_DIR="$(mktemp -d)"

trap 'rm -rf -- "$TEMP_DIR"' EXIT

# ------------------------------------------
# Colors
# ------------------------------------------

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    GREEN='\033[0;32m'
    CYAN='\033[0;36m'
    YELLOW='\033[1;33m'
    RED='\033[0;31m'
    RESET='\033[0m'
else
    GREEN=''
    CYAN=''
    YELLOW=''
    RED=''
    RESET=''
fi

# ------------------------------------------
# Logging
# ------------------------------------------

info() {
    printf '%b[INFO]%b %s\n' "$CYAN" "$RESET" "$*"
}

success() {
    printf '%b[ OK ]%b %s\n' "$GREEN" "$RESET" "$*"
}

warn() {
    printf '%b[WARN]%b %s\n' "$YELLOW" "$RESET" "$*"
}

error() {
    printf '%b[FAIL]%b %s\n' "$RED" "$RESET" "$*" >&2
}

die() {
    error "$*"
    exit 1
}

# ------------------------------------------
# Root privileges
# ------------------------------------------

run_as_root() {
    if (( EUID == 0 )); then
        "$@"
    else
        sudo "$@"
    fi
}

# ------------------------------------------
# Preflight checks
# ------------------------------------------

info "Checking system compatibility..."

if ! command -v apt-get >/dev/null 2>&1; then
    die "apt-get was not found. This installer requires an apt-based system."
fi

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release

    DISTRO_INFO="${ID:-} ${ID_LIKE:-}"

    case " ${DISTRO_INFO,,} " in
        *" debian "*|*" ubuntu "*)
            success "Detected supported distribution: ${PRETTY_NAME:-Debian-based system}"
            ;;
        *)
            warn "The distribution is not explicitly tested. Continuing because apt-get is available."
            ;;
    esac
else
    warn "Could not identify the distribution."
fi

if (( EUID != 0 )) && ! command -v sudo >/dev/null 2>&1; then
    die "sudo is required when the installer is not running as root."
fi

# ------------------------------------------
# Repository validation
# ------------------------------------------

info "Checking repository structure..."

REQUIRED_FILES=(
    "bash/.bashrc"
    "bash/.blerc"
    "starship/starship.toml"
    "cowsay/phrases.txt"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$REPO_DIR/$file" || ! -r "$REPO_DIR/$file" ]]; then
        die "Required repository file is missing or unreadable: $file"
    fi
done

success "Repository structure is valid."

# ------------------------------------------
# Install system dependencies
# ------------------------------------------

info "Updating package lists..."

run_as_root apt-get update

info "Installing system dependencies..."

run_as_root env DEBIAN_FRONTEND=noninteractive \
    apt-get install -y \
        ca-certificates \
        curl \
        git \
        tar \
        xz-utils \
        fontconfig \
        cowsay

success "System dependencies installed."

# ------------------------------------------
# Verify required download tools
# ------------------------------------------

for command_name in curl tar xz fc-list; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        die "Required command is still unavailable: $command_name"
    fi
done

# ------------------------------------------
# Install Starship
# ------------------------------------------

if command -v starship >/dev/null 2>&1; then
    success "Starship is already installed."
else
    info "Installing Starship..."

    STARSHIP_INSTALLER="$TEMP_DIR/starship-install.sh"

    curl \
        --fail \
        --silent \
        --show-error \
        --location \
        --retry 3 \
        https://starship.rs/install.sh \
        --output "$STARSHIP_INSTALLER"

    run_as_root bash "$STARSHIP_INSTALLER" \
        -y \
        -b /usr/local/bin

    if ! command -v starship >/dev/null 2>&1; then
        die "Starship installation failed or the command is not available in PATH."
    fi

    success "Starship installed successfully."
fi

# ------------------------------------------
# Install ble.sh
# ------------------------------------------

BLE_DIR="$HOME/.local/share/blesh"
BLE_FILE="$BLE_DIR/ble.sh"

if [[ -r "$BLE_FILE" ]]; then
    success "ble.sh is already installed."
else
    info "Installing ble.sh..."

    BLE_ARCHIVE="$TEMP_DIR/ble-nightly.tar.xz"

    curl \
        --fail \
        --location \
        --silent \
        --show-error \
        --retry 3 \
        https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz \
        --output "$BLE_ARCHIVE"

    tar -xJf "$BLE_ARCHIVE" -C "$TEMP_DIR"

    BLE_INSTALLER="$TEMP_DIR/ble-nightly/ble.sh"

    if [[ ! -f "$BLE_INSTALLER" ]]; then
        die "ble.sh installer was not found in the downloaded archive."
    fi

    mkdir -p "$HOME/.local/share"

    bash "$BLE_INSTALLER" --install "$HOME/.local/share"

    if [[ ! -r "$BLE_FILE" ]]; then
        die "ble.sh installation did not produce the expected file: $BLE_FILE"
    fi

    success "ble.sh installed successfully."
fi

# ------------------------------------------
# Install JetBrainsMono Nerd Font
# ------------------------------------------

FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"

if fc-list 2>/dev/null | grep -Fqi "JetBrainsMono Nerd Font"; then
    success "JetBrainsMono Nerd Font is already installed."
else
    info "Installing JetBrainsMono Nerd Font..."

    mkdir -p "$FONT_DIR"

    FONT_ARCHIVE="$TEMP_DIR/JetBrainsMono.tar.xz"

    curl \
        --fail \
        --location \
        --silent \
        --show-error \
        --retry 3 \
        https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
        --output "$FONT_ARCHIVE"

    tar -xJf "$FONT_ARCHIVE" -C "$FONT_DIR"

    fc-cache -f "$FONT_DIR"

    if ! fc-list 2>/dev/null | grep -Fqi "JetBrainsMono Nerd Font"; then
        die "Font installation completed, but the font was not detected by fontconfig."
    fi

    success "JetBrainsMono Nerd Font installed successfully."
fi

# ------------------------------------------
# Create configuration directories
# ------------------------------------------

mkdir -p \
    "$HOME/.config" \
    "$HOME/.local/share"

# ------------------------------------------
# Backup and link configuration files
# ------------------------------------------

link_config() {
    local source="$1"
    local target="$2"
    local backup="${target}.backup.${TIMESTAMP}"
    local source_real
    local target_real

    if [[ ! -f "$source" ]]; then
        die "Source configuration file does not exist: $source"
    fi

    mkdir -p "$(dirname -- "$target")"

    source_real="$(readlink -f -- "$source")"

    # Skip an already-correct symbolic link.
    if [[ -L "$target" ]]; then
        target_real="$(readlink -f -- "$target" 2>/dev/null || true)"

        if [[ -n "$target_real" && "$target_real" == "$source_real" ]]; then
            success "Already linked: $target"
            return 0
        fi
    fi

    # Preserve an existing file, directory, or symbolic link.
    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -e "$backup" || -L "$backup" ]]; then
            backup="${backup}.$RANDOM"
        fi

        mv -- "$target" "$backup"

        warn "Existing configuration backed up to: $backup"
    fi

    ln -s -- "$source" "$target"

    success "Linked: $target"
}

# ------------------------------------------
# Deploy configuration files
# ------------------------------------------

info "Deploying configuration files..."

link_config \
    "$REPO_DIR/bash/.bashrc" \
    "$HOME/.bashrc"

link_config \
    "$REPO_DIR/bash/.blerc" \
    "$HOME/.blerc"

link_config \
    "$REPO_DIR/starship/starship.toml" \
    "$HOME/.config/starship.toml"

link_config \
    "$REPO_DIR/cowsay/phrases.txt" \
    "$HOME/.config/cowsay-phrases.txt"

# ------------------------------------------
# Final verification
# ------------------------------------------

info "Performing basic installation checks..."

if [[ ! -r "$HOME/.bashrc" ]]; then
    die ".bashrc is missing or unreadable after deployment."
fi

if [[ ! -r "$HOME/.blerc" ]]; then
    die ".blerc is missing or unreadable after deployment."
fi

if ! command -v starship >/dev/null 2>&1; then
    die "Starship command is unavailable after installation."
fi

if [[ ! -r "$BLE_FILE" ]]; then
    die "ble.sh is unavailable after installation."
fi

# ------------------------------------------
# Completion
# ------------------------------------------

printf '\n'
success "Dotfiles installation completed successfully!"
printf '\n'

info "Restart your terminal to apply the configurations."
info "Select JetBrainsMono Nerd Font Mono in your terminal preferences."
info "Run the following command to validate your setup:"
printf '\n  ./scripts/doctor.sh\n\n'

