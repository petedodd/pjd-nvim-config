#!/usr/bin/env bash
# Install the system tools this Neovim config relies on (the "Prerequisites" table in CHEATSHEET.md).
# Detects macOS (Homebrew), Ubuntu / Debian / Linux Mint (apt) and Arch / CachyOS (pacman),
# reports what is already there, and asks before installing each missing item.
# Core tools default to yes, language extras to no. Stata, MATLAB and Mathematica are licensed
# and are only reported: they have to be installed by hand.
# If Ghostty is the terminal, it also offers, one by one, the Ghostty config changes that free
# keys this config uses (CHEATSHEET.md, "Ghostty key clashes"); the config is backed up first.
#
# Usage: scripts/install-prereqs.sh [--check] [--yes] [--dry-run] [--os mac|apt|arch]
#   --check    only report what is installed and what is missing
#   --yes      install everything missing without asking (and apply the Ghostty fixes, except the
#              UK-keyboard one, which always asks)
#   --dry-run  print the commands instead of running them
#   --os       pretend to be on that platform (with --dry-run, to see its commands)
#
# Written for bash 3.2 (the macOS default): no associative arrays, mapfile or ${var,,}.

set -u

NVIM_MIN=0.11
NODE_MIN=20
TS_MIN=0.26.1

CHECK=0 YES=0 DRY=0 OS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK=1 ;;
    --yes | -y) YES=1 ;;
    --dry-run | -n) DRY=1 ;;
    --os) OS="$2"; shift ;;
    -h | --help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

# ---------------------------------------------------------------------------- helpers

if [ -t 1 ]; then
  B=$'\033[1m' G=$'\033[32m' R=$'\033[31m' Y=$'\033[33m' D=$'\033[2m' N=$'\033[0m'
else
  B="" G="" R="" Y="" D="" N=""
fi

have() { command -v "$1" >/dev/null 2>&1; }
say() { printf '%s\n' "$*"; }
warn() { printf '%s\n' "${Y}$*${N}" >&2; }

# run CMD ARGS...: echo it, then run it (unless --dry-run)
run() {
  say "${D}+ $*${N}"
  [ "$DRY" = 1 ] || "$@"
}
# run_sh 'shell string': for pipelines such as curl ... | sh
run_sh() {
  say "${D}+ $1${N}"
  [ "$DRY" = 1 ] || bash -c "$1"
}

# ask "question" Y|N -> 0 for yes. Reads from the terminal, so `curl ... | bash` still works.
ask() {
  local def="$2" hint ans
  if [ "$YES" = 1 ]; then return 0; fi
  if [ "$def" = Y ]; then hint="[Y/n]"; else hint="[y/N]"; fi
  if (: </dev/tty) 2>/dev/null; then
    printf '%s %s ' "$1" "$hint" >/dev/tty
    read -r ans </dev/tty || ans=""
  else
    ans=""
  fi
  [ -z "$ans" ] && ans="$def"
  case "$ans" in [Yy]*) return 0 ;; *) return 1 ;; esac
}

# ver_ge 0.11.2 0.11 -> true when the first version is at least the second
ver_ge() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    n = split(a, x, "."); m = split(b, y, ".")
    for (i = 1; i <= 3; i++) {
      if (x[i] + 0 > y[i] + 0) exit 0
      if (x[i] + 0 < y[i] + 0) exit 1
    }
    exit 0 }'
}

# ---------------------------------------------------------------------------- platform

DISTRO=""
if [ -z "$OS" ]; then
  if [ "$(uname -s)" = Darwin ]; then
    OS=mac DISTRO="macOS $(sw_vers -productVersion 2>/dev/null)"
  elif [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    DISTRO="${PRETTY_NAME:-$ID}"
    case " ${ID:-} ${ID_LIKE:-} " in
      *" arch "* | *" cachyos "* | *" manjaro "* | *" endeavouros "*) OS=arch ;;
      *" ubuntu "* | *" debian "* | *" linuxmint "*) OS=apt ;;
    esac
  fi
