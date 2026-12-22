# AstroNvim Template

**NOTE:** This is for AstroNvim v5+

A template for getting started with [AstroNvim](https://github.com/AstroNvim/AstroNvim)

## 🛠️ Installation

#### Make a backup of your current nvim and shared folder

```shell
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

#### Create a new user repository from this template

Press the "Use this template" button above to create a new repository to store your user configuration.

You can also just clone this repository directly if you do not want to track your user configuration in GitHub.

#### Clone the repository

```shell
git clone git@github.com:petedodd/nvim-config.git ~/.config/nvim
```

#### Install the system tools

```shell
~/.config/nvim/scripts/install-prereqs.sh
```

It detects macOS, Ubuntu/Debian/Mint or Arch/CachyOS, lists what is missing and asks before installing each item
(`--check` only reports, `--dry-run` prints the commands, `--yes` installs everything). If you use Ghostty, it also
offers, one at a time, the Ghostty config changes that free keys this config uses. See *Prerequisites* in `CHEATSHEET.md`.

#### Start Neovim

```shell
nvim
```
