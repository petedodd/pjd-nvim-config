# What? Why?

Neovim is a powerful text editor that can be used as an IDE.
This is a personal Neovim config on top of the AstroNvim configuration framework.

Key goals are to provide a consistent REPL interaction across a number of languages,
and a reproducible set-up that works across common Linux flavours and Mac OSX.

I am moving to neovim from 20+ years using Emacs, which reflects in some of my choices.
I am a mathematical modeller professionally, which is the other big driver of what I have included.
My main motivation for changing from Emacs was wanting a faster, terminal-friendly experience,
with modern tooling and fixes to a number of things that were glitchy for me.
In particular, I wanted a consistent REPL experience across a number of scripting languages.

This configuration was developed using Claude code.

**NOTE:** This is for AstroNvim v6 (Neovim 0.11+)

## 🛠️ Installation

#### Make a backup of your current nvim and shared folder

```shell
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

#### Clone the repository

```shell
git clone https://github.com/petedodd/pjd-nvim-config.git ~/.config/nvim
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

Plugins install themselves on first start, including the games (see *Games* in `CHEATSHEET.md`). One of these,
`:Badders`, is my own [badminton game](https://github.com/petedodd/badders); it only needs the Python 3 installed above.

## License

[GPL-3.0](LICENSE). Started from the [AstroNvim template](https://github.com/AstroNvim/template).
The license here covers my own additions; AstroNvim and the plugins are under their own licenses.