fi
case "$OS" in
  mac | apt | arch) ;;
  *) echo "Unsupported system (${DISTRO:-$(uname -s)}): this script knows macOS, Ubuntu/Debian/Mint and Arch/CachyOS." >&2
     exit 1 ;;
esac
[ -z "$DISTRO" ] && DISTRO="$OS (forced)"

SUDO=""
if [ "$OS" != mac ] && [ "$(id -u)" != 0 ]; then SUDO=sudo; fi

ARCH=$(uname -m)
APT_UPDATED=0
AUR=""
for h in paru yay; do have "$h" && { AUR="$h"; break; }; done

# pkg PKG...: install packages with the platform's package manager
pkg() {
  case "$OS" in
    mac) run brew install "$@" ;;
    apt)
      if [ "$APT_UPDATED" = 0 ]; then run $SUDO apt-get update; APT_UPDATED=1; fi
      run $SUDO apt-get install -y "$@" ;;
    arch) run $SUDO pacman -S --needed --noconfirm "$@" ;;
  esac
}
cask() { run brew install --cask "$@"; }

# apt_version PKG -> upstream version apt would install ("" if none), e.g. 0.11.6
apt_version() {
  apt-cache policy "$1" 2>/dev/null | awk '/Candidate:/ {print $2}' |
    sed -e 's/^[0-9]*://' -e 's/[^0-9.].*//' | grep -v '^$' || true
}

ensure_local_bin() {
  run mkdir -p "$HOME/.local/bin"
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) warn "Add ~/.local/bin to your PATH (fish: fish_add_path ~/.local/bin; bash/zsh: export PATH=\"\$HOME/.local/bin:\$PATH\")." ;;
  esac
}

# ---------------------------------------------------------------------------- items
# Each item has: a label, a "needed for" note, a check (0 = installed) and an installer.

CORE="neovim build treesitter node python search font"
EXTRA="lazygit ipython r rpkgs quarto julia rust cmake fortran tex pdf pandoc gnuplot octave ruby lua sbcl emacs"
MANUAL="stata matlab mathematica"

label() {
  case "$1" in
    neovim) echo "Neovim >= $NVIM_MIN|everything" ;;
    build) echo "git, curl, unzip, C compiler, make|lazy.nvim, Mason, Treesitter parsers" ;;
    treesitter) echo "tree-sitter CLI >= $TS_MIN|building Treesitter parsers" ;;
    node) echo "Node.js >= $NODE_MIN + npm|Copilot, npm-based Mason packages" ;;
    python) echo "Python 3 with venv and pip|Mason's Python tools, debugpy, Python REPL, :Badders" ;;
    search) echo "ripgrep, fd|<Leader>fw, <Leader>ff" ;;
    font) echo "A Nerd Font (JetBrainsMono)|icons" ;;
    lazygit) echo "lazygit|<Leader>gg" ;;
    ipython) echo "IPython|nicer Python REPL (%whos, magics)" ;;
    r) echo "R|R.nvim, R language server" ;;
    rpkgs) echo "R packages languageserver, lintr, styler|R LSP, linting, formatting" ;;
    quarto) echo "Quarto CLI|render .qmd documents" ;;
    julia) echo "Julia (juliaup)|Julia LSP and REPL" ;;
    rust) echo "Rust (rustup, cargo)|Rust pack" ;;
    cmake) echo "CMake|CMake pack" ;;
    fortran) echo "gfortran|Fortran" ;;
    tex) echo "TeX Live (latexmk)|VimTeX" ;;
    pdf) echo "PDF viewer (Skim / zathura / Okular)|VimTeX view, SyncTeX" ;;
    pandoc) echo "pandoc|Markdown and Org export" ;;
    gnuplot) echo "gnuplot|gnuplot REPL" ;;
    octave) echo "Octave|MATLAB-file REPL when MATLAB is absent" ;;
    ruby) echo "Ruby (irb)|Ruby REPL" ;;
    lua) echo "Lua|Lua REPL (else Neovim's own LuaJIT is used)" ;;
    sbcl) echo "SBCL (Common Lisp)|Common Lisp REPL" ;;
    emacs) echo "Emacs|Emacs Lisp REPL" ;;
    stata) echo "Stata|Stata REPL" ;;
    matlab) echo "MATLAB|MATLAB REPL" ;;
    mathematica) echo "Mathematica / Wolfram Engine|Wolfram LSP and REPL" ;;
  esac
}

