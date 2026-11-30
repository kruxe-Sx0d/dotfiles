# 🐧 Kruxe Dotfiles

Personal Linux terminal configuration focused on productivity, simplicity, and a clean developer experience.

![Platform](https://img.shields.io/badge/Platform-Linux%20Mint-green)
![Shell](https://img.shields.io/badge/Shell-Bash-blue)
![Prompt](https://img.shields.io/badge/Prompt-Starship-purple)
![Editor](https://img.shields.io/badge/Line%20Editor-ble.sh-cyan)

## ✨ Features

- **Starship:** A minimal and customizable shell prompt.
- **ble.sh:** Bash syntax highlighting, autosuggestions, and smart completion.
- **Cowsay:** Random programming quotes every time a terminal session starts.
- **JetBrainsMono Nerd Font:** Icons and improved terminal typography.
- **Neon Theme:** Cyan, purple, and green color palette.
- **Portable configuration:** Reusable configuration files with an automated installer.

## 📁 Repository Structure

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

## 🚀 Installation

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

Restart your terminal after installation.

Select **JetBrainsMono Nerd Font Mono** in your terminal preferences.

## 🛠 Components

| Component | Purpose |
|---|---|
| Bash | Shell environment |
| Starship | Prompt customization |
| ble.sh | Syntax highlighting and autosuggestions |
| Cowsay | Random terminal greetings |
| Nerd Fonts | Terminal icons |

## 🎨 Theme

The terminal uses a Neon-inspired palette:

- Cyan
- Purple
- Green
- Dark background

## 📝 Customization

Random Cowsay phrases are stored in:

```text
~/.config/cowsay-phrases.txt
```

Add or remove phrases to customize terminal greetings.

Starship configuration:

```text
~/.config/starship.toml
```

ble.sh configuration:

```text
~/.blerc
```

## 📌 Notes

- Designed primarily for Linux Mint Cinnamon.
- Uses standard Bash commands without custom command aliases.
- Existing configuration files are backed up before replacement.
- Nerd Font selection in the graphical terminal preferences is a manual step.

## 👨‍💻 Author

**Kruxe**

GitHub: https://github.com/kruxe-Sx0d
