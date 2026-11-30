
#!/usr/bin/env bash

set -uo pipefail

# ==========================================
# Kruxe Dotfiles Doctor
# Installation Diagnostic Utility
# Version: 1.1.0
# ==========================================

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

PASS=0
WARN=0
FAIL=0

# ------------------------------------------
# Colors
# ------------------------------------------

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    RED='\033[0;31m'
    CYAN='\033[0;36m'
    RESET='\033[0m'
else
    GREEN=''
    YELLOW=''
    RED=''
    CYAN=''
    RESET=''
fi

# ------------------------------------------
# Reporting functions
# ------------------------------------------

pass() {
    printf '  %b[PASS]%b %s\n' "$GREEN" "$RESET" "$1"
    PASS=$((PASS + 1))
}

warn() {
    printf '  %b[WARN]%b %s\n' "$YELLOW" "$RESET" "$1"
    WARN=$((WARN + 1))
}

fail() {
    printf '  %b[FAIL]%b %s\n' "$RED" "$RESET" "$1"
    FAIL=$((FAIL + 1))
}

section() {
    printf '\n%b%s%b\n' "$CYAN" "$1" "$RESET"
    printf '%s\n' '------------------------------------------'
}

# ------------------------------------------
# Check functions
# ------------------------------------------

check_command() {
    local command_name="$1"

    if command -v "$command_name" >/dev/null 2>&1; then
        pass "Command available: $command_name"
    else
        fail "Command missing: $command_name"
    fi
}

check_cowsay() {
    if command -v cowsay >/dev/null 2>&1; then
        pass "Cowsay is available in PATH"
    elif [[ -x /usr/games/cowsay ]]; then
        pass "Cowsay is available at /usr/games/cowsay"
    elif [[ -x /usr/bin/cowsay ]]; then
        pass "Cowsay is available at /usr/bin/cowsay"
    else
        fail "Cowsay is not installed or executable"
    fi
}

check_file() {
    local file="$1"
    local label="$2"

    if [[ -f "$file" && -r "$file" ]]; then
        pass "File exists and is readable: $label"
    else
        fail "File missing or unreadable: $label"
    fi
}

check_executable() {
    local file="$1"
    local label="$2"

    if [[ -f "$file" && -x "$file" ]]; then
        pass "Executable: $label"
    else
        warn "File is not executable: $label"
    fi
}

check_link() {
    local source="$1"
    local target="$2"
    local label="$3"

    local source_real
    local target_real

    if [[ ! -e "$source" ]]; then
        fail "Repository source missing: $source"
        return
    fi

    if [[ ! -e "$target" && ! -L "$target" ]]; then
        fail "Target missing: $label ($target)"
        return
    fi

    source_real="$(readlink -f -- "$source" 2>/dev/null || true)"
    target_real="$(readlink -f -- "$target" 2>/dev/null || true)"

    if [[ -n "$source_real" && "$source_real" == "$target_real" ]]; then
        pass "Symbolic link is correct: $label"
    else
        warn "Target does not point to repository source: $label"
    fi
}

check_bash_syntax() {
    local file="$1"
    local label="$2"

    if [[ ! -r "$file" ]]; then
        fail "Cannot check syntax; file is missing or unreadable: $label"
        return
    fi

    if bash -n "$file" 2>/dev/null; then
        pass "Bash syntax is valid: $label"
    else
        fail "Bash syntax error: $label"
    fi
}

# ------------------------------------------
# Header
# ------------------------------------------

printf '\n'
printf '%bKruxe Dotfiles Doctor%b\n' "$CYAN" "$RESET"
printf '%s\n' '=========================================='

# ------------------------------------------
# System information
# ------------------------------------------

section "System Information"

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release

    printf '  Distribution: %s\n' "${PRETTY_NAME:-Unknown}"
    printf '  Architecture: %s\n' "$(uname -m)"
    printf '  Shell: %s\n' "${BASH_VERSION:-Unknown}"
else
    warn "Could not identify operating system."
fi

if command -v apt-get >/dev/null 2>&1; then
    pass "apt-get is available"
else
    warn "apt-get not found. The installer targets apt-based systems."
fi

# ------------------------------------------
# Required commands
# ------------------------------------------

section "Dependencies"

check_command bash
check_command git
check_command curl
check_command tar
check_command xz
check_command starship
check_command fc-list

check_cowsay

# ------------------------------------------
# ble.sh
# ------------------------------------------

section "ble.sh"

BLE_FILE="$HOME/.local/share/blesh/ble.sh"

if [[ -r "$BLE_FILE" ]]; then
    pass "ble.sh is installed and readable"

    check_bash_syntax "$BLE_FILE" "ble.sh"