check() {
  case "$1" in
    neovim) have nvim && ver_ge "$(nvim --version | head -1 | sed 's/^NVIM v//; s/[^0-9.].*//')" "$NVIM_MIN" ;;
    build)
      if [ "$OS" = mac ]; then xcode-select -p >/dev/null 2>&1; return; fi
      have git && have curl && have unzip && have make && { have cc || have gcc || have clang; } ;;
    treesitter)
      # run it: Mason's build is on disk but does not start where glibc is too old
      local ts
      for ts in tree-sitter "$HOME/.cargo/bin/tree-sitter" "$HOME/.local/share/nvim/mason/bin/tree-sitter"; do
        ver_ge "$("$ts" --version 2>/dev/null | awk '{print $2}')" "$TS_MIN" && return 0
      done
      return 1 ;;
    node) have node && have npm && ver_ge "$(node --version | sed 's/^v//')" "$NODE_MIN" ;;
    python) have python3 && python3 -c 'import venv, ensurepip' 2>/dev/null && python3 -m pip --version >/dev/null 2>&1 ;;
    search) have rg && { have fd || have fdfind; } ;;
    font)
      if [ "$OS" = mac ]; then
        ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -qi 'nerd'
      else
        have fc-list && fc-list 2>/dev/null | grep -qi 'nerd'
      fi ;;
    lazygit) have lazygit ;;
    ipython) have ipython || have ipython3 ;;
    r) have R ;;
    rpkgs) have Rscript && Rscript -e 'for (p in c("languageserver","lintr","styler")) if (!requireNamespace(p, quietly=TRUE)) quit(status=1)' >/dev/null 2>&1 ;;
    quarto) have quarto ;;
    julia) have julia || have juliaup || [ -x "$HOME/.juliaup/bin/julia" ] ;;
    rust) have cargo || [ -x "$HOME/.cargo/bin/cargo" ] ;;
    cmake) have cmake ;;
    fortran) have gfortran ;;
    tex) have latexmk ;;
    pdf) if [ "$OS" = mac ]; then [ -d /Applications/Skim.app ] || [ -d "$HOME/Applications/Skim.app" ]; else have zathura || have okular; fi ;;
    pandoc) have pandoc ;;
    gnuplot) have gnuplot ;;
    octave) have octave ;;
    ruby) have irb ;;
    sbcl) have sbcl || have clisp || have ecl ;;
    emacs) [ -n "$(type -P emacs)" ] || [ -d /Applications/Emacs.app ] ;;
    lua) have lua || have lua5.4 || have luajit || have lua5.3 || have lua5.1 ;;
    stata) have stata-mp || have stata-se || have stata ;;
    matlab) have matlab ;;
    mathematica) have WolframKernel || have wolfram || have math ;;
  esac
}

install_neovim_tarball() {
  local a
  case "$ARCH" in
    x86_64) a=x86_64 ;;
    aarch64 | arm64) a=arm64 ;;
    *) warn "No Neovim release build for $ARCH: build it from source (github.com/neovim/neovim)."; return 1 ;;
  esac
  say "Installing the official Neovim release into ~/.local/opt/nvim (the apt version is too old)."
  run mkdir -p "$HOME/.local/opt"
  run_sh "curl -fL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$a.tar.gz | tar -xz -C '$HOME/.local/opt'"
  run rm -rf "$HOME/.local/opt/nvim"
  run mv "$HOME/.local/opt/nvim-linux-$a" "$HOME/.local/opt/nvim"
  ensure_local_bin
  run ln -sf "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
}

install_fnm_node() {
  say "Installing Node via fnm (Node version manager), as the packaged Node is older than $NODE_MIN."
  run_sh "curl -fsSL https://fnm.vercel.app/install | bash"
  run_sh "export PATH=\"\$HOME/.local/share/fnm:\$PATH\"; eval \"\$(fnm env)\"; fnm install --lts && fnm default lts-latest"
  warn "Open a new shell (fnm added itself to your shell config) so node is on PATH."
}

