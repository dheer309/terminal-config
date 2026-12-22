# Terminal configuration

Personal macOS configuration for Zsh, Starship, tmux, Neovim, Ghostty and Git's global ignore file. The files in this repository are copies; editing them here does not automatically update the live configuration.

## Setup

Install Neovim, tmux, Starship, Ghostty, Git and Oh My Zsh first. Back up any existing configuration, then copy the files you want:

```sh
mkdir -p ~/.config/nvim ~/.config/tmux ~/.config/ghostty ~/.config/git
cp .zshrc ~/.zshrc
cp starship.toml ~/.config/starship.toml
cp -R nvim/. ~/.config/nvim/
cp tmux/tmux.conf ~/.config/tmux/tmux.conf
cp ghostty/config ~/.config/ghostty/config
cp git/ignore ~/.config/git/ignore
```

Install the tmux plugin manager, then start tmux and press the prefix followed by `I` to install its plugins:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

Neovim bootstraps lazy.nvim and installs its plugins on first launch. The configured language servers may require their own tools; Scala's Metals integration requires Coursier and a compatible JDK.

The `ros` alias and PostgreSQL path in `.zshrc` are specific to the original machine. Adjust them for your system. The Neovim lockfile records plugin versions; downloaded plugins, editor sessions, terminal state and credentials are excluded.

To update this repository after changing the live configuration, copy the relevant files back into it before committing.