else
    fail "ble.sh is missing or unreadable: $BLE_FILE"
fi

# ------------------------------------------
# Repository structure
# ------------------------------------------

section "Repository Files"

check_file "$REPO_DIR/install.sh" "install.sh"
check_file "$REPO_DIR/bash/.bashrc" "bash/.bashrc"
check_file "$REPO_DIR/bash/.blerc" "bash/.blerc"
check_file "$REPO_DIR/starship/starship.toml" "starship/starship.toml"
check_file "$REPO_DIR/cowsay/phrases.txt" "cowsay/phrases.txt"
check_file "$REPO_DIR/scripts/doctor.sh" "scripts/doctor.sh"

# ------------------------------------------
# Executable permissions
# ------------------------------------------

section "Script Permissions"

check_executable "$REPO_DIR/install.sh" "install.sh"
check_executable "$REPO_DIR/scripts/doctor.sh" "scripts/doctor.sh"

# ------------------------------------------
# Configuration links
# ------------------------------------------

section "Configuration Links"

check_link \
    "$REPO_DIR/bash/.bashrc" \
    "$HOME/.bashrc" \
    ".bashrc"

check_link \
    "$REPO_DIR/bash/.blerc" \
    "$HOME/.blerc" \
    ".blerc"

check_link \
    "$REPO_DIR/starship/starship.toml" \
    "$HOME/.config/starship.toml" \
    "Starship configuration"

check_link \
    "$REPO_DIR/cowsay/phrases.txt" \
    "$HOME/.config/cowsay-phrases.txt" \
    "Cowsay phrases"

# ------------------------------------------
# Font validation
# ------------------------------------------

section "Font"

if command -v fc-list >/dev/null 2>&1; then
    if fc-list 2>/dev/null | grep -Fqi "JetBrainsMono Nerd Font"; then
        pass "JetBrainsMono Nerd Font detected"
    else
        warn "JetBrainsMono Nerd Font was not detected"
    fi
else
    warn "Font detection skipped because fc-list is unavailable"
fi

# ------------------------------------------
# Bash configuration validation
# ------------------------------------------

section "Bash Configuration"

BASHRC="$HOME/.bashrc"
BLERC="$HOME/.blerc"

if [[ -r "$BASHRC" ]]; then
    check_bash_syntax "$BASHRC" ".bashrc"

    if grep -Eq \
        '^[[:space:]]*eval[[:space:]]+.*starship[[:space:]]+init[[:space:]]+bash' \
        "$BASHRC"; then
        pass "Starship initialization found in .bashrc"
    else
        warn "Starship initialization not found in .bashrc"
    fi

    if grep -Eq \
        '^[[:space:]]*[^#].*source.*blesh/ble\.sh' \
        "$BASHRC"; then
        pass "Active ble.sh source reference found in .bashrc"
    else
        warn "Active ble.sh source reference not found in .bashrc"
    fi

    if grep -Eq \
        '^[[:space:]]*[^#].*ble-attach' \
        "$BASHRC"; then
        pass "ble.sh attach reference found in .bashrc"
    else
        warn "ble.sh attach reference not found in .bashrc"
    fi
else
    fail ".bashrc is missing or unreadable"
fi

if [[ -r "$BLERC" ]]; then
    check_bash_syntax "$BLERC" ".blerc"
else
    fail ".blerc is missing or unreadable"
fi

# ------------------------------------------
# Installer syntax validation
# ------------------------------------------

section "Script Syntax"

check_bash_syntax "$REPO_DIR/install.sh" "install.sh"
check_bash_syntax "$REPO_DIR/scripts/doctor.sh" "doctor.sh"

# ------------------------------------------
# Starship version
# ------------------------------------------

section "Starship"

if command -v starship >/dev/null 2>&1; then
    STARSHIP_VERSION="$(starship --version 2>/dev/null | head -n 1)"

    printf '  Version: %s\n' "${STARSHIP_VERSION:-Unknown}"
fi

# ------------------------------------------
# Final report
# ------------------------------------------

section "Final Report"

printf '  Passed:   %d\n' "$PASS"
printf '  Warnings: %d\n' "$WARN"
printf '  Failed:   %d\n' "$FAIL"

printf '\n'

if (( FAIL > 0 )); then
    printf '%bOverall Status: ISSUES FOUND%b\n' "$RED" "$RESET"
    printf '\n'
    exit 1
elif (( WARN > 0 )); then
    printf '%bOverall Status: PASSED WITH WARNINGS%b\n' "$YELLOW" "$RESET"
    printf '\n'
    exit 0
else
    printf '%bOverall Status: ALL CHECKS PASSED%b\n' "$GREEN" "$RESET"
    printf '\n'
    exit 0
fi

