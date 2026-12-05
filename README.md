# Dotfiles

My personal Linux config files. I made this repo to keep my terminal setup in one place, so I can set up a new system quickly without doing everything by hand.

## What's inside

- **Bash**: my `.bashrc`
- **Starship**: a clean and simple prompt
- **ble.sh**: syntax highlighting and autosuggestions for bash
- **Cowsay**: shows a random quote every time I open the terminal
- **JetBrainsMono Nerd Font**: font with icon support
- **install.sh**: installs everything and links the config files
- **doctor.sh**: a script that checks if the setup is OK

## Folder structure

```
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

- A Debian-based distro (I tested it on Linux Mint)
- Bash
- `apt-get` and sudo access
- Internet connection

## Installation

```bash
git clone https://github.com/kruxe-Sx0d/dotfiles.git
cd dotfiles
chmod +x install.sh
./install.sh
```

The installer will:

1. Install the needed packages
2. Install Starship, ble.sh and the Nerd Font (if they are not installed already)
3. Back up your old config files
4. Create symlinks from the repo to your home directory

After it finishes, restart your terminal and choose **JetBrainsMono Nerd Font Mono** in your terminal settings (this part must be done by hand).

## Where files go

| File in repo | Location after install |
|---|---|
| bash/.bashrc | ~/.bashrc |
| bash/.blerc | ~/.blerc |
| starship/starship.toml | ~/.config/starship.toml |
| cowsay/phrases.txt | ~/.config/cowsay-phrases.txt |

I used symlinks instead of copying, so if you edit the installed files, the repo changes too.

## Customizing

- Edit the quotes: `nano ~/.config/cowsay-phrases.txt`
- Edit the prompt: `nano ~/.config/starship.toml`
- Edit ble.sh: `nano ~/.blerc`

## Backups

Before replacing a file, the installer saves a copy with a timestamp, for example:

```
~/.bashrc.backup.20261130-210000
```

If something goes wrong, you can copy the old file back manually.

## Doctor script

To check if everything is installed correctly, run:

```bash
./scripts/doctor.sh
```

It checks things like the OS, dependencies, ble.sh, symlinks, the font, and the Starship/ble.sh lines in `.bashrc`. Each check prints PASS, WARN or FAIL. It only reads things and doesn't change any files.

## Notes

- Mainly tested on Linux Mint Cinnamon
- If you move the repo folder after installing, the symlinks will break (just run the installer again)
- I did not add custom aliases on purpose, to keep things simple