# Quarto is not in apt or the official Arch repos: use the .deb, or the release tarball in ~/.local/opt
install_quarto_linux() {
  local a
  case "$ARCH" in
    x86_64) a=amd64 ;;
    aarch64 | arm64) a=arm64 ;;
    *) warn "No Quarto build for $ARCH."; return 1 ;;
  esac
  local tag='$(curl -fsSL https://api.github.com/repos/quarto-dev/quarto-cli/releases/latest | sed -n "s/.*\"tag_name\": *\"v\([^\"]*\)\".*/\1/p")'
  if [ "$OS" = apt ]; then
    run_sh "v=$tag && tmp=\$(mktemp -d) && curl -fL -o \"\$tmp/quarto.deb\" https://github.com/quarto-dev/quarto-cli/releases/download/v\$v/quarto-\$v-linux-$a.deb && $SUDO apt-get install -y \"\$tmp/quarto.deb\"; rm -rf \"\$tmp\""
  else
    run mkdir -p "$HOME/.local/opt"
    run_sh "v=$tag && rm -rf '$HOME/.local/opt/quarto' && mkdir -p '$HOME/.local/opt/quarto' && curl -fL https://github.com/quarto-dev/quarto-cli/releases/download/v\$v/quarto-\$v-linux-$a.tar.gz | tar -xz --strip-components=1 -C '$HOME/.local/opt/quarto'"
    ensure_local_bin
    run ln -sf "$HOME/.local/opt/quarto/bin/quarto" "$HOME/.local/bin/quarto"
  fi
}

install_juliaup_script() { run_sh "curl -fsSL https://install.julialang.org | sh -s -- --yes"; }
install_rustup_script() { run_sh "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y"; }

