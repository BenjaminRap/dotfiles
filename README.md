# dotfiles

My personal setup for GitHub Codespaces.

## Use

GitHub > Settings > Codespaces > Dotfiles: tick "Automatically install dotfiles" and pick this
repository. Every new codespace clones it and runs `install.sh` (in the background: the codespace
is usable meanwhile, Neovim is ready when the script ends). The log is in the codespace at
`/workspaces/.codespaces/.persistedshare/creation.log`.

A stopped and restarted codespace keeps everything; the script runs again only on creation or
after a container rebuild.

## What `install.sh` installs

- Neovim 0.12.6, tree-sitter CLI 0.27.2, lazygit 0.57.0
- build-essential, ripgrep, fd, unzip, Lua 5.1
- [Neovim-Config](https://github.com/BenjaminRap/Neovim-Config) in `~/.config/nvim`, its plugins at
  the `lazy-lock.json` versions, tree-sitter parsers (css, html, php, php_only, typescript) and
  Mason language servers (css-lsp, emmet-ls, html-lsp, intelephense, typescript-language-server)
- Claude Code CLI (latest version, official installer) in `~/.local/bin`, added to the `PATH` in
  `~/.bashrc` and `~/.zshrc`; run `claude` once to log in

Requirements: Debian-based x86_64 container, glibc 2.39 or later (Debian trixie), root or
passwordless sudo.
