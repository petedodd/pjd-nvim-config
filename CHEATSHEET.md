---
title: "Neovim / AstroNvim Cheat Sheet"
subtitle: "Custom keys for R, Python, MATLAB, Stata, gnuplot, C/C++, Fortran, Rust, LaTeX, Git (Neogit) and Markdown"
author: "pjd"
date: \today
geometry: margin=2.2cm
fontsize: 10pt
mainfont: "DejaVu Sans"
monofont: "DejaVu Sans Mono"
colorlinks: true
toc: true
toc-depth: 2
toc-title: "Contents"
header-includes: |
  \usepackage{iftex}
  \ifPDFTeX\DeclareUnicodeCharacter{2194}{\ensuremath{\leftrightarrow}}\fi
---

**Leader** is `Space`. **Local leader** is `,` (used by R.nvim, the Python/Julia REPL and VimTeX). Notation: `<Leader>ff` means press `Space`, release, then `f`, then `f`.

See also [AstroNvim shortcut list](https://docs.astronvim.com/mappings/) 

# Prerequisites (new machine)

Install with `git clone https://github.com/petedodd/pjd-nvim-config.git ~/.config/nvim`, then start `nvim`: lazy.nvim
installs the plugins and Mason installs the language servers, formatters and debuggers (lua-ls,
r-languageserver, basedpyright, ruff, debugpy, clangd, fortls, rust-analyzer, ...). Mason and Treesitter
need the **core** tools below on the system first; the rest are only needed for the features they serve.
`:checkhealth` reports anything missing; `:Mason` shows what installed.

**Install script:** `~/.config/nvim/scripts/install-prereqs.sh` does the table below for you. It detects macOS (Homebrew,
installed if missing), Ubuntu/Debian/Mint (apt) or Arch/CachyOS (pacman), lists what is there and what is missing, and asks
before each missing item (core tools default to yes, the rest to no). `--check` only reports, `--dry-run` prints the
commands without running them, `--yes` installs everything. Where apt's Neovim or Node is too old (e.g. Mint 21) it uses
the official Neovim build in `~/.local/opt/nvim` and Node via `fnm`. It also offers the R packages of note 3 and, for TeX,
a choice between the full and a small install. Quarto (not in apt or the Arch repos) comes from its GitHub release: the `.deb` on
Ubuntu/Mint, the tarball in `~/.local/opt/quarto` on Arch. Stata, MATLAB and Mathematica are only reported: they are licensed
and installed by hand. If Ghostty is installed, it then offers each Ghostty key fix below separately (Linux: the
Ctrl+Enter, Ctrl+Shift+Enter and Alt+digit unbinds; macOS: Option as Alt, and the UK `#` fix, which always asks), backing
up the Ghostty config before the first change; `--check` shows which are already in place.

| Tool | Needed for | macOS (Homebrew) | Ubuntu/Debian (`apt install`) | Arch/CachyOS (`pacman -S`) |
|---|---|---|---|---|
| Neovim (recent) | everything | `brew install neovim` | `sudo snap install nvim --classic` | `neovim` |
| git, curl, unzip, C compiler, make | lazy.nvim, Mason, Treesitter parsers | `xcode-select --install` | `git curl unzip build-essential` | `git curl unzip base-devel` |
| tree-sitter CLI (0.26.1+) | **core**: building Treesitter parsers | `brew install tree-sitter-cli` | Mason installs it (24.04+); older: `cargo install --locked tree-sitter-cli` | `tree-sitter-cli` |
| Node.js + npm | **core**: Copilot, stan-language-server and other npm-based Mason packages | `brew install node` | `nodejs npm` | `nodejs npm` |
| Python 3 (with venv, pip) | **core**: Mason's Python tools, debugpy, Python REPL, `:Badders` (3.9+) | `brew install python` | `python3 python3-venv python3-pip` | `python python-pip` |
| ripgrep, fd | `<Leader>fw`, `<Leader>ff` | `brew install ripgrep fd` | `ripgrep fd-find` | `ripgrep fd` |
| A Nerd Font | icons | see note 1 | see note 1 | see note 1 |
| lazygit | `<Leader>gg` | `brew install lazygit` | `lazygit` (24.04+) | `lazygit` |
| R | R.nvim, R language server | CRAN installer (cran.r-project.org) | `r-base r-base-dev` | `r` |
| Julia | Julia pack and REPL | `brew install juliaup` | juliaup, note 2 | `juliaup` (AUR) |
| Rust (cargo) | Rust pack | `brew install rustup`, then `rustup-init` | rustup, note 2 | `rustup` |
| CMake | CMake pack | `brew install cmake` | `cmake` | `cmake` |
| gfortran | Fortran | `brew install gcc` | `gfortran` | `gcc-fortran` |
| TeX Live (`latexmk`) | VimTeX | `brew install --cask mactex` | `texlive-full` | `texlive` |
| PDF viewer | VimTeX view / SyncTeX | `brew install --cask skim` | `zathura` | `zathura-pdf-mupdf` |
| pandoc | Markdown export, Org export | `brew install pandoc` | `pandoc` | `pandoc` |
| gnuplot, Octave | REPL keys (optional) | `brew install gnuplot octave` | `gnuplot octave` | `gnuplot octave` |
| Ruby (`irb`), Lua | REPL keys (optional; Node is above). Without Lua, Neovim's own LuaJIT is used | `brew install ruby lua` | `ruby lua5.4` | `ruby lua` |
| Quarto CLI | rendering `.qmd` | `brew install --cask quarto` | `.deb` from github.com/quarto-dev/quarto-cli/releases | release tarball (install script) |
| Mathematica / Wolfram Engine | Wolfram LSP and REPL (optional, licensed) | by hand, wolfram.com | by hand | by hand |
| SBCL, Emacs | Common Lisp / Emacs Lisp REPL keys (optional) | `brew install sbcl`, `brew install --cask emacs` | `sbcl emacs-nox` | `sbcl emacs-nox` |

1. **Nerd Font:** macOS `brew install --cask font-jetbrains-mono-nerd-font`; Ubuntu: download a font from
   nerdfonts.com and unzip it into `~/.local/share/fonts`, then `fc-cache -f`; Arch `pacman -S ttf-jetbrains-mono-nerd`. Then select it in the terminal.
2. **Julia / Rust on Ubuntu:** the apt versions are old; use the official installers
   `curl -fsSL https://install.julialang.org | sh` and `curl https://sh.rustup.rs -sSf | sh`.
3. **R packages:** in R, `install.packages(c("languageserver", "lintr", "styler"))`.
4. **Python projects:** see the venv note under *Python*.
5. **Copilot:** a one-off `:Copilot auth` (needs a GitHub account with Copilot access).
6. **Smaller TeX on Ubuntu:** `texlive-latex-extra latexmk` instead of `texlive-full`.

## Ghostty key clashes

Several keys used here are taken by Ghostty's defaults before Neovim sees them. The fixes go in
`~/.config/ghostty/config.ghostty` (outside this repo); reload with `Ctrl+Shift+,` (Linux) or open a new window.
`scripts/install-prereqs.sh` offers to add each of them for you (see *Prerequisites*).
`ghostty +list-keybinds` lists Ghostty's bindings (add `--default` for the built-in ones).

| Key | Ghostty default | Used here for | Fix in Ghostty config |
|---|---|---|---|
| `Ctrl+Enter` | Linux: fullscreen | Start console / send statement | `keybind = ctrl+enter=unbind` (fullscreen stays on F11) |
| `Ctrl+Shift+Enter` | Linux: zoom split | Same, console in a horizontal split | `keybind = ctrl+shift+enter=unbind` |
| `Alt+1` .. `Alt+9` | Linux: go to Ghostty tab | `<M-1>` .. `<M-9>`: jump to buffer tab | `keybind = alt+1=unbind` and `keybind = alt+digit_1=unbind`, ... up to 9 (both names are bound) |
| `Option+...` | macOS: types special characters | all `<M-...>` keys | `macos-option-as-alt = left` (right Option still types é, ©, ...) |
| `Option+3` | (then) Alt+3, so UK `#` is lost | - | `keybind = alt+3=text:\x23`; `<M-3>` then never reaches Neovim |

Symptom of a clash: the key does nothing in Neovim (or Ghostty does something else), although
`:verbose map <C-S-CR>` shows the mapping exists.

# Essentials

| Key | Action |
|---|---|
| `<Leader>ff` | Find files |
| `<Leader>fw` | Find word (grep) |
| `<Leader>fo` | Find recently opened files |
| `<Leader>fb` | Find open buffers |
| `<Leader>e` | Toggle file explorer |
| `<Leader>w` | Save file; in a new unnamed buffer, type a name after `:w ` (`<Tab>` completes paths) |
| `<Leader>c` | Close buffer |
| `]b` / `[b` | Next / previous buffer |
| `<M-1>` .. `<M-9>` | Jump to the 1st .. 9th buffer tab |
| `<Leader>bb` | Pick a buffer by the letter shown on its tab |
| `<C-h/j/k/l>` | Move to split left/down/up/right |
| `<Leader>tf` | Floating terminal |
| `<Leader>th` / `<Leader>tv` | Horizontal / vertical terminal |
| `<F7>` (inside terminal) | Hide the terminal; it keeps running and `<Leader>tf` / `<F7>` brings it back |
| `exit` or `<C-d>` (at shell prompt) | Kill the terminal for good (or `<C-\><C-n>` then `:bd!`) |
| `<Leader>pm` | Open Mason installer UI |

*`<M-...>` (Option) keys need the terminal to send Option as Alt/Meta. In Ghostty (`~/.config/ghostty/config.ghostty`, outside this repo) only the **left** Option does: `macos-option-as-alt = left`, so right Option still types special characters (é, ©, ...). Because that takes left Option+3 away from typing `#` on a UK keyboard, `keybind = alt+3=text:\x23` puts it back. The cost: `<M-3>` (jump to tab 3) never reaches Neovim; use `<Leader>bb` or `]b` instead. Reload with `Ctrl+Shift+,`. On Linux, Ghostty also takes `Ctrl+Enter`, `Ctrl+Shift+Enter` and `Alt+1`..`Alt+9` by default: see "Ghostty key clashes" above.*

Completion menu on the command line (`:`): it does not pop up by itself, press `<Tab>` to open it.

| Key (command line) | Action |
|---|---|
| `<Tab>` / `<S-Tab>` | Open the menu / move down / move up |
| `<Down>` / `<Up>` (also `<C-n>` / `<C-p>`, `<Right>` / `<Left>`) | Move down / up in the menu (with no menu open, `<Up>`/`<Down>` recall command history) |
| `<C-y>` / `<C-e>` / `<End>` | Accept / cancel (restore what you typed) / hide the menu |

## AstroNvim highlights

Press `Space` and **wait**: a which-key popup lists every key that can follow (it also works after `g`, `z`,
`]`, `"` etc.). `<Leader>fk` searches all keymaps by description, so you rarely need to remember these exactly.

| Key | Action |
|---|---|
| `<Leader>e` | Toggle the file explorer (Neo-tree) |
| `<Leader>E` | Jump focus between the explorer and the file (`<Leader>o` is now Org) |
| `<Leader>ge` / `<Leader>be` | Floating explorer of git-changed files / open buffers |
| `<Leader>c` / `<Leader>bc` | Close current buffer / close **all other** buffers (keep just this one) |
| `<M-h/j/k/l>` (Option+hjkl) | Resize split: moves the divider left/down/up/right (works in terminals too) |
| `<M-r>` (Option+r) | Jump to the console (R / Python / Julia / terminal) and back |
| `<Leader>/` | Toggle comment on line (or selection in visual mode); `gcc` / `gc{motion}` also work |
| `<C-;>` / `gcA` | Comment at end of line, Emacs-style (also `<C-;>` in insert mode); jumps into an existing trailing comment |
| `<Leader>n` | New empty file (`<Leader>w` asks for a name; `:saveas name` renames later, keeping the old file) |
| `<Leader>R` | Rename the current file on disk |
| `<Leader>h` | Home screen (dashboard) |
| `<Leader>q` / `<Leader>Q` | Close window / quit Neovim (asks about unsaved files) |
| `<C-s>` / `<C-q>` | Force save / force quit window |
| `<Leader>fk` / `<Leader>fh` | Find keymaps / find help pages |
| `<Leader>f'` / `<Leader>fr` | Find marks / registers (past yanks and deletes) |
| `<Leader>ps` / `<Leader>pa` | Plugin status (Lazy) / update plugins and Mason tools |
| `<Leader>us` / `<Leader>un` / `<Leader>ud` | Toggle spellcheck / cycle line numbering / toggle diagnostics |

Inside the explorer (Neo-tree):

| Key | Action |
|---|---|
| `l` / `h` | Open file or folder / close folder (or go to parent) |
| `<CR>` / `s` / `S` / `t` | Open / in vertical split / in horizontal split / in new tab |
| `P` | Toggle a floating preview of the file (`<C-f>` / `<C-b>` scroll it) |
| `a` / `A` | Add file (end the name with `/` for a folder) / add folder |
| `r` / `b` | Rename / rename keeping the extension |
| `d` / `T` | Delete / move to trash |
| `y` / `x` / `p` | Copy / cut / paste (mark several with `y`/`x`, then `p` in the target folder) |
| `c` / `m` | Copy / move to a typed path |
| `z` / `Z` / `C` | Collapse all / expand all / collapse folder under cursor |
| `.` / `<BS>` | Make the folder under cursor the root / go up one level |
| `H` / `/` / `<C-x>` | Show/hide hidden files / fuzzy filter / clear filter |
| `<` / `>` | Switch source: files, buffers, git, diagnostics |
| `[g` / `]g` | Previous / next git-modified file |
| `i` / `Y` / `O` | File details / copy path (choose format) / open with the system app |
| `R` / `q` / `?` | Refresh / close the explorer / list all keys |

# Core editing (plain Vim)

Most commands take a count (`3w`, `5j`, `2dd`) and combine as *operator + motion*: `d` (delete), `c` (change),
`y` (yank/copy), `>`/`<` (indent), `gu`/`gU`/`g~` (case) followed by any motion or text object below.
`.` repeats the last change.

## Moving around

| Key | Action |
|---|---|
| `h` `j` `k` `l` | Left / down / up / right (`j`/`k` move by screen line on wrapped text) |
| `w` / `b` / `e` | Next word start / previous word start / word end |
| `W` / `B` / `E` | Same, but WORDs (only whitespace separates, e.g. `foo.bar(x)` is one) |
| `0` / `^` / `$` | Start of line / first non-blank / end of line |
| `f{c}` / `F{c}` | Jump to next / previous character `{c}` on the line; `;` / `,` repeat |
| `t{c}` / `T{c}` | Jump to just before / after `{c}` |
| `}` / `{` | Next / previous paragraph (blank-line separated) |
| `)` / `(` | Next / previous sentence |
| `%` | Jump to matching bracket |
| `gg` / `G` | First line / last line |
| `<C-d>` / `<C-u>` | Scroll half a page **d**own / **u**p |
| `<C-f>` / `<C-b>` | Scroll a full page **f**orward / **b**ack |
| `<C-e>` / `<C-y>` | Scroll the view one line, leaving the cursor where it is |
| `H` / `M` / `L` | Cursor to top / middle / bottom of the screen |
| `zz` / `zt` / `zb` | Scroll so cursor line is centre / top / bottom |
| `<C-o>` / `<C-i>` | Jump back / forward (through jump history) |
| `` `. `` | Jump to last edit |
| `ma` / `` `a `` | Set mark `a` / jump to it |

## Moving in insert mode (without pressing Esc)

| Key | Action |
|---|---|
| `<C-a>` / `<C-e>` | Start of line (first non-blank) / end of line (Emacs-style, added in this config) |
| Arrow keys | Move by character / line |
| `<S-Left>` / `<S-Right>` (or `<C-Left>` / `<C-Right>`) | Back / forward one word |
| `<Home>` / `<End>` | Start / end of line |
| `<C-Home>` / `<C-End>` | Start / end of file |
| `<C-o>{cmd}` | Run **one** normal-mode command, then return to insert mode |
| `<C-w>` / `<C-u>` / `<C-h>` | Delete word before cursor / delete back to start of line / backspace |

`<C-o>` works with any motion: `<C-o>w`, `<C-o>b`, `<C-o>f(`, `<C-o>zz` (centre screen), `<C-o>G`,
`<C-o>D` (delete to end of line), `<C-o>dd`. LaTeX's `<M-q>` is just `<C-o>gwip`.

Caveats:

- `<C-e>` is shared: if Copilot ghost text is showing it **dismisses** it; if the completion menu is open
  it **hides** it; otherwise it goes to end of line. Press it twice if needed.
- `<C-n>` / `<C-p>` / `<C-j>` / `<C-k>` drive the completion menu (and `<C-j>` accepts a Copilot line), not the cursor.
- `<M-letter>` (left Option in Ghostty) arrives as `Esc` + letter, so e.g. `<M-b>` moves back a word
  but leaves you in **normal** mode.
- Often quickest of all: `Esc` then `A` (append at end of line), `I` (insert at start), `o` / `O` (new line below / above).

## Going to a line

| Key | Action |
|---|---|
| `:42` then `Enter` | Go to line 42 |
| `42G` or `42gg` | Same, without the command line |
| `5j` / `5k` | Down / up 5 lines (the relative numbers in the gutter tell you the count) |
| `50%` | Go to the line halfway through the file |
| `<C-g>` | Show current line number, total lines and file name |
| `nvim +42 file.R` | Open a file at line 42 from the shell |

Jumps like `42G` go into the jump list, so `<C-o>` brings you back.

## Single characters

| Key | Action |
|---|---|
| `x` / `X` | Delete the character under / before the cursor |
| `5x` | Delete 5 characters |
| `r{c}` | Replace the character under the cursor with `{c}` (stay in normal mode) |
| `s` | Delete the character and start typing in its place |
| `xp` | Swap this character with the next one (fixes typos like `teh`) |
| `x`, move, `p` | Move a character: cut it, go somewhere, paste after the cursor |
| `~` | Toggle case of the character, then move right |
| `ga` | Show the character's code (decimal, hex, octal) |
| `<C-k>e'` (insert) | Digraph: type `é` (`:digraphs` lists them; `<C-v>u00e9` enters by Unicode code) |
| `<BS>` / `<Del>` (insert) | Delete before / under the cursor; `<C-w>` deletes the previous word |

## `i` versus `a`

These two letters mean different things depending on what comes before them:

- **On their own** (in normal mode) they start insert mode. The cursor sits *on* a character:
  `i` **i**nserts before it, `a` **a**ppends after it. `I` / `A` do the same at the start / end of the line.
- **After an operator** (`d`, `c`, `y`, `v`, `gU` ...) they begin a *text object*: `i` = **inner**
  (just the thing), `a` = **a**round (the thing plus its delimiters or trailing space).

With the cursor anywhere inside `print("hello world")`:

| Keys | Result |
|---|---|
| `ci"` | Changes `hello world`, keeps the quotes: `print("")`, typing goes between them |
| `ca"` | Changes `"hello world"` including the quotes: `print()`, typing goes inside the brackets |
| `di(` | Deletes the arguments: `print()` |
| `da(` | Deletes the brackets too: `print` |

For words, `diw` removes just the word (leaving a double space), while `daw` also takes one adjacent space,
so the sentence stays tidy. Rule of thumb: **`c` with `i`** to replace something, **`d` with `a`** to remove it.

## Text objects (use after an operator or in visual mode)

`i` = inner, `a` = around (includes surrounding space/delimiters); see above.

| Object | Meaning |
|---|---|
| `iw` / `aw` | Word |
| `is` / `as` | Sentence |
| `ip` / `ap` | Paragraph |
| `i(` `i[` `i{` / `a(` … | Inside / around brackets (`ib` = `i(`, `iB` = `i{`) |
| `i"` `i'` / `a"` … | Inside / around quotes |
| `it` / `at` | Inside / around an HTML/XML tag |

E.g. `ciw` change word, `dap` delete paragraph, `yi(` copy what's inside brackets, `vip` select paragraph.

## Selecting (visual mode)

| Key | Action |
|---|---|
| `v` | Character-wise selection |
| `V` | Line-wise selection |
| `<C-v>` | Block (column) selection; `I`/`A` then text + `Esc` inserts on every line |
| `o` | Jump to other end of selection |
| `gv` | Reselect last selection |
| `>` / `<` | Indent / dedent selection (`.` repeats) |
| `<Tab>` / `<S-Tab>` | Indent / dedent selection and keep it selected (AstroNvim) |

**Select to a search hit** (like Emacs `C-SPC C-s pattern`): press `v` then `/pattern<CR>`. This selects from the
cursor up to and including the first character of the next match; use `/pattern/e<CR>` to go to the end of the
match, or `?pattern<CR>` to search backwards. `n` / `N` extend the selection to further hits. You can skip the
selection and use the search as a motion straight after an operator, e.g. `d/pattern<CR>` deletes up to (but not
including) the match.

## Whole buffer ("select all")

| Key | Action |
|---|---|
| `ggVG` | Select everything (like Word's Ctrl+A); then `y`, `d`, `>`, `gU`, `:` ... |
| `ggyG` / `:%y` | Copy whole buffer, no selection (goes to the system clipboard) |
| `ggdG` / `:%d` | Delete everything |
| `gg=G` | Re-indent whole file |

`ggVGy` and `ggyG` copy the same text: use `V` when you want to see or adjust the selection first
(e.g. `k` to drop the last line), the direct form when you don't. `G` is line-wise, so `yG` / `dG` / `VG`
always include the **whole** last line. Avoid lowercase `ggvG`: character-wise, it stops at the cursor's
column on the last line and can cut off its end. `%` means "every line" in any `:` command (`:%s`, `:%y`, `:%d`).
Normal-mode `<C-a>` is *not* select-all: it increments the number under the cursor (`<C-x>` decrements).

## Word count

| Key | Action |
|---|---|
| `g<C-g>` (visual) | Count the selection: "Selected 3 of 42 Lines; 57 of 610 Words; ..." (selection of total) |
| `g<C-g>` (normal) | Cursor position plus total lines / words / bytes of the buffer |
| `:echo wordcount().words` | Buffer word total (in scripts; `.visual_words` for a selection) |

In **markdown, org and plain-text** buffers the statusline (right side, before the line:col) shows a live
`N words`; in visual mode it changes to `selected/total words`. A "word" is any run of non-blank characters,
so `don't` and `e.g.` count once, but a lone markdown `#` or `-` also counts. The `g<C-g>` message vanishes on
the next action: `:messages` brings it back. (Config: `lua/plugins/wordcount.lua`.)

## Editing

| Key | Action |
|---|---|
| `i` / `a` | Insert before / after cursor |
| `I` / `A` | Insert at start / end of line |
| `o` / `O` | Open new line below / above |
| `x` | Delete character |
| `dd` / `D` | Delete line / to end of line |
| `cc` / `C` | Change line / to end of line |
| `dw`, `d$`, `dip` | Delete word / to end of line / paragraph |
| `yy` / `Y` | Copy line / to end of line |
| `p` / `P` | Paste after / before cursor |
| `"+y` / `"+p` | Copy to / paste from system clipboard |
| `r{c}` | Replace one character with `{c}` |
| `R` | Overwrite mode |
| `J` | Join line below onto this one |
| `u` / `<C-r>` | Undo / redo |
| `.` | Repeat last change |
| `<C-a>` / `<C-x>` | Increment / decrement number under cursor |
| `gq{motion}` | Re-wrap text to `textwidth` (e.g. `gqap` reflows a paragraph) |
| `=ap` / `gg=G` | Re-indent paragraph / whole file |

## Highlighted comment keywords (like Emacs hl-todo)

Inside comments, these show bold and coloured, colon optional: `TODO` (warning), `FIXME` `BUG` (error), `HACK` (constant), `REVIEW` `CHECK` (keyword), `NOTE` `OK` `DONE` (success), `DEPRECATED` (doc). Only the first keyword on a line is highlighted. `<Leader>fT` lists them all in the project, `<Leader>fx` in this file, `<Leader>fX` in open buffers (`]T` / `[T` are taken by neotest). The lists match the words anywhere, not just in comments. Edit the list in `lua/plugins/todo-comments.lua`.

## Undo tree (visual undo history)

Vim's undo history is a *tree*, not a line: if you undo and then make a new change, the old "redo" branch
is kept, not thrown away. `jiaoshijie/undotree` (`lua/plugins/undotree.lua`) draws that tree so you can get
back to any earlier state, including ones `u`/`<C-r>` can no longer reach. History survives closing the file
(`undofile` is on).

| Key | Action |
|---|---|
| `<Leader>U` | Toggle the undo tree panel (left side, with a floating diff preview) |
| `g-` / `g+` | Step to the previous / next state in time, across branches (plain Vim, no panel needed) |
| `:earlier 10m` / `:later 10m` | Go back / forward 10 minutes (also `s`, `h`, `f` = file writes) |

Inside the undo tree panel:

| Key | Action |
|---|---|
| `j` / `k` | Move to next / previous state (preview shows its diff against the current text) |
| `J` / `K` | Move to next / previous state **and** apply it to the file |
| `gj` | Jump to the parent of the state under the cursor |
| `Enter` | Restore the file to the state under the cursor |
| `p` | Switch focus between tree and diff preview (e.g. to copy text from an old state) |
| `S` | Re-read the undo history (if the tree looks stale) |
| `q` | Close the panel |
| `:UndotreeClearHistory` | Wipe the buffer's undo history (`:w` to make it permanent) |
| `:UndotreeRename new.txt` | Rename the file, keeping its undo history |

## Pomodoro timer

| Key / command | Action |
|---|---|
| `<Leader>Ps` | Start a full session: 4 x 25 min work, 5 min breaks between, 15 min break at the end |
| `<Leader>Pw` / `<Leader>Pb` | Single 25 min work / 5 min break timer |
| `<Leader>Pp` | Pause / resume |
| `<Leader>Px` | Stop the latest timer (also ends the session) |
| `:TimerStart 40m Writing` | Timer of any length, with an optional name (`90s`, `1h30m`, ...) |

While a timer runs, the statusline (right side) shows the countdown, e.g. `Work 24:59`. When it ends you get a
message in nvim and a desktop notification. In a session the next step starts by itself. Timers belong to the
nvim they were started in: quitting it ends them. (`epwalsh/pomo.nvim`, config: `lua/plugins/pomo.lua`.)

## Capitalisation

| Key | Action |
|---|---|
| `~` | Toggle case of character under cursor (or selection) |
| `gUiw` / `guiw` | Word to UPPER / lower case |
| `g~iw` | Toggle case of word |
| `gUU` / `guu` | Whole line to UPPER / lower case |
| `U` / `u` (visual) | Selection to UPPER / lower case |
| `gs{motion}` | **S**entence case, e.g. `gsip` paragraph, `gsis` sentence, `gs$` to end of line |
| `gss` | Sentence case for the current line (`3gss` = 3 lines) |
| `gS{motion}` | Title Case, e.g. `gSip`, `gSiw` |
| `gSS` | Title Case for the current line (headings) |
| `gs` / `gS` (visual) | Sentence case / Title Case for the selection |

All of these repeat with `.`, like the other case keys. **Sentence case** lowercases everything, then
capitalises the first letter, the start of each paragraph and the word after `.` `!` `?`. A lone "i"
becomes "I", and abbreviations like e.g., i.e., vs., cf. and et al. don't count as a sentence end.
Proper nouns and acronyms (HIV, TB) need fixing afterwards (`~` on the letter, or `gUiw`).
**Title Case** follows APA style: short articles, conjunctions and prepositions (*a, the, and, of, in,
on, to, for, by, ...*) stay lowercase unless they're first or last on the line or come after `:`.
Hyphenated words get both parts capitalised (Cost-Effectiveness), and words that already have a capital
inside them (HIV, iPhone) are left alone. Text in ALL CAPS is lowercased first, so acronyms in it come
out as Tb or Hiv and need fixing by hand. Code: `lua/plugins/case.lua`.

## Searching & replacing

| Key / command | Action |
|---|---|
| `/text` / `?text` | Search forward / backward (`Enter` to go) |
| `n` / `N` | Next / previous match |
| `*` / `#` | Search forward / backward for word under cursor |
| `:noh` | Clear search highlighting |
| `:s/old/new/g` | Replace on current line |
| `:%s/old/new/g` | Replace in whole file (add `c` to confirm each: `/gc`) |
| `:'<,'>s/old/new/g` | Replace in visual selection (press `:` while selecting) |
| `<Leader>fw` | Grep across the project (Telescope/picker) |
| `<Leader>fc` | Grep project for word under cursor |

Search is case-insensitive unless you type a capital (`ignorecase` + `smartcase`). `\c` anywhere forces case-insensitive.

## Buffers (open files)

| Key | Action |
|---|---|
| `]b` / `[b` | Next / previous buffer in the tabline; a count moves that many tabs from the current one (`3]b`) |
| `<M-1>` .. `<M-9>` (Option+digit) | Jump to the 1st .. 9th tab, counting from the left (follows `<Leader>bs` sorts) |
| `<Leader>bb` | Pick a buffer by letter: each tab shows a letter, press it to jump |
| `<Leader>fb` | Fuzzy-find open buffers |
| `<Leader>bp` / `<C-^>` | Jump back to the previously used buffer |
| `>b` / `<b` | Move current buffer tab right / left |
| `<Leader>b<Bar>` / `<Leader>b\` | Open a tabline buffer in vertical / horizontal split |
| `<Leader>c` / `<Leader>C` | Close / force-close current buffer |
| `<Leader>bd` | Close a buffer picked from the tabline |
| `<Leader>bc` / `<Leader>bC` | Close all buffers except current / all buffers |
| `<Leader>bl` / `<Leader>br` | Close all buffers to the left / right |
| `<Leader>bse` / `bsr` / `bsp` / `bsi` / `bsm` | Sort tabs by extension / relative path / full path / number / modified |
| `:ls` / `:b name` | List buffers / switch to buffer by (partial) name |

## Windows (splits)

| Key | Action |
|---|---|
| `<Bar>` (i.e. `Shift-\`) / `\` | Vertical / horizontal split (AstroNvim) |
| `:vsp file` / `:sp file` | Open file in vertical / horizontal split |
| `<C-h/j/k/l>` | Move to split left/down/up/right |
| `<M-h/j/k/l>` (Option+hjkl) | Resize split: moves the divider left/down/up/right; also in terminal mode. (`<C-arrows>` also resize but macOS takes them for Spaces) |
| `<C-w>=` | Make all splits equal size |
| `<C-w>o` | Close all other splits |
| `<C-w>x` | Swap with next split |
| `<Leader>q` / `<C-w>q` | Close (quit) current window |

`<Leader>W` is the window counterpart of the `<Leader>b` buffer menu. It closes windows only: buffers stay
in the tabline, and terminals/REPLs keep running in the background.

| Key | Action |
|---|---|
| `<Leader>Wc` | Close all windows except the current one (same as `<C-w>o`) |
| `<Leader>Wh` / `Wj` / `Wk` / `Wl` | Close the neighbouring window left / below / above / right |
| `<Leader>Wd` | Pick a window to close: each shows a big letter, press it (`<Esc>` cancels) |
| `<Leader>Ws` | Close sidebars, terminals, help and quickfix; keep file windows (and diffs) |
| `<Leader>Wz` | Toggle zoom: current window full size, then back to the same layout |

**Zoom** opens the current buffer alone in a temporary tab page, leaving the original layout untouched
behind it. Press `<Leader>Wz` again to close that tab and return to the window you started from, with every
split and size as it was. It is the same buffer, so edits carry over, and so does the cursor position. If you
switched to another file while zoomed, the original window still shows its old file, but the new one is in the
tabline. Use zoom to focus for a moment; use `<Leader>Wc` to discard the other splits.

## Tab pages (workspaces)

The numbers at the right of the tabline are **tab pages**: whole-screen layouts, each with its own splits,
like virtual desktops. They show only when there are two or more. The file names on the left are buffers,
listed separately for each tab page. Neogit opens in its own tab page, so your file layout waits behind it.

| Key | Action |
|---|---|
| `<Leader><Tab>` | Open the current file in a new tab page (`:tab split`), leaving the old layout alone |
| `]t` / `[t` (or `gt` / `gT`) | Next / previous tab page |
| `1gt`, `2gt`, ... | Jump to the tab page with that number |
| `g<Tab>` | Toggle to the last-used tab page (e.g. between Neogit and code) |
| `<C-w>T` | Move the current split out into its own tab page |
| `<C-w>gf` | Open the file path under the cursor in a new tab page |
| `:tabedit file` / `:tabnew` | New tab page with a file / an empty buffer |
| `<Leader><S-Tab>` | Close the current tab page (`:tabclose`); its files stay open as buffers |

`]b` / `[b` and `<M-1>` .. `<M-9>` switch files *within* the current tab page, not between tab pages.

## Line wrapping

Wrap is **on** by default (`lua/plugins/options.lua`), breaking at word boundaries. Toggle with `<Leader>uw`
(or `:set wrap!`). `gj`/`gk` always move by screen line, `g0`/`g$` to start/end of screen line.

# LSP (Python, R, Lua, C/C++, Fortran, Rust, ...)

Active for any file with a language server attached (Python: `basedpyright` + `ruff`; R: `r_language_server`;
C/C++: `clangd`; Fortran: `fortls`; Rust: `rust-analyzer`; CMake: `neocmakelsp`).

| Key | Action |
|---|---|
| `K` | Hover documentation |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gy` | Go to type definition |
| `gK` | Signature help |
| `<Leader>lr` | Rename symbol |
| `<Leader>la` | Code action |
| `<Leader>lf` | Format buffer (also runs on save) |
| `<Leader>ld` | Hover diagnostics (current line) |
| `<Leader>lD` | Search diagnostics (Telescope) |
| `<Leader>lR` | Search references |
| `<Leader>lG` | Search workspace symbols |
| `<Leader>lS` | Toggle symbols outline sidebar |
| `<Leader>uf` | Toggle format-on-save (buffer) |

# Copilot (AI completion)

`copilot.lua` via the AstroCommunity `copilot-lua-cmp` pack (`lua/community.lua`). Suggestions appear
as grey ghost text after the cursor as you type in insert mode; the keys below act on it while it is visible,
otherwise they fall back to their normal blink.cmp behaviour.

**First-time setup:** run `:Copilot auth`, open the URL it gives, paste the code and sign in with a GitHub
account that has Copilot access. Check with `:Copilot status`. No Node.js needed (uses a bundled binary).

| Key (insert mode) | Action |
|---|---|
| `<Tab>` | Accept the whole suggestion (if none: next completion item / snippet jump) |
| `<C-l>` / `<C-Right>` | Accept the next word only |
| `<C-j>` / `<C-Down>` | Accept the next line only |
| `<C-x>` / `<C-z>` | Cycle to next / previous suggestion |
| `<C-e>` | Dismiss the suggestion |

| Command | Action |
|---|---|
| `:Copilot auth` / `:Copilot auth signout` | Sign in / sign out |
| `:Copilot status` | Show sign-in / attachment status |
| `:Copilot disable` / `:Copilot enable` | Turn Copilot off / on globally (this session) |
| `:Copilot suggestion toggle_auto_trigger` | Stop / start automatic suggestions in this buffer |
| `:Copilot panel` | Open a split listing several alternative completions (`<CR>` accepts one) |

# Claude Code (in nvim)

`coder/claudecode.nvim` via AstroCommunity (`lua/community.lua`, `lua/plugins/claudecode.lua`) runs the normal `claude` CLI in a split and
tells it which file and selection you are on, so "explain this" works. Needs the `claude` command installed.

| Key | Action |
|---|---|
| `<Leader>Ac` | Open / hide Claude (hiding keeps the session running) |
| `<Leader>Af` | Focus Claude |
| `<Leader>Ar` / `<Leader>AC` | Resume a past session (pick from list) / continue the last one |
| `<Leader>Am` | Choose model, then open Claude |
| `<Leader>Ab` | Add the current file to the prompt |
| `<Leader>As` (visual) | Send the selection |
| `<Leader>Aa` or `:w` (in a diff) | Accept Claude's proposed edit (you can change it first) |
| `<Leader>Ad` or `:q` (in a diff) | Reject it |
| `<C-h>` (in Claude) | Back to the window on the left; `<C-l>` returns |

`<Esc>` goes to Claude itself; `<C-\><C-n>` leaves terminal mode, e.g. to scroll (then `i` to type again).
Diffs only appear when Claude asks before editing: in auto / accept-edits mode it writes files directly
(`<S-Tab>` in Claude cycles modes). Quitting nvim ends the Claude session; `<Leader>AC` picks it up again.

**Claude in a separate terminal:** run `:ClaudeCodeStart` in nvim, then type `/ide` in a Claude session started
from the same folder. Selection and diffs are then shared with that session.

# Python

Stack: `basedpyright` (types, completion), `ruff` (lint + format + import sort, on save), `debugpy` +
`nvim-dap-python` (debugging), `venv-selector.nvim`, **iron.nvim** (REPL), `neotest` + `neotest-python` (pytest).

**Setup per project:** create a venv with `ipython` and `pytest` in it (`python3 -m venv .venv && .venv/bin/pip install ipython pytest`),
then `<Leader>lv` to select it — the LSP, debugger, test runner and REPL all pick it up. Without IPython on `PATH` the REPL
falls back to the system `ipython3` (Debian/Ubuntu `python3-ipython`), then to plain `python3` (works, but no `%whos`, magics or nice tracebacks); `pipx install ipython` gives a global one.

| Key | Action |
|---|---|
| `<Leader>lv` | Select virtualenv (`.venv`, conda, poetry, …) |
| `<Leader>lf` | Format with ruff (also on save) |
| `<Leader>la` | Code action (ruff fixes, organise imports, add type-ignore …) |

## Sending code to a console — same keys in R, Python, Julia, MATLAB, Stata, gnuplot, Lua, Ruby, JavaScript, Mathematica, Lisp

R uses R.nvim; the others use iron.nvim with the keys mapped to match (`lua/plugins/repl.lua`).

**Examples to try the keys on:** `examples/example.*` in this repo, one per language (R, Rmd, Quarto, Python, Julia,
MATLAB, Stata, gnuplot, Lua, Ruby, JavaScript, Mathematica, Common Lisp, Emacs Lisp), each doing the same small tasks in cells.

The console opens in a vertical split on the right. A **chunk/cell** is an Rmd/Quarto/Rnw chunk in R,
and a block between `# %%` lines in Python/Julia (the Spyder / VS Code / Jupytext convention; Julia also accepts `##`).

| Key | Action | R | Py / Jl |
|--------------------|----------------------------------------------------------------|:------:|:------:|
| `,rf` | Start console (cursor stays in script) | yes | yes |
| `,rF` | Start console in a horizontal split | | yes |
| `,rq` | Quit console | yes | yes |
| `,rr` | Clear console | yes | yes |
| `,l` | Send current line (stay) | yes | yes |
| `,d` | Send current line, move down | yes | yes |
| `,ss` / `,sd` (visual) | Send selection / and move down | yes | yes |
| `,pp` / `,pd` | Send paragraph / and jump to next | yes | yes |
| `Ctrl+Enter` | **One statement.** No console yet: start one (cursor and mode stay in the script). Else send the statement under the cursor and move to the next: on a `def`/`for`/`if` line the whole block, on a line inside a body just that line, on any line of a multi-line call the whole call (visual: the selection). Console running but its window closed: reopen it, then send. Works in insert mode | yes | yes |
| `Ctrl+Shift+Enter` | Same as Ctrl+Enter, but a newly started or reopened console goes in a **horizontal split** below the script (for narrow windows). Py / Jl: also `,rF` | yes | yes |
| `Alt+Enter` | **One paragraph.** Like Ctrl+Enter, but sends everything up to the next blank line (several statements at once) | yes | yes |
| `,fc` / `,fd` | Send enclosing function (Py: top-level `def`/`class`) / and move past it | yes | yes |
| `,aa` | Send whole file | yes | yes |
| `,cc` / `,cd` | Send current chunk/cell / and move to next | yes | yes |
| `,m{motion}` | Send text covered by a motion, e.g. `,mip`, `,m3j` | yes | yes |
| `,rh` | Help on word under cursor (`help(x)` / `@doc x`) | yes | yes |
| `,rp` | Print word under cursor | yes | yes |
| `,rn` | Names: `names(x)` / `dir(x)` / `propertynames(x)` | yes | yes |
| `,rt` | Structure/type: `str(x)` / `type(x)` / `typeof(x)` | yes | yes |
| `,rs` | Summary: `summary(x)` / `x.describe()` (pandas) / `summary(x)` | yes | yes |
| `,rl` | List workspace objects: `ls()` / `%whos` (IPython; plain Python prints the names) / `varinfo()` | yes | yes |
| `,ri` | Interrupt (Ctrl-C) the running command | | yes |
| `,rR` | Restart console | | yes |
| `,rw` | Jump into the console window (`<C-\><C-n>` then `<C-w>p` to come back) | | yes |
| `<M-r>` (Option+r) | Toggle between script and console; reopens a hidden console. Works from insert and terminal mode; in other files it finds any terminal or opens one | yes | yes |

*Which send key? `Ctrl+Enter` = the statement/expression under the cursor (a block if the cursor is on its first line); `Alt+Enter` = the blank-line-delimited paragraph; `,fc` = the whole enclosing function from anywhere inside it; `,d` = exactly one line, never more.*

*Ctrl+Enter and Ctrl+Shift+Enter need Ghostty's defaults on those keys (`toggle_fullscreen`, `toggle_split_zoom`) removed: `keybind = ctrl+enter=unbind` and `keybind = ctrl+shift+enter=unbind` in `~/.config/ghostty/config.ghostty` (outside this repo; reload with `Ctrl+Shift+,`).*

**MATLAB, Stata, gnuplot, Lua, Ruby, JavaScript, Mathematica, Common Lisp, Emacs Lisp** use the same keys as the Py / Jl column, with these differences:

- **MATLAB** (`.m`): runs `matlab -nodesktop -nosplash`, or Octave if `matlab` is not on `PATH`. Cells are `%%` blocks.
  `,rh` `help x`, `,rp` `disp(x)`, `,rn` `fieldnames(x)`, `,rt` `class(x)`, `,rs` `summary(x)`, `,rl` `whos`.
- **Stata** (`.do`, `.ado`): runs console Stata (`stata-mp`, else `stata-se`, else `stata`). Sent code goes through a
  temporary do-file run with `include`, so `///`, `#delimit ;` and loops work and locals survive between sends.
  Cells are blocks between `* %%` or `// %%` lines. `,rh` `help x`, `,rp` `list x in 1/20`, `,rn` `describe x`,
  `,rt` `codebook x, compact`, `,rs` `summarize x`, `,rl` `describe`. `,fc` does nothing (no parser).
- **gnuplot** (`.gp`, `.gpi`, `.gnuplot`): runs `gnuplot`, plots open in their own window. Cells are `# %%` blocks.
  `,rh` `help x`, `,rp` `print x`, `,rn` `show x`, `,rl` `show variables`. `,fc` does nothing.
- **Lua** (`.lua`): runs `lua5.4`, `lua` or `luajit`, whichever is installed first, else a small REPL on Neovim's own
  LuaJIT (`scripts/lua_repl.lua`, with `vim.inspect`). Expressions print their value. Sent lines that start with
  `local` at column 0 lose the `local`, so `local x = 1` or `local function f` sent on its own is still there for the
  next send (in a Lua console each send is a separate chunk and top-level locals vanish); the file is not changed.
  Cells are `-- %%` blocks. `,rp` prints (tables in full when `vim.inspect` exists), `,rt` `type(x)`,
  `,rn` the table's keys, `,rl` the globals. No `,rh`/`,rs`. The keys also work in this config's own `.lua` files.
- **Ruby** (`.rb`): runs `irb` (no autocomplete popups, no pager). Cells are `# %%` blocks. `,rh` `show_doc x` (needs
  the ri docs), `,rp` `pp x`, `,rn` `ls x` (methods and variables), `,rt` `x.class`, `,rl` `ls`.
- **JavaScript** (`.js`): runs `node`. Several lines are sent through node's `.editor` mode, so a block or a
  multi-line call runs as one piece. Cells are `// %%` blocks. `,rp` `console.dir(x)` (all levels), `,rn`
  `Object.keys(x)`, `,rt` `typeof x`, `,rs` `console.table(x)`, `,rl` `Object.keys(globalThis)` (does not list
  `let`/`const`). No `,rh`. Node has no `print`: use `console.log`.
- **Mathematica** (`.wl`, `.wls`, `.nb`, and `.m` after `:MFiletype mma`): runs the `wolfram` text console. There is no
  treesitter parser, so Ctrl+Enter finds the end of an expression by counting brackets and following lines that end in an
  operator (`:=`, `,`, `->`, ...): a `Module[...]` over several lines goes as one. Cells are `(* %% *)` blocks. `,rh` `?x`,
  `,rp` `Print[x]`, `,rn` `Keys[x]`, `,rt` `Head[x]`, `,rs` `Dimensions[x]`, `,rl` `Names["Global`*"]`. `,fc` does
  nothing. Graphics do not display in the text console: `Export` them to a file.
- **Common Lisp** (`.lisp`, `.cl`, `.asd`): runs SBCL (else `clisp` or `ecl`). Ctrl+Enter sends the whole top-level form the
  cursor is in (anywhere inside a `defun` sends the `defun`), as do `,fc` / `,fd`. Errors are printed and you stay at the
  `*` prompt: SBCL's debugger is switched off. Cells are `;; %%` blocks. `,rh` docstring, `,rp` `(print x)`, `,rt`
  `(type-of x)`, `,rs` `(describe 'x)`, `,rn` `(apropos "x")`, `,rl` symbols you defined.
- **Emacs Lisp** (`.el`, `.emacs`, `.spacemacs`, files with an `emacs-lisp` mode line; their filetype is `lisp` too, so
  the console is picked by file): runs a small REPL in `emacs -Q --batch` (`scripts/elisp_repl.el`), lexical binding,
  values printed like `M-:`, errors printed. No buffers or windows: it is for trying functions and values, not for
  driving a running Emacs. Same sending keys and cells as Common Lisp. `,rh` documentation, `,rp` value, `,rt`
  `(type-of x)`, `,rs` the function definition, `,rn` `(apropos-internal "x")`.

R-only extras (object browser `,ro`, `,rv` View, `,rg` plot, …) are listed under **R** below.
While a debug session is running, iron sends to the DAP REPL instead of the console.

## Testing (neotest, pytest)

| Key | Action |
|---|---|
| `<Leader>Tt` | Run nearest test |
| `<Leader>Td` | Debug nearest test (breakpoints work) |
| `<Leader>Tf` / `<Leader>Tp` | Run all tests in file / project |
| `<Leader>T<CR>` | Toggle test summary sidebar |
| `<Leader>To` / `<Leader>TO` | Test output (hover) / output panel |
| `]T` / `[T` | Next / previous test |
| `<Leader>TWt` / `<Leader>TWf` | Toggle watch mode (re-run on save) for test / file |

## Debugging Python

`<Leader>dc` on a `.py` file offers launch configs (current file, with arguments, attach, …) using the
selected venv's interpreter; see **Debugging** below for stepping keys. Variable values are shown inline.

# R

Stack: **R.nvim** (console, object browser, help) + `r_language_server` (completion/diagnostics via LSP keys above).

Local leader is `,`. Keys below apply in `.R`, `.Rmd`, `.Rnw` and Quarto files.

| Key | Action |
|-------------------------|---------------------------------------------------------------------------|
| `,rf` | Start R console |
| `,rq` | Quit R (no save) |
| `,l` | Send current line to R (stay on line) |
| `,d` | Send current line to R, move down |
| `,ss` (visual) | Send selection to R |
| `,pp` | Send paragraph to R (stay put) |
| `,pd` | Send paragraph to R, jump to start of next paragraph (press repeatedly to step through a script) |
| `Ctrl+Enter` | **One expression** (RStudio-style). R not running: start it (cursor and mode stay in the script). Else send the expression under the cursor and move to the next: on `f <- function(...) {` or `for (...) {` the whole thing, on a line inside `{ }` just that line, on any line of a multi-line call/pipe the whole call (visual: the selection). R running but its window closed: reopen it, then send. Works in insert mode |
| `Ctrl+Shift+Enter` | Same as Ctrl+Enter, but a newly started or reopened R console goes in a **horizontal split** below the script (for narrow windows; Ctrl+Enter already does this when the window is under 162 columns) |
| `Alt+Enter` | **One paragraph.** Like Ctrl+Enter, but sends everything up to the next blank line (several expressions at once) |
| `,fc` | Send the function the cursor is inside (stay put) |
| `,fd` | Send the function the cursor is inside, jump to first line after it |
| `,fa` | Send all top-level functions in the file |
| `,aa` | Send whole file to R |
| `,bb` | Send marked block to R |
| `,cc` | Send current chunk to R (Rmd/Rnw/Quarto) |
| `_` (insert) | Insert ` <- ` (ESS-style); press `_` twice for a literal `_`. Plain `_` inside strings, comments and Rmd/Quarto prose. `Alt--` also inserts ` <- ` |
| `,ro` | Toggle Object Browser |
| `,rh` | Help for object/function under cursor |
| `,rp` / `,rn` / `,rt` | print() / names() / str() of object under cursor |
| `,rv` | View data.frame/matrix under cursor |
| `,rs` / `,rg` | summary() / plot() of object under cursor |
| `,rl` | List workspace objects (`ls()`) |
| `,rr` | Clear R console |
| `,rm` | Clear all R objects (`rm(list=ls())`) |
| `,ip` | Install missing R packages detected by the language server |

Run `:RMapsDesc` inside an R buffer for the full list.

*Which send key? `Ctrl+Enter` = the statement/expression under the cursor (a block if the cursor is on its first line); `Alt+Enter` = the blank-line-delimited paragraph; `,fc` = the whole enclosing function from anywhere inside it; `,l` / `,d` = the same as Ctrl+Enter in R (R.nvim also sends the whole expression), without starting R.*

*Ctrl+Enter and Ctrl+Shift+Enter need Ghostty's defaults on those keys (`toggle_fullscreen`, `toggle_split_zoom`) removed: `keybind = ctrl+enter=unbind` and `keybind = ctrl+shift+enter=unbind` in `~/.config/ghostty/config.ghostty` (outside this repo; reload with `Ctrl+Shift+,`).*

## Linting (lintr)

Requires the R packages `lintr` and `languageserver` (plus `styler` for formatting).

**Lint on save / as you type is already on — nothing to enable.** `r_language_server` runs lintr
on the open buffer when it is opened, as you edit (short delay) and on save. Lints show as
diagnostics: virtual text at line end, signs in the gutter.

| Key / command | Action |
|---|---|
| `]d` / `[d` | Next / previous diagnostic (lint) |
| `<Leader>ld` | Show full lint message for current line |
| `<Leader>lD` | Search all diagnostics (Telescope) |
| `<Leader>lf` | Format with `styler` (also on save) — fixes most style lints |
| `,Lf` / `:RLintFile` | Lint current file into the quickfix list (saves first) |
| `,Lp` / `:RLintProject` | Lint every R file in the project into quickfix (root = dir with `.lintr`, `DESCRIPTION` or `.git`) |
| `]q` / `[q` | Next / previous quickfix item; `:cclose` closes the list |
| `<Leader>ud` | Toggle diagnostics display (e.g. to hide noisy lints) |

`,Lf` / `,Lp` are defined in `lua/plugins/r.lua` and run `Rscript` asynchronously.

### Fixing lints

1. **Automatic (Emacs/ESS-style):** when you leave insert mode (`Esc`) after editing, the paragraph
   around the cursor is restyled with `styler`. This fixes spacing, indentation, quotes, `<-` vs `=`,
   etc. — most lints. Code that doesn't parse yet (e.g. an unclosed bracket) is left alone.
   Toggle with `,Lt`. The whole file is also restyled on save.
2. **Manually:** `,Ls` restyles the current paragraph (or the visual selection); `<Leader>lf` the whole file.
   `=ap` / `gg=G` re-indent only (no other changes).
3. **Lints styler can't fix** (object names, line length, unused variables, `T`/`F`, …) must be fixed by hand.
   Jump with `]d` / `[d`, read the full message with `<Leader>ld`. The message names the linter
   (e.g. `object_name_linter`) — you need that name to silence it.

| Key | Action |
|---|---|
| `Esc` (leave insert) | Auto-restyle current paragraph with styler (when on) |
| `,Lt` | Toggle the auto-restyle above |
| `,Ls` | Restyle paragraph / visual selection with styler |

### Silencing lints

| Where | How |
|---|---|
| One line, all linters | append `# nolint` |
| One line, specific linters | append `# nolint: object_name_linter, line_length_linter.` (note the final `.`) |
| A block of lines | `# nolint start` … `# nolint end` (also accepts `# nolint start: linter_name.`) |
| Whole project | `.lintr` file in the project root (see below) |
| Everywhere | `~/.lintr` |
| Just hide them on screen | `<Leader>ud` (toggles diagnostics display; doesn't change anything) |

Example `.lintr` — allow longer lines, drop the object-name check, exclude a file:

```
linters: linters_with_defaults(
    line_length_linter(120),
    object_name_linter = NULL
  )
exclusions: list("R/generated.R")
```

Restart the LSP (`:LspRestart`) after editing `.lintr`.

### odin / odin2 models

odin code looks like R, but some R style advice breaks it (odin has no `{ }`, `seq_len()` or `seq_along()`).
Files containing odin code are detected automatically, by path (`inst/odin/*.R`) or by content: `deriv(x) <-`,
`initial(x) <-`, `update(x) <-`, `<- user(...)`, `<- parameter(...)`. In those files:

- `styler` (on save, on `Esc`, `,Ls`, `<Leader>lf`) only fixes spacing, indentation and line breaks. It never
  rewrites code, so it won't add `{ }` or change `=` to `<-`.
- `brace_linter` and `seq_linter` are hidden, including in `,Lf` / `,Lp`. Other lints still show.

A script with a model inside `odin::odin({ ... })` is treated as odin throughout. Code: `lua/r_odin.lua`,
`scripts/r_ls.R`.

## Comments (R)

Neovim's native commenting (not a plugin — `Comment.nvim` is disabled on Neovim 0.11+). R has no
block-comment syntax, so "block" below means a contiguous range of lines, not a `/* */`-style wrapper.
Configured (`lua/plugins/r.lua`) to use Emacs/ESS-style `##` instead of Neovim's `#` default for `.R` files.

| Key | Action |
|---|---|
| `gcc` | Toggle comment on the current line |
| `<Leader>/` | Same as `gcc` (normal mode) |
| `gc{motion}` | Comment lines covered by a motion, e.g. `gcap` (paragraph), `gc3j` (3 lines down) |
| `gc` (visual) | Comment the selected lines |
| `<Leader>/` (visual) | Same as `gc` in visual mode |
| `gco` / `gcO` | Insert a new commented line below / above |
| `<C-;>` / `gcA` | Emacs-style end-of-line comment (single `#`, ESS convention); jumps into an existing one; works in insert mode too |

## Roxygen (package documentation)

Like ESS's `C-c C-o C-o`. Code: `lua/r_roxygen.lua`, snippets: `luasnippets/r.lua`.

| Key | Action |
|------------------|--------------------------------------------------------------|
| `,xr` / `:RRoxygen` | Cursor anywhere in a function (or on its block). **No block yet:** insert `Title`, one `@param` per argument, `@return`, `@export`; `Title` is selected, so type to replace it. **Block exists:** add `@param` for each undocumented argument, in argument order; nothing else is changed, and `@param`s for arguments that no longer exist are only reported. Also works in Rmd/Quarto R chunks |
| `Enter` / `o` / `O` on a `#'` line | New line starts with `#' ` (only roxygen lines; `##` comments don't continue) |
| `#' par` or `#' @par` + completion | Tag snippets (only right after `#' `): `param`, `returns`, `return`, `export`, `noRd`, `keywords`, `examples`, `examplesIf`, `inheritParams`, `inheritDotParams`, `importFrom`, `import`, `family`, `seealso`, `rdname`, `describeIn`, `title`, `description`, `details`, `section`, `references`, `aliases`, `name`, `format`, `source`, `md`. `Tab` jumps between fields |
| `link` / `item` on a `#'` line | `[fun()]` link / `\item{name}{description}` |
| `rox` (start of a line) | Whole documented function: block + `name <- function(x) {}`, the `@param` name kept in step with the argument |
| `roxdata` / `roxpkg` | Documented dataset (`@format` + `\describe{}` + `@source`) / package doc page (`"_PACKAGE"`, for `R/<pkg>-package.R`) |

Roxygen comments are highlighted, and inside them the language server completes `@tags`, Rd keywords and R code in `@examples` (R.nvim's `roxygen_hl`). R.nvim's own `:ROxygenize` also still exists, but it only inserts a block and does nothing if one is already there.

# Compiled languages (C/C++, Fortran, Rust)

AstroCommunity packs `cpp`, `cmake` and `rust` (`lua/community.lua`), plus local Fortran and gdb setup in
`lua/plugins/compiled.lua`. The generic LSP keys above (`K`, `gd`, `<Leader>lr`, `<Leader>la`, ...) and
the debugger keys below work in all of them.

**Formatting.** C, C++ and Fortran are *not* formatted on save, so editing an existing codebase does not
reformat whole files; use `<Leader>lf` when you want it. C/C++ format with clang-format (via clangd; drop a
`.clang-format` file in the project root to set the style), Fortran with `fprettify` (2-space indent).
Rust *is* formatted on save with `rustfmt`.

| Language | What you get |
|---|---|
| C / C++ | `clangd` (diagnostics, completion, go-to, clang-tidy if a `.clang-tidy` exists). Needs a `compile_commands.json` in the project root for real projects: CMake writes one with `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`, Make projects can use `bear -- make` |
| Fortran | `fortls` (completion, hover, go-to across modules). Attaches in single files too; a `.fortls` JSON file in the project root sets source dirs / include paths |
| Rust | `rustaceanvim` with `rust-analyzer` (from rustup: `rustup component add rust-analyzer`); runs `clippy` on save |
| `Cargo.toml` | `crates.nvim`: latest versions shown inline, completion and hover on crate names |
| `CMakeLists.txt` | `neocmakelsp` completion and hover |

| Key / command | Action |
|---|---|
| `<Leader>lw` | C/C++: switch between source and header (`ClangdSwitchSourceHeader`) |
| `:CMakeGenerate` / `:CMakeBuild` | Configure / build a CMake project (`cmake-tools.nvim`) |
| `:CMakeRun` / `:CMakeDebug` | Run / debug the selected target |
| `:CMakeSelectBuildType` / `:CMakeSelectLaunchTarget` | Pick Debug/Release, pick which executable to run |
| `:RustLsp runnables` / `:RustLsp debuggables` | Pick and run / debug a binary or test |
| `:RustLsp expandMacro` / `:RustLsp explainError` | Expand macro under cursor / explain the error on this line |
| `:RustLsp openCargo` / `:RustLsp hover actions` | Jump to `Cargo.toml` / hover with actions |
| `:make` then `:copen` | Run `make` (or whatever `makeprg` is) and list errors in the quickfix window; `]q` / `[q` step through them |
| `<Leader>T` ... | Rust tests run in neotest as for Python |

**Debugging compiled code.** Build with debug info first (`-g -O0`, e.g. `gfortran -g -O0 -fcheck=all`,
`cmake -DCMAKE_BUILD_TYPE=Debug`, or a plain `cargo build`). Then `<Leader>dc` (F5) and choose a launch
config: **LLDB** (`codelldb`; C, C++, Rust) or **GDB** (system `gdb`; C, C++, Fortran, the better choice for
Fortran arrays and modules). Both ask for the path to the executable; the "(args)" variants also ask for
command-line arguments.

# Debugging (nvim-dap)

Works for Python (`debugpy`, wired automatically), C/C++/Rust (`codelldb`), C/C++/Fortran (`gdb`) and any
other configured adapter.

| Key | Action |
|---|---|
| `<Leader>db` | Toggle breakpoint (F9) |
| `<Leader>dc` | Start / continue (F5) |
| `<Leader>di` | Step into (F11) |
| `<Leader>do` | Step over (F10) |
| `<Leader>dO` | Step out (Shift-F11) |
| `<Leader>dr` | Restart (Ctrl-F5) |
| `<Leader>dq` | Close debug session |
| `<Leader>du` | Toggle debugger UI |
| `<Leader>dh` | Hover value under cursor |
| `<Leader>ds` | Run to cursor |
| `<Leader>dR` | Toggle REPL |

# Git — Neogit (Magit-like) & Diffview

| Key | Action |
|---|---|
| `<Leader>gnt` | Open Neogit (tab page) |
| `<Leader>gnh` | Open Neogit (horizontal split) |
| `<Leader>gnv` | Open Neogit (vertical split) |
| `<Leader>gnf` | Open Neogit (floating window) |
| `<Leader>gnc` | Open Neogit commit page |
| `<Leader>gv` | Open Diffview (all changed files) |
| `<Leader>gV` | Close Diffview |
| `<Leader>gg` | LazyGit (terminal UI, alternative to Neogit) for the repository of the current file; outside any repository it says so (`lua/plugins/lazygit.lua`) |
| `<Leader>gb` | Git branches (picker) |
| `<Leader>gc` | Git commits (repository) |
| `<Leader>gC` | Git commits (current file) |
| `<Leader>gt` | Git status (picker) |
| `<Leader>go` | Git browse (open remote in browser) |

Inside a Neogit buffer itself: `s`/`u` stage/unstage under cursor, `c` open commit popup, `p` push popup, `P` pull popup, `?` show all keys.

Inside LazyGit: panels are numbered `1`-`5` (status, files, branches, commits, stash), move between them with `h`/`l` or the
number and within one with `j`/`k`. In **Files**: `Space` stage/unstage file, `a` stage all, `Enter` stage single lines/hunks,
`c` commit (type the message, `Enter`), `d` discard changes. `P` push, `p` pull, `z` undo, `?` all keys for the panel,
`q` quit. The first start shows a welcome box: `Enter` or `Esc` closes it.

## Gitsigns (inline hunks, any git-tracked buffer)

| Key | Action |
|---|---|
| `]g` / `[g` | Next / previous hunk |
| `<Leader>gp` | Preview hunk inline |
| `<Leader>gs` | Stage hunk (visual: stage selection) |
| `<Leader>gr` | Reset hunk (visual: reset selection) |
| `<Leader>gS` / `<Leader>gR` | Stage / reset whole buffer |
| `<Leader>gd` | Diff current buffer against index |
| `<Leader>gl` / `<Leader>gL` | Blame current line (short / full) |

# Markdown

| Key | Action |
|---|---|
| — | Tables auto-align as you type/edit (`vim-table-mode`, always on for `.md`) |
| `<Leader>tr` / `:TableModeRealign` | Re-align the table under the cursor now |
| `<Leader>tt` / `:Tableize` | Turn CSV lines (or visual selection) into a table |
| `<Leader>T` / `:Tableize/;` | Tableize with a different delimiter (prompted / given) |
| `[<Bar>` / `]<Bar>` | Move to cell left / right |
| `{<Bar>` / `}<Bar>` | Move to cell up / down |
| `i<Bar>` / `a<Bar>` | Cell text object, e.g. `ci<Bar>` change cell, `da<Bar>` delete cell |
| `<Leader>tdd` / `<Leader>tdc` | Delete row / column |
| `<Leader>tic` / `<Leader>tiC` | Insert column after / before |
| `<Leader>ts` | Sort table rows by current column |
| `<Leader>tfa` / `<Leader>tfe` | Add formula (e.g. `Sum(1:3)`) / evaluate formulas |
| `<Leader>t?` | Show the current cell's formula reference |

In Markdown buffers these `<Leader>t...` keys override AstroNvim's terminal keys of the same name
(e.g. `<Leader>tt`); use `:` commands or open terminals from another buffer if needed.

## Export (Pandoc)

Like Org's export, but via `pandoc`. Each key saves the buffer, runs pandoc in the background from
the file's directory and writes the output next to the source (`notes.md` → `notes.pdf`). YAML front
matter (title, author, `geometry`, ...) is honoured. Config in `lua/plugins/markdown-export.lua`.

| Key | Action |
|---|---|
| `,el` | Export to LaTeX (`.tex`, standalone) |
| `,eh` | Export to HTML (standalone, math via MathJax) |
| `,ep` | Export to PDF (via `xelatex`, so Unicode works) |
| `,ed` | Export to Word (`.docx`) |
| `,eo` | Open the last exported file in the default app |

## Links

Same key as Org's open-at-point (also in Quarto / R Markdown). Config in `lua/md_links.lua`.

| Key | Action |
|---|---|
| `<Leader>oo` | Open the link under the cursor: `[text](target)`, images, `[text][ref]`, `[[wiki page]]`, `<url>` or a bare `https://` / `www.` URL |

- URLs open in the browser (mail links in the mail client).
- `#heading` jumps to that heading in the file (GitHub-style slug or the plain heading text); `''` jumps back.
- File paths are relative to the current file. Text files open in nvim (created if missing); `file.md#heading` also jumps to the heading. PDFs, images, Office files and HTML open in the default app.
- A target containing spaces needs angle brackets: `[x](<my file.md>)`.

# LaTeX (VimTeX)

Stack: **VimTeX** (compile with `latexmk`, view, motions, completion), LuaSnip snippets (`luasnippets/tex.lua`),
`nabla.nvim` math preview. Config in `lua/plugins/latex.lua`. Keys below apply in `.tex` files.

## Compile, view, navigate

| Key | Action |
|---|---|
| `,ll` | Start / stop continuous compilation (recompiles on every save) |
| `,lv` | View PDF and jump to the cursor position (forward search) |
| `,lk` / `,lK` | Stop compiling / stop all |
| `,le` | Show errors (quickfix list; warnings alone don't open it) |
| `,lo` | Show compiler output |
| `,lt` / `,lT` | Open / toggle table of contents (also serves as the outline) |
| `,lc` / `,lC` | Clean auxiliary files / also delete the PDF |
| `,ls` | Toggle which file is the main document (multi-file projects) |
| `,la` | Context menu for the thing under the cursor (e.g. a `\cite` or `\ref`) |
| `,li` / `,lg` | VimTeX info / compiler status |
| `,p` | Preview the equation under the cursor (ASCII-art popup) |
| `,P` | Toggle previews of every equation in the buffer |

**PDF viewer:** Skim on macOS, Zathura on Linux if installed, otherwise Okular. Forward search (`,lv`) works
as is. For inverse search (click in the PDF → jump to the source line), set up the viewer once:

- **Okular:** Settings → Editor → Custom Text Editor: `nvim --headless -c "VimtexInverseSearch %l '%f'"`,
  then `Shift`-click in the PDF.
- **Skim:** Preferences → Sync → Preset *Custom*, Command `nvim`,
  Arguments `--headless -c "VimtexInverseSearch %line '%file'"`, then `Cmd-Shift`-click in the PDF.
- **Zathura:** works automatically; `Ctrl`-click in the PDF.

## Motions & text objects

| Key | Action |
|---|---|
| `]]` / `[[` | Next / previous section |
| `]m` / `[m` | Next / previous `\begin` (`]M` / `[M` for `\end`) |
| `]n` / `[n` | Next / previous math zone |
| `]/` / `[/` | Next / previous comment |
| `%` | Jump between matching `\begin`/`\end`, `\left`/`\right`, braces |
| `ie` / `ae` | Inside / around environment (e.g. `cie` changes an environment's contents) |
| `i$` / `a$` | Inside / around math zone |
| `ic` / `ac` | Inside / around command (`\cmd{...}`) |
| `id` / `ad` | Inside / around delimiter (`()`, `\left[ \right]`, ...) |
| `im` / `am` | Inside / around `\item` |
| `iP` / `aP` | Inside / around section, paragraph, ... |

## Change, delete, toggle surroundings

| Key | Action |
|---|---|
| `cse` / `dse` | Change / delete surrounding environment (keeps the contents) |
| `csc` / `dsc` | Change / delete surrounding command, e.g. `\textbf{x}` → `x` |
| `cs$` / `ds$` | Change / delete surrounding math zone |
| `csd` / `dsd` | Change / delete surrounding delimiter |
| `tse` / `tsc` | Toggle star on environment (`equation` ↔ `equation*`) / command |
| `ts$` | Cycle inline → display → numbered equation |
| `tsd` / `tsD` | Cycle `()` → `\left(\right)` → ... (forward / backward) |
| `tsf` | Toggle `a/b` ↔ `\frac{a}{b}` |
| `tsb` | Toggle a `\\` line break at the end of the line |

## Line breaking (AUCTeX auto-fill)

Like AUCTeX's `auto-fill-mode` in Spacemacs: typing past **column 80** breaks the line at the last space,
with comments continued with `%`. Existing long lines are only reflowed on request.

| Key | Action |
|---|---|
| `M-q` | Refill the current paragraph (normal and insert mode; like AUCTeX `M-q`) |
| `M-q` (visual) | Refill the selection |
| `gqip` / `gwip` | Refill paragraph (moving / keeping the cursor) |
| `:setlocal tw=0` | Turn auto-fill off in this buffer (`tw=80` turns it back on) |

Refilling uses VimTeX's formatter, which keeps `\item`, `\begin`/`\end`, `\\` and comments on their own lines.
On macOS the terminal must send Option as Meta for `M-q` (Ghostty: `macos-option-as-alt = left`, see Essentials;
iTerm2: Profiles → Keys → Left Option = Esc+; Terminal.app: Profiles → Keyboard → "Use Option as Meta key").

## Completion & snippets

Completion lists citation keys (from your `.bib`), `\ref` labels, commands, environments and file names.

**Regular snippets** (type the trigger, choose it from the completion menu): `beg` (any environment),
`eq`, `eq*`, `ali`, `ali*`, `item`, `enum`, `fig`, `tab`, `sec`, `ssec`, `bf`, `it`, `em`, `tt`, `href`.
`beg` … `tab` only appear at the start of a line. Inside a snippet, `<Tab>` / `<S-Tab>` jump to the
next / previous field.

**Wrapping a selection:** select text, press `<C-s>` (the selection disappears), then type a snippet
trigger such as `bf`, `em`, `mk` or `lr(`; the text is inserted inside it.

**Autosnippets** expand as soon as you type the trigger. All except `mk`/`dm` only fire **inside math**,
and never right after a `\` (so typing `\sqrt` or `\hat` by hand still works).

| Trigger | Result | Trigger | Result |
|---|---|---|---|
| `mk` (text) | `$…$` | `dm` (text) | `\[ … \]` |
| `ff` | `\frac{}{}` | `sq` | `\sqrt{}` |
| `td` / `__` | `^{}` / `_{}` | `sr` / `cb` / `invs` | `^2` / `^3` / `^{-1}` |
| `x1` | `x_1` | `x_12` | `x_{12}` |
| `lr(` `lr[` `lr{` `lr|` | `\left( … \right)` etc. | `pmat` / `bmat` | `pmatrix` / `bmatrix` |
| `sum` / `prod` | `\sum_{i=1}^{n}` / `\prod…` | `lim` | `\lim_{n \to \infty}` |
| `dint` | `\int_{}^{} \, dx` | `hat` `bar` `vec` `tld` | `\hat{}` `\overline{}` `\vec{}` `\tilde{}` |
| `bb` `cal` `rm` `txt` | `\mathbb{}` `\mathcal{}` `\mathrm{}` `\text{}` | `RR` `NN` `ZZ` `QQ` `CC` | `\mathbb{R}` … |
| `EE` / `PP` | `\mathbb{E}` / `\mathbb{P}` | `ooo` | `\infty` |
| `...` / `c..` | `\ldots` / `\cdots` | `**` / `xx` | `\cdot` / `\times` |
| `=>` / `=<` / `iff` | `\implies` / `\impliedby` / `\iff` | `!=` `<=` `>=` `~~` | `\neq` `\leq` `\geq` `\approx` |
| `->` / `!>` | `\to` / `\mapsto` | `inn` / `notin` / `sub=` | `\in` / `\notin` / `\subseteq` |
| `cup` / `cap` | `\cup` / `\cap` | `EX` / `AA` | `\exists` / `\forall` |
| `pa` / `nabl` | `\partial` / `\nabla` | `pm` / `sim` | `\pm` / `\sim` |

**Greek** (math only): `;` + letter, e.g. `;a` `\alpha`, `;b` `\beta`, `;g` `\gamma`, `;d` `\delta`, `;e` `\epsilon`,
`;ve` `\varepsilon`, `;q` `\theta`, `;l` `\lambda`, `;m` `\mu`, `;p` `\pi`, `;r` `\rho`, `;s` `\sigma`, `;t` `\tau`,
`;f` `\phi`, `;vf` `\varphi`, `;c` `\chi`, `;y` `\psi`, `;w` `\omega`. A capital gives the capital letter where LaTeX
has one (`;G` `\Gamma`, `;D` `\Delta`, `;Q` `\Theta`, `;L` `\Lambda`, `;S` `\Sigma`, `;F` `\Phi`, `;W` `\Omega`, ...).

To undo an unwanted expansion, press `Esc u`.
Add your own snippets to `luasnippets/tex.lua`.

# Org mode (nvim-orgmode)

Emacs Org mode for `.org` files (`lua/plugins/orgmode.lua`). Agenda files are everything under `~/org/`;
captures go to `~/org/refile.org`. `:Org help` lists every mapping (they mirror Emacs, under `<Leader>o`).

| Key | Action |
|---|---|
| `<Leader>oa` | Open the agenda (anywhere) |
| `<Leader>oc` | Capture a note/TODO (anywhere); `<C-c>` save, `<Leader>ok` abort, `<Leader>or` refile |
| `<Tab>` / `<S-Tab>` | Fold/unfold heading / cycle the whole file |
| `<CR>` (insert, end of a list item) | Auto bullet: start the next item (`-`, `+`, `1.` numbering, `[ ]` checkbox); `<CR>` on an empty item ends the list |
| `<M-CR>` (Option+Enter, insert or normal) | New heading or list item below, from anywhere (Emacs `M-RET`) |
| `<Leader><CR>` | New heading (or list item) below, at the same level |
| `<<` / `>>` | Promote / demote heading (`<s` / `>s` for the whole subtree) |
| `<M-Up>` / `<M-Down>` (Option+arrows, insert or normal) | Move heading (with subtree) or list item (with sub-items) up / down past its sibling; plain line otherwise (Emacs `M-up/down`). Numbered lists are not renumbered |
| `<M-Left>` / `<M-Right>` | Promote / demote heading or list item (Emacs `M-left/right`) |
| `<S-Right>` / `<S-Left>` | On a heading: cycle TODO keyword forward / backward (Emacs `S-right/left`); elsewhere word motion as usual |
| `cit` / `ciT` | Cycle TODO keyword forward / backward |
| `<Leader>o,` | Set priority |
| `<Leader>ot` | Set tags |
| `<C-Space>` | Toggle checkbox |
| `<Leader>ois` / `<Leader>oid` | Add SCHEDULED / DEADLINE date |
| `<Leader>oi.` | Insert timestamp; `<C-a>` / `<C-x>` on a date bumps it |
| `<Leader>oo` | Open link / date at cursor |
| `<Leader>oxi` / `<Leader>oxo` | Clock in / out |
| `<Leader>o'` | Edit source block in its own buffer |
| `<Leader>oe` | Export (needs Emacs or Pandoc) |
| `<Leader>o$` | Archive subtree |

In the agenda: `f` / `b` next / previous week, `.` today, `t` change TODO, `Enter` go to item, `q` quit.

# Other languages

| Filetype | Support |
|---|---|
| `.lisp`, `.el` | Treesitter highlighting via the `commonlisp` parser (Emacs Lisp files open as filetype `lisp`, as do `.spacemacs`, `.emacs` and any file whose first line has `-*- mode: emacs-lisp -*-`; see `lua/plugins/filetypes.lua`) + REPL keys above (SBCL for Common Lisp, Emacs for Emacs Lisp). Other languages: treesitter auto-installs a parser the first time you open a new filetype |
| `.js`, `.ts`, `.tsx`, `.json`, `.html`, `.css`, `.rb` | Treesitter highlighting, indentation and text objects (`af`/`if` function, `ac`/`ic` class, ...), plus the REPL keys above for `.js` and `.rb`; parsers are preinstalled (`lua/plugins/treesitter.lua`) so this works offline. No language server: if you start doing real work in one, `:LspInstall` offers `ts_ls` (JS/TS) or `ruby_lsp` (Ruby), or import `astrocommunity.pack.typescript` / `pack.ruby` in `lua/community.lua` |
| `.stan` | Syntax highlighting via `stan-vim` + `stan_ls` language server (`lua/plugins/stan.lua`, installed by Mason): errors and warnings from the bundled stanc3 compiler as you type, completion, hover (`K`), rename (`<Leader>lr`). Format on save is off for Stan; `<Leader>lf` formats with stanc's auto-formatter. The diagnostics come from the server's own stanc3, not your CmdStan install |
| `.m` | MATLAB: treesitter highlighting + REPL keys above. No LSP: `:LspInstall matlab_ls` would add one, but it needs a local MATLAB install. A `.m` file whose first comment is `(* ... *)` opens as Mathematica instead (and one using `#` comments as Octave). **`:MFiletype mma`** / **`:MFiletype matlab`** switches the current buffer and sets the default for `.m` files for the rest of the session; `:MFiletype auto` goes back to guessing, `:MFiletype` alone shows the setting. Permanently: `M_FILETYPE` in `lua/plugins/mathematica.lua`. One file: a modeline such as `(* vim: set ft=mma: *)` |
| `.wl`, `.wls`, `.nb` | Mathematica (`lua/plugins/mathematica.lua`): Vim's `mma` syntax highlighting + REPL keys above + Wolfram's own language server (the LSPServer paclet shipped with Mathematica 13+, run by `WolframKernel`): problems underlined as you type, `K` docs, completion, `gd`, `<Leader>lf` formats (not on save). The server uses a kernel licence while a Mathematica file is open; it starts in about 3 s. "Suspicious use of session symbol" warnings (one per `Print`, `Plot`, ...) are hidden |
| `.do`, `.ado` | Stata: Vim's built-in `stata` syntax highlighting (there is no treesitter parser) + REPL keys above |
| `.gp`, `.gpi`, `.gnuplot` | gnuplot: treesitter highlighting + REPL keys above. `.gp` is mapped to gnuplot in `lua/plugins/filetypes.lua` (Neovim's default is PARI/GP) |
| `.jl` | `julials` LSP (`lua/plugins/julia.lua`) + REPL keys above + `\alpha<Tab>` inserts the Greek letter (LaTeX-symbol completion). First start indexes for a minute or two. Update the server with `julia --project=~/.julia/environments/nvim-lspconfig -e 'using Pkg; Pkg.update()'` |

# Games

| Command | What |
|---|---|
| `:Tetris` | Tetris in a floating window (`nvim-tetris`, `lua/plugins/games.lua`). `<Left>`/`<Right>` move, `<Up>` rotates, `<Down>` soft-drops, `<Space>` hard-drops. Speeds up every 10 lines. Letter keys are disabled while playing. No score or pause yet. Quit with `:q` |
| `:KillKillKill` | Killer Sheep, a shooter: `h`/`l` move the cannon, `<Space>` fires, `<Esc>` quits. Sound if `paplay` or `cvlc` is installed |
| `:Nvimesweeper` | Minesweeper in a floating window. `<CR>`/`x`/left-click reveals, `!` flags, `?` marks, `<Space>` cycles marks. With no arguments it asks for a difficulty; or give a preset: `:Nvimesweeper easy` / `medium` / `hard` / `insane` / `nightmare`; custom: `:Nvimesweeper width=30 height=16 mines=99`; `tab` opens it in a tab page that survives closing the window |
| `:Playtime` | Menu of card games: FreeCell, Spider, Calculation, Shenzhen Solitaire, Penguin, Curds & Whey, Forty Fortunes, The Emissary, SET, Sweeper. `:Playtime <game>` (Tab completes) skips the menu. Mouse only: drag cards, or click to pick up and click to put down, right-click to drop. Each game has a "How to play" menu item. Minimises when it loses focus |
| `:Badders` | Badminton against the computer. `1`-`4` swing (clear, drop, smash, lift), hold `h`/`l` to aim, `k`/`j` more or less power, `q` quits. Also `:Badders practice`, `look`, `lab`. Needs Python 3.9+. |
| `:Doom` | DOOM (shareware episode 1) via `actually-doom.nvim`. It runs as a separate C program, compiled with `cc` on first launch and rebuilt automatically after plugin updates. Arrows move and turn, `x` fires, `<Space>` uses/opens, `<M-Left>`/`<M-Right>` strafe, Shift runs, `0`-`8` pick weapons, `<Tab>` map, `<Esc>` game menu. `<C-k>` toggles kitty graphics vs cell rendering. `<C-\><C-n>` hands keys back to Neovim. Local only (not over SSH). `:Doom!` starts a second game. If the build fails with `undefined reference to sin`, the link-order override in `games.lua` needs checking |