install() {
  case "$1:$OS" in
    neovim:mac) pkg neovim ;;
    neovim:arch) pkg neovim ;;
    neovim:apt)
      if ver_ge "$(apt_version neovim)" "$NVIM_MIN"; then pkg neovim; else install_neovim_tarball; fi ;;

    build:mac)
      # the Command Line Tools provide git, make and clang (curl and unzip ship with macOS);
      # /usr/bin/git exists even without them, as a stub that offers to install them
      run xcode-select --install
      warn "Finish the Command Line Tools installer that just opened, then run this script again."
      return 1 ;;
    build:apt) pkg git curl unzip build-essential ;;
    build:arch) pkg git curl unzip base-devel ;;

    treesitter:mac) pkg tree-sitter-cli ;;
    treesitter:arch) pkg tree-sitter-cli ;;
    treesitter:apt)
      # apt's version is too old. Mason's build needs glibc 2.39 (Ubuntu 24.04 / Mint 22); otherwise compile it.
      if ver_ge "$(getconf GNU_LIBC_VERSION | awk '{print $2}')" 2.39; then
        say "Nothing to do: Neovim installs it with Mason on first start."
      elif have cargo || [ -x "$HOME/.cargo/bin/cargo" ]; then
        run_sh "PATH=\"\$HOME/.cargo/bin:\$PATH\" cargo install --locked tree-sitter-cli"
        warn "Make sure ~/.cargo/bin is on your PATH."
      else
        warn "This system's glibc is too old for Mason's tree-sitter: install Rust (below), then run this script again."
        return 1
      fi ;;

    node:mac) pkg node ;;
    node:arch) pkg nodejs npm ;;
    node:apt)
      if ver_ge "$(apt_version nodejs)" "$NODE_MIN"; then pkg nodejs npm; else install_fnm_node; fi ;;

    python:mac) pkg python ;;
    python:apt) pkg python3 python3-venv python3-pip ;;
    python:arch) pkg python python-pip ;;

    search:mac) pkg ripgrep fd ;;
    search:apt) pkg ripgrep fd-find ;; # the command is `fdfind`; snacks finds it under that name
    search:arch) pkg ripgrep fd ;;

    font:mac) cask font-jetbrains-mono-nerd-font ;;
    font:arch) pkg ttf-jetbrains-mono-nerd ;;
    font:apt)
      pkg fontconfig unzip
      run mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerd"
      run_sh "tmp=\$(mktemp -d) && curl -fL -o \"\$tmp/f.zip\" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip && unzip -oq \"\$tmp/f.zip\" -d '$HOME/.local/share/fonts/JetBrainsMonoNerd' && rm -rf \"\$tmp\""
      run fc-cache -f ;;

    lazygit:apt)
      if [ -n "$(apt_version lazygit)" ]; then pkg lazygit
      else warn "lazygit is not packaged for this release (it is from Ubuntu 24.04 / Mint 22): see github.com/jesseduffield/lazygit#installation"; return 1; fi ;;
    lazygit:*) pkg lazygit ;;

    ipython:apt) pkg python3-ipython ;;
    ipython:*) pkg ipython ;;

    r:mac) cask r ;;
    r:apt) pkg r-base r-base-dev libxml2-dev libcurl4-openssl-dev libssl-dev
           say "Ubuntu's own R can lag behind: CRAN's apt repository (cran.r-project.org/bin/linux/ubuntu) has the current one." ;;
    r:arch) pkg r ;;

    rpkgs:*)
      have Rscript || { warn "Install R first."; return 1; }
      run Rscript -e 'lib <- Sys.getenv("R_LIBS_USER"); dir.create(lib, recursive = TRUE, showWarnings = FALSE); .libPaths(c(lib, .libPaths())); install.packages(c("languageserver", "lintr", "styler"), lib = lib, repos = "https://cloud.r-project.org")' ;;

    quarto:mac) cask quarto ;;
    quarto:*) install_quarto_linux ;;

    julia:mac) pkg juliaup ;;
    julia:apt) install_juliaup_script ;;
    julia:arch) if [ -n "$AUR" ]; then run "$AUR" -S --needed --noconfirm juliaup; else install_juliaup_script; fi ;;

    rust:arch) pkg rustup && run rustup default stable ;;
    rust:*) install_rustup_script ;;

    cmake:*) pkg cmake ;;

    fortran:mac) pkg gcc ;;
    fortran:apt) pkg gfortran ;;
    fortran:arch) pkg gcc-fortran ;;

    tex:mac)
      if ask "  Full MacTeX (about 6 GB)? No installs the small BasicTeX plus latexmk instead." N; then cask mactex
      else cask basictex && run_sh "eval \"\$(/usr/libexec/path_helper)\"; sudo tlmgr update --self && sudo tlmgr install latexmk"; fi ;;
    tex:apt)
      if ask "  Full TeX Live (texlive-full, about 6 GB)? No installs texlive-latex-extra + latexmk (about 600 MB)." N; then pkg texlive-full
      else pkg texlive-latex-extra latexmk; fi ;;
    tex:arch) pkg texlive ;;

    pdf:mac) cask skim ;;
    pdf:apt) pkg zathura ;;
    pdf:arch) pkg zathura zathura-pdf-mupdf ;;

    pandoc:arch) pkg pandoc-cli ;;
    pandoc:*) pkg pandoc ;;
    gnuplot:*) pkg gnuplot ;;
    octave:*) pkg octave ;;
    ruby:arch) pkg ruby ruby-irb ;; # Arch packages irb separately
    ruby:*) pkg ruby ;;
    sbcl:*) pkg sbcl ;;
    emacs:mac) cask emacs ;;
    emacs:apt) pkg emacs-nox ;;
    emacs:arch) pkg emacs-nox ;;
    lua:apt) pkg lua5.4 ;;
    lua:*) pkg lua ;;
  esac
}

manual_note() {
  case "$1" in
    stata) say "    Stata is licensed: install it by hand from stata.com, then put its folder on PATH" \
               "(e.g. /usr/local/stata19) so stata-mp, stata-se or stata is found." ;;
    matlab) say "    MATLAB is licensed: install it by hand from mathworks.com and make sure \`matlab\` is on PATH." \
                "Until then .m files use Octave (above) if it is installed." ;;
    mathematica) say "    Mathematica is licensed: install it by hand from wolfram.com (or the free Wolfram Engine for" \
                     "developers, wolfram.com/engine) so WolframKernel and wolfram are on PATH." ;;
  esac
}

