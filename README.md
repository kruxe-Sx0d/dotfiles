# Kruxe Dotfiles

Personal Linux configuration focused on productivity, simplicity, and a consistent terminal experience.

This repository contains my shell configurations, terminal customizations, and installation utilities. It provides an automated setup process with configuration backups and a diagnostic tool for validating the installation.

## Features

- **Bash:** Customized shell environment.
- **Starship:** Minimal and informative shell prompt.
- **ble.sh:** Bash syntax highlighting, autosuggestions, and smart completion.
- **Cowsay:** Random programming, philosophical, and humorous quotes on terminal startup.
- **JetBrainsMono Nerd Font:** Improved terminal typography and icon support.
- **Custom Theme:** Dark terminal appearance with cyan, purple, and green accents.
- **Automated Installer:** Installs dependencies and deploys configurations using symbolic links.
- **Backup System:** Automatically backs up existing configuration files before replacement.
- **Dotfiles Doctor:** Diagnostic utility for checking installation integrity and configuration issues.

## Repository Structure

```text
dotfiles/
├── bash/
│   ├── .bashrc
│   └── .blerc
├── starship/
│   └── starship.toml
├── cowsay/
│   └── phrases.txt
├── scripts/
│   └── doctor.sh
├── terminal/
├── install.sh
├── .gitignore
└── README.md
```

## Requirements

- Debian-based Linux distribution.
- Bash.
- `apt-get` package manager.
- `sudo` privileges.
- Internet connection.

The installer automatically handles the required system dependencies and additional components.

## Installation

Clone the repository:

```bash
git clone https://github.com/kruxe-Sx0d/dotfiles.git
cd dotfiles
```

Run the installer:

```bash
chmod +x install.sh
./install.sh
```

The installer performs the following operations:

1. Installs required system dependencies.
2. Installs Starship if it is not already available.
3. Installs ble.sh if it is missing.
4. Installs JetBrainsMono Nerd Font if it is not detected.
5. Creates the required configuration directories.
6. Backs up existing configuration files.
7. Creates symbolic links to the repository configurations.

Restart your terminal after installation.

**Font configuration:** Select `JetBrainsMono Nerd Font Mono` in your terminal emulator preferences.

## Components

| Component | Purpose |
|:--|:--|
| Bash | Shell environment |
| Starship | Shell prompt customization |
| ble.sh | Syntax highlighting and autosuggestions |
| Cowsay | Random terminal quotes |
| Nerd Fonts | Terminal icons and typography |

## Configuration

The installer deploys configuration files using symbolic links instead of copying them.

| Configuration | Installed Location |
|:--|:--|
| Bash | `~/.bashrc` |
| ble.sh | `~/.blerc` |
| Starship | `~/.config/starship.toml` |
| Cowsay phrases | `~/.config/cowsay-phrases.txt` |

Since the files are symlinked, changes made to the installed configurations are reflected directly in the repository.

### Customizing Cowsay

Random quotes are stored in:

```text
~/.config/cowsay-phrases.txt
```

Add, remove, or edit entries to customize terminal messages.

### Customizing Starship

```bash
nano ~/.config/starship.toml
```

### Customizing ble.sh

```bash
nano ~/.blerc
```

## Backup Mechanism

Before replacing an existing configuration, the installer creates a timestamped backup.

For example:

```text
~/.bashrc.backup.20261130-210000
~/.blerc.backup.20261130-210000
```

This allows previous configurations to be restored manually if needed.

## Installation Validation

Kruxe Dotfiles includes a diagnostic utility to verify the installation and detect potential configuration issues.

Run the diagnostic script:

```bash
./scripts/doctor.sh
```

### Diagnostic Checks

The script checks:

- **Operating System:** Identifies the Linux distribution.
- **Package Manager:** Checks for `apt-get`.
- **Dependencies:** Verifies required commands and utilities.
- **ble.sh:** Checks installation and shell syntax.
- **Repository Files:** Validates required configuration files.
- **Symbolic Links:** Checks whether installed configurations point to the correct repository files.
- **Font Detection:** Checks JetBrainsMono Nerd Font availability.
- **Shell Initialization:** Checks Starship and ble.sh references in `.bashrc`.

### Diagnostic Results

| Status | Description |
|:--|:--|
| `PASS` | Check completed successfully |
| `WARN` | Potential issue detected |
| `FAIL` | Required component missing or invalid |

### Exit Codes

| Code | Description |
|:--|:--|
| `0` | No failed checks; warnings may be present |
| `1` | One or more checks failed |

The diagnostic script is read-only. It does not install packages or modify configuration files.

## Notes

- Primarily developed and tested on Linux Mint Cinnamon.
- Intended for Debian-based distributions.
- Uses Bash without introducing unnecessary custom command aliases.
- Existing configurations are backed up before replacement.
- Configuration files are managed through symbolic links.
- Nerd Font selection must be configured manually in the terminal emulator.
- Moving the repository after installation will break its symbolic links.

## Author

**Kruxe**

[GitHub Profile](https://github.com/kruxe-Sx0d)
