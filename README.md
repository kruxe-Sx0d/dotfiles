# Kruxe Dotfiles

Personal Linux configuration files focused on a clean, practical, and consistent terminal environment.

This repository contains my Bash, Starship, and terminal configurations, along with an installation script to set up the environment on a new Linux system.

## Features

- **Bash:** Customized shell environment with a clean and practical configuration.
- **Starship:** Minimal, informative, and customizable shell prompt.
- **ble.sh:** Interactive Bash enhancements, including syntax highlighting, autosuggestions, and completion.
- **Cowsay:** Random programming, philosophical, and humorous quotes displayed when opening a terminal session.
- **JetBrainsMono Nerd Font:** Improved readability and terminal icon support.
- **Custom Theme:** Dark terminal appearance with cyan, purple, and green accents.
- **Automated Installation:** Installation script with automatic backup of existing configuration files.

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
├── terminal/
├── install.sh
├── .gitignore
└── README.md
```

## Installation

Clone the repository:

```bash
git clone https://github.com/kruxe-Sx0d/dotfiles.git
cd dotfiles
```

Run the installation script:

```bash
chmod +x install.sh
./install.sh
```

Restart your terminal to apply the changes.

**Font configuration:** Select `JetBrainsMono Nerd Font Mono` in your terminal emulator's font preferences.

## Components

| Component | Description |
|:--|:--|
| Bash | Shell environment and configuration |
| Starship | Shell prompt customization |
| ble.sh | Syntax highlighting and autosuggestions |
| Cowsay | Random terminal quotes |
| Nerd Fonts | Icons and terminal typography |

## Configuration

The installer deploys configuration files to their respective locations:

| Configuration | Location |
|:--|:--|
| Bash | `~/.bashrc` |
| ble.sh | `~/.blerc` |
| Starship | `~/.config/starship.toml` |
| Cowsay phrases | `~/.config/cowsay-phrases.txt` |

### Customizing Quotes

Cowsay phrases are stored in:

```text
~/.config/cowsay-phrases.txt
```

Add, remove, or edit entries to customize the messages displayed in your terminal.

### Customizing Starship

Edit the Starship configuration:

```bash
nano ~/.config/starship.toml
```

### Customizing ble.sh

Edit the ble.sh configuration:

```bash
nano ~/.blerc
```

## Notes

- Primarily developed and tested on Linux Mint Cinnamon.
- Uses Bash without introducing unnecessary custom command aliases.
- Existing configuration files are backed up before replacement by the installer.
- Nerd Font selection must be configured manually in the terminal emulator.
- External dependencies must be installed separately if they are not already available.

## Author

**Kruxe**

GitHub: [@kruxe-Sx0d](https://github.com/kruxe-Sx0d)
