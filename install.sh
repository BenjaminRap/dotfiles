#!/usr/bin/env bash
# Personal setup for GitHub Codespaces (Settings > Codespaces > Dotfiles).
# Codespaces clones this repo and runs this script once per codespace creation
# (and again after a container rebuild). It must stay safe to run twice.
#
# Installs Neovim, the programs its configuration uses, the configuration
# itself (BenjaminRap/Neovim-Config), its plugins, tree-sitter parsers and
# Mason language servers, then the Claude Code CLI.
#
# Expects a Debian-based x86_64 container with glibc 2.39 or later (the
# tree-sitter 0.27 binary needs it) and sudo for the current user.
set -euo pipefail

NVIM_VERSION=0.12.6
TREE_SITTER_VERSION=0.27.2
LAZYGIT_VERSION=0.57.0

# Same parsers and language servers as on my machine.
TS_PARSERS="'css', 'html', 'php', 'php_only', 'typescript'"
MASON_PACKAGES="css-lsp emmet-ls html-lsp intelephense typescript-language-server"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
elif command -v sudo >/dev/null && sudo -n true 2>/dev/null; then
  SUDO="sudo"
else
  echo "install.sh: root or passwordless sudo is required, nothing installed." >&2
  exit 1
fi

if [ "$(uname -m)" != "x86_64" ]; then
  echo "install.sh: only x86_64 is handled, nothing installed." >&2
  exit 1
fi

# C compiler and make (tree-sitter parsers, LuaSnip), ripgrep and fd (telescope),
# unzip (Mason), Lua 5.1 (lazy.nvim), curl and tar (downloads).
$SUDO apt-get update
$SUDO apt-get install -y --no-install-recommends build-essential ripgrep fd-find unzip lua5.1 liblua5.1-0-dev curl tar ca-certificates git
$SUDO rm -rf /var/lib/apt/lists/*
$SUDO ln -sf /usr/bin/fdfind /usr/local/bin/fd

# Neovim
curl -fsSL "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-x86_64.tar.gz" | $SUDO tar -xz -C /opt
$SUDO ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# tree-sitter CLI (release binary: nvim-treesitter asks not to use the npm one)
curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/v${TREE_SITTER_VERSION}/tree-sitter-linux-x64.gz" | gunzip | $SUDO tee /usr/local/bin/tree-sitter >/dev/null
$SUDO chmod +x /usr/local/bin/tree-sitter

# lazygit
curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz" | $SUDO tar -xz -C /usr/local/bin lazygit

# nvim-reviewer is declared over SSH in the configuration; a codespace has no
# SSH key, so my SSH GitHub addresses go through HTTPS (public repos).
git config --global --replace-all url.https://github.com/BenjaminRap/.insteadOf git@github.com:BenjaminRap/

# Configuration
if [ -d "$HOME/.config/nvim/.git" ]; then
  git -C "$HOME/.config/nvim" pull --ff-only || echo "install.sh: could not update ~/.config/nvim, kept as is."
else
  git clone https://github.com/BenjaminRap/Neovim-Config.git "$HOME/.config/nvim"
fi

# Plugins at the lazy-lock.json versions, then parsers and language servers.
nvim --headless "+Lazy! restore" +qa
nvim --headless "+lua require('nvim-treesitter').install({ ${TS_PARSERS} }):wait(300000)" +qa
nvim --headless "+MasonInstall ${MASON_PACKAGES}" +qa

# Claude Code CLI (official native installer, latest version, for the current
# user in ~/.local/bin). Login happens on the first `claude` run.
curl -fsSL https://claude.ai/install.sh | bash
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  if [ -f "$rc" ] && ! grep -qF '# dotfiles: ~/.local/bin' "$rc"; then
    printf '\n# dotfiles: ~/.local/bin\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
  fi
done

echo "install.sh: done."
