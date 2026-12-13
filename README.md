# dotfiles

Personal dotfiles managed with Git branches for multiple clients and operating systems (**macOS** and **Fedora Linux**).

## Branching Strategy

Each client / OS lives on its own branch, while shared configuration evolves on `main`:

| Branch | Purpose |
| :--- | :--- |
| `main` | Shared base configuration, documentation, and `install.sh` |
| `macos` | MacBook configuration (includes `osx/`, `brew/`, `iterm2/`, macOS aliases) |
| `fedora` | Fedora workstation configuration (Linux/XDG paths, `dnf` aliases, `.bashrc`, no macOS files) |

## Quick Start

1. **Clone the repository and check out your OS branch:**

   ```bash
   git clone <your-repo-url> ~/src/dotfiles
   cd ~/src/dotfiles

   # On macOS:
   git checkout macos

   # On Fedora:
   git checkout fedora
   ```

2. **Preview and run the symlink installer:**

   ```bash
   ./install.sh --dry-run
   ./install.sh
   ```

   `install.sh` uses `ln -sfn` to symlink each config directly into `$HOME`, so editing `~/.zshrc`, `~/.bashrc`, `~/.vimrc`, etc. updates the repository immediately. Any pre-existing non-symlink files are automatically backed up to `~/.dotfiles_backup/<timestamp>/`.

3. **(macOS only) Apply macOS defaults:**

   ```bash
   ./osx/sensible_defaults.sh
   ```

## Symlink Mappings

| Repository Path | System Target |
| :--- | :--- |
| `zsh/.zshrc` | `~/.zshrc` |
| `zsh/.zsh_aliases` | `~/.zsh_aliases` |
| `bash/.bashrc` *(if present)* | `~/.bashrc` |
| `vim/.vimrc` | `~/.vimrc` |
| `nvim/` | `~/.config/nvim` |
| `tmux/.tmux.conf` | `~/.tmux.conf` |
| `lazygit/config.yml` | `~/.config/lazygit/config.yml` (Linux) / `~/Library/Application Support/lazygit/config.yml` (macOS) |
| `vscode/settings.json` | `~/.config/Code/User/settings.json` (Linux) / `~/Library/Application Support/Code/User/settings.json` (macOS) |
| `vscode/keybindings.json` | `~/.config/Code/User/keybindings.json` (Linux) / `~/Library/Application Support/Code/User/keybindings.json` (macOS) |

## Syncing Changes Across Branches

- **Machine-specific change** (e.g., macOS defaults or Fedora-only aliases):
  Commit directly on `macos` or `fedora`.
- **Shared change** (e.g., Neovim, tmux, Vim, or `install.sh`):
  Commit on `main`, then merge or rebase into each OS branch:
  ```bash
  git checkout macos && git merge main
  git checkout fedora && git merge main
  ```

## License

This project is licensed under the [MIT License](LICENSE).
