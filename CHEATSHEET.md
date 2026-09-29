---
title: "Neovim / AstroNvim Cheat Sheet"
subtitle: "Custom keys for R, Python, Git (Neogit) and Markdown"
author: "pjd"
date: \today
geometry: margin=2.2cm
fontsize: 10pt
mainfont: "DejaVu Sans"
monofont: "DejaVu Sans Mono"
colorlinks: true
---

**Leader** is `Space`. **Local leader** is `,` (used by R.nvim). Notation: `<Leader>ff` means press `Space`, release, then `f`, then `f`.

# Essentials

| Key | Action |
|---|---|
| `<Leader>ff` | Find files |
| `<Leader>fw` | Find word (grep) |
| `<Leader>fo` | Find recently opened files |
| `<Leader>fb` | Find open buffers |
| `<Leader>e` | Toggle file explorer |
| `<Leader>w` | Save file |
| `<Leader>c` | Close buffer |
| `]b` / `[b` | Next / previous buffer |
| `<C-h/j/k/l>` | Move to split left/down/up/right |
| `<Leader>tf` | Floating terminal |
| `<Leader>th` / `<Leader>tv` | Horizontal / vertical terminal |
| `<Leader>pm` | Open Mason installer UI |

# LSP (Python, R, Lua, ...)

Active for any file with a language server attached (Python: `basedpyright` + `ruff`; R: `r_language_server`).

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

# Python

Stack: `basedpyright` (types), `ruff` (lint + format + import sort), `debugpy` (debugging), `venv-selector.nvim`, `neotest-python`.

| Key | Action |
|---|---|
| `<Leader>lv` | Select virtualenv (requires `fd`) |
| `<Leader>tp` | Open a Python REPL terminal |

Formatting and linting run automatically through `ruff` on save — no extra keys needed.

# R

Stack: **R.nvim** (console, object browser, help) + `r_language_server` (completion/diagnostics via LSP keys above).

Local leader is `,`. Keys below apply in `.R`, `.Rmd`, `.Rnw` and Quarto files.

| Key | Action |
|---|---|
| `,rf` | Start R console |
| `,rq` | Quit R (no save) |
| `,l` | Send current line to R (stay on line) |
| `,d` | Send current line to R, move down |
| `,ss` (visual) | Send selection to R |
| `,pp` | Send paragraph to R |
| `,aa` | Send whole file to R |
| `,bb` | Send marked block to R |
| `,cc` | Send current chunk to R (Rmd/Rnw/Quarto) |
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

**Configure lints** with a `.lintr` file in the project root (or `~/.lintr` for a global default),
e.g. to allow longer lines and drop the object-name check:

```
linters: linters_with_defaults(
    line_length_linter(120),
    object_name_linter = NULL
  )
```

Suppress a single line with a trailing `# nolint`, or a block with `# nolint start` … `# nolint end`.
Restart the LSP (`:LspRestart`) after editing `.lintr`.

## Comments (R)

Neovim's native commenting (not a plugin — `Comment.nvim` is disabled on Neovim ≥ 0.11). R has no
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
| `gcA` | Insert a comment at the end of the current line |

# Debugging (nvim-dap)

Works for Python (`debugpy`, wired automatically) and any other configured adapter.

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
| `<Leader>gg` | LazyGit (terminal UI, alternative to Neogit) |
| `<Leader>gb` | Git branches (picker) |
| `<Leader>gc` | Git commits (repository) |
| `<Leader>gC` | Git commits (current file) |
| `<Leader>gt` | Git status (picker) |
| `<Leader>go` | Git browse (open remote in browser) |

Inside a Neogit buffer itself: `s`/`u` stage/unstage under cursor, `c` open commit popup, `p` push popup, `P` pull popup, `?` show all keys.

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

# Other languages

| Filetype | Support |
|---|---|
| `.stan` | Syntax highlighting via `stan-vim` |