# ---------------------------------------------------------------------------- Ghostty
# Ghostty's default keybindings take keys this config uses before Neovim sees them. Each fix is a
# block of lines for Ghostty's config; a fix counts as applied when all its lines are there.

GHOSTTY_CONF=""
ghostty_find() {
  have ghostty || [ -d /Applications/Ghostty.app ] || [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty" ] || return 1
  local d f
  for d in "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty" "$HOME/Library/Application Support/com.mitchellh.ghostty"; do
    for f in config.ghostty config; do
      if [ -f "$d/$f" ]; then GHOSTTY_CONF="$d/$f"; return 0; fi
    done
  done
  # no config yet: Ghostty 1.2+ reads config.ghostty
  GHOSTTY_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty"
}

# Fixes for this platform. Ctrl+Enter, Ctrl+Shift+Enter and Alt+digit are Ghostty defaults on
# Linux only; on macOS Option has to be made to send Alt.
if [ "$OS" = mac ]; then GHOSTTY_FIXES="optalt ukhash"; else GHOSTTY_FIXES="ctrlenter ctrlshiftenter altdigits"; fi

ghostty_desc() {
  case "$1" in
    ctrlenter) echo "Free Ctrl+Enter (Ghostty: fullscreen, still on F11) for sending code to a console" ;;
    ctrlshiftenter) echo "Free Ctrl+Shift+Enter (Ghostty: zoom split) for a console in a horizontal split" ;;
    altdigits) echo "Free Alt+1..Alt+9 (Ghostty: go to tab) for jumping to Neovim buffer tabs" ;;
    optalt) echo "Make the left Option key send Alt, for Neovim's <M-...> keys (right Option still types é, ©, ...)" ;;
    ukhash) echo "UK keyboard only: give left Option+3 back to typing # (then <M-3> never reaches Neovim)" ;;
  esac
}
ghostty_lines() {
  local i
  case "$1" in
    ctrlenter) echo "keybind = ctrl+enter=unbind" ;;
    ctrlshiftenter) echo "keybind = ctrl+shift+enter=unbind" ;;
    altdigits) for i in 1 2 3 4 5 6 7 8 9; do echo "keybind = alt+$i=unbind"; echo "keybind = alt+digit_$i=unbind"; done ;;
    optalt) echo "macos-option-as-alt = left" ;;
    ukhash) echo 'keybind = alt+3=text:\x23' ;;
  esac
}
ghostty_applied() {
  [ -f "$GHOSTTY_CONF" ] || return 1
  local l
  while IFS= read -r l; do
    grep -qxF -- "$l" "$GHOSTTY_CONF" || return 1
  done <<EOF2
$(ghostty_lines "$1")
EOF2
}

ghostty_report() {
  ghostty_find || return 0
  say "${B}Ghostty key fixes${N} ${D}($GHOSTTY_CONF)${N}"
  local id
  for id in $GHOSTTY_FIXES; do
    if ghostty_applied "$id"; then
      printf '  %s%-4s%s %s\n' "$G" ok "$N" "$(ghostty_desc "$id")"
    else
      printf '  %s%-4s%s %s\n' "$R" "--" "$N" "$(ghostty_desc "$id")"
    fi
  done
}

ghostty_fix() {
  ghostty_find || return 0
  local id def backed_up=0 changed=""
  for id in $GHOSTTY_FIXES; do
    ghostty_applied "$id" && continue
    say ""
    say "${B}Ghostty:${N} $(ghostty_desc "$id"). Adds to $GHOSTTY_CONF:"
    ghostty_lines "$id" | sed 's/^/    /'
    if [ "$id" = optalt ]; then
      grep -q '^[[:space:]]*macos-option-as-alt' "$GHOSTTY_CONF" 2>/dev/null &&
        say "    (replaces your current: $(grep '^[[:space:]]*macos-option-as-alt' "$GHOSTTY_CONF" | tail -1))"
    fi
    if [ "$id" = ukhash ]; then
      # never on --yes: only right for a UK layout
      local old="$YES"; YES=0
      ask "Apply it?" N; local ok=$?
      YES="$old"
      [ "$ok" = 0 ] || continue
    else
      ask "Apply it?" Y || continue
    fi
    if [ "$backed_up" = 0 ] && [ -f "$GHOSTTY_CONF" ]; then
      run cp "$GHOSTTY_CONF" "$GHOSTTY_CONF.bak-$(date +%Y%m%d-%H%M%S)"
      backed_up=1
    fi
    run mkdir -p "$(dirname "$GHOSTTY_CONF")"
    say "${D}+ append to $GHOSTTY_CONF${N}"
    if [ "$DRY" = 0 ]; then
      { printf '\n# %s (added by nvim scripts/install-prereqs.sh)\n' "$(ghostty_desc "$id")"
        ghostty_lines "$id"; } >>"$GHOSTTY_CONF"
    fi
    changed="$changed $id"
  done
  if [ -n "$changed" ]; then
    say ""
    say "Ghostty config changed:$changed. Reload it with Ctrl+Shift+, (macOS: Cmd+Shift+,) or open a new window."
  fi
}

# ---------------------------------------------------------------------------- main

say "${B}Neovim config prerequisites${N}: $DISTRO (${OS}$( [ "$DRY" = 1 ] && echo ', dry run'))"

if [ "$OS" = mac ] && ! have brew; then
  say "Homebrew is not installed; every macOS step uses it."
  if [ "$CHECK" = 0 ] && ask "Install Homebrew now?" Y; then
    run_sh '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
  fi
  if ! have brew && [ "$DRY" = 0 ] && [ "$CHECK" = 0 ]; then echo "Homebrew is needed; see brew.sh." >&2; exit 1; fi
fi

missing_core="" missing_extra="" missing_manual=""
show() {
  local id="$1" l
  l=$(label "$id")
  if check "$id"; then
    printf '  %s%-4s%s %-44s %s%s%s\n' "$G" ok "$N" "${l%%|*}" "$D" "${l#*|}" "$N"
    return 0
  fi
  printf '  %s%-4s%s %-44s %s%s%s\n' "$R" "--" "$N" "${l%%|*}" "$D" "${l#*|}" "$N"
  return 1
}
say ""
say "${B}Core${N}"
for id in $CORE; do show "$id" || missing_core="$missing_core $id"; done
say "${B}Languages and extras${N}"
for id in $EXTRA; do show "$id" || missing_extra="$missing_extra $id"; done
say "${B}Licensed (install by hand)${N}"
for id in $MANUAL; do show "$id" || missing_manual="$missing_manual $id"; done

if [ "$CHECK" = 1 ]; then
  ghostty_report
  exit 0
fi
if [ -z "$missing_core$missing_extra" ]; then
  say ""
  say "Nothing to install."
fi

done_list="" failed_list="" skipped_list=""
offer() {
  local id="$1" def="$2" l
  l=$(label "$id")
  say ""
  if ask "Install ${B}${l%%|*}${N} (${l#*|})?" "$def"; then
    if install "$id"; then done_list="$done_list $id"; else failed_list="$failed_list $id"; fi
  else
    skipped_list="$skipped_list $id"
  fi
}
for id in $missing_core; do offer "$id" Y; done
for id in $missing_extra; do offer "$id" N; done

if [ -n "$missing_manual" ]; then
  say ""
  say "${B}Not installed, and this script cannot install them:${N}"
  for id in $missing_manual; do say "  $(label "$id" | cut -d'|' -f1)"; manual_note "$id"; done
fi

ghostty_fix

say ""
[ -n "$done_list" ] && say "${G}Installed:${N}$done_list"
[ -n "$failed_list" ] && say "${R}Failed or needs attention:${N}$failed_list"
[ -n "$skipped_list" ] && say "${D}Skipped:${N}$skipped_list"
say ""
say "Next: start nvim (lazy.nvim installs plugins, Mason the language servers), then :checkhealth."
case " $done_list " in *" font "*) say "Select the JetBrainsMono Nerd Font in your terminal's settings." ;; esac
say "Copilot needs a one-off :Copilot auth."
[ -n "$failed_list" ] && exit 1
exit 0
